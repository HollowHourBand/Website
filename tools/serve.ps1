# Tiny local web server for previewing the site (no Python/Node needed).
# Usage, from the project folder:
#   powershell -ExecutionPolicy Bypass -File tools\serve.ps1
# then open http://localhost:8080/  (Ctrl+C to stop)
param(
  [string]$Root = (Split-Path $PSScriptRoot -Parent),   # defaults to the project folder
  [int]$Port = 8080
)
$Root = [IO.Path]::GetFullPath($Root)
$types = @{ ".html"="text/html; charset=utf-8"; ".css"="text/css"; ".js"="text/javascript"; ".json"="application/json"; ".svg"="image/svg+xml"; ".png"="image/png"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg"; ".webp"="image/webp"; ".gif"="image/gif"; ".ico"="image/x-icon"; ".mp3"="audio/mpeg"; ".mp4"="video/mp4" }
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Host "Serving $Root on http://localhost:$Port/"
while ($l.IsListening) {
  $c = $l.GetContext()
  try {
    $p = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath).TrimStart('/')
    if ($p -eq "") { $p = "index.html" }
    $f = Join-Path $Root $p
    # only serve files inside the project folder
    if ((Test-Path $f -PathType Leaf) -and ([IO.Path]::GetFullPath($f).StartsWith($Root))) {
      $b = [IO.File]::ReadAllBytes($f)
      $ext = [IO.Path]::GetExtension($f).ToLower()
      if ($types[$ext]) { $c.Response.ContentType = $types[$ext] }
      $c.Response.Headers.Add("Cache-Control", "no-store")   # always show the latest edits
      $c.Response.ContentLength64 = $b.Length
      if ($c.Request.HttpMethod -ne "HEAD") { $c.Response.OutputStream.Write($b, 0, $b.Length) }
    } else { $c.Response.StatusCode = 404 }
  } catch {
    # a dropped connection or bad request shouldn't stop the server
  } finally {
    try { $c.Response.Close() } catch {}
  }
}
