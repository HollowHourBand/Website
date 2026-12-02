# Builds the Hollow Hour logo: takes the split-H artwork (Images/LOGO.png),
# removes its screenshot frame and stray marks, writes the band name into
# the gap using the H's own stitch texture, and exports PNGs.
#
# Usage, from the project folder (defaults reproduce the current logo):
#   Preview only (writes Images/preview.png):
#     powershell -ExecutionPolicy Bypass -File tools\build-logo.ps1
#   Overwrite the logo files used by the site:
#     powershell -ExecutionPolicy Bypass -File tools\build-logo.ps1 -Final
#   Try another look, e.g. two lines:
#     ... -Line1 "HOLLOW" -Line2 "HOUR" -TargetWidth 280 -Tracking 0.06
#
# Note: the crop/cleanup coordinates below are specific to LOGO.png.
param(
  [string]$Src = (Join-Path (Split-Path $PSScriptRoot -Parent) "Images\LOGO.png"),
  [string]$OutDir = (Join-Path (Split-Path $PSScriptRoot -Parent) "Images"),
  [string]$Font = "Times New Roman",
  [string]$Line1 = "HOLLOW HOUR",
  [string]$Line2 = "",              # "" = single line; set for a second line
  [double]$TargetWidth = 396,       # width of the text block in px (bars are ~410)
  [double]$Tracking = 0.03,         # letter spacing (fraction of font size) for line 1
  [double]$LineGap = 0.30,          # space between lines, as a fraction of cap height
  [string]$Suffix = "",
  [switch]$Final                    # write logo-full-dark/light/white-bg.png
)
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = "Stop"

$img = New-Object System.Drawing.Bitmap $Src

# ---- 1. Crop off the dark screenshot frame ----
$cx = 4; $cy = 6; $cw = 460; $ch = 529
$work = New-Object System.Drawing.Bitmap $cw, $ch, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($work)
$g.DrawImage($img, (New-Object System.Drawing.Rectangle 0,0,$cw,$ch), (New-Object System.Drawing.Rectangle $cx,$cy,$cw,$ch), [System.Drawing.GraphicsUnit]::Pixel)

# ---- 2. Paint out the two small marks on the left edge of the gap ----
$white = [System.Drawing.Brushes]::White
$g.FillRectangle($white, 0, (190 - $cy), 24, 30)
$g.FillRectangle($white, 0, (325 - $cy), 24, 25)

# ---- 3. Text as vector paths ----
$family = New-Object System.Drawing.FontFamily $Font
$em = 100.0
$fmt = [System.Drawing.StringFormat]::GenericTypographic

function Get-Glyphs([string]$text) {
  $list = @()
  foreach ($chr in $text.ToCharArray()) {
    if ([string]$chr -eq " ") { $list += ,"SPACE"; continue }
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddString([string]$chr, $family, [int][System.Drawing.FontStyle]::Bold, $em, (New-Object System.Drawing.PointF 0,0), $fmt)
    $list += ,$p
  }
  return ,$list
}
function Get-GlyphSum($glyphs) { $s = 0.0; foreach ($p in $glyphs) { if ($p -is [string]) { continue }; $s += $p.GetBounds().Width }; return $s }
function Join-Glyphs($glyphs, [double]$spacing) {
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $x = 0.0
  foreach ($p in $glyphs) {
    if ($p -is [string]) { $x += $em * 0.28; continue }
    $b = $p.GetBounds()
    $m = New-Object System.Drawing.Drawing2D.Matrix
    $m.Translate(($x - $b.X), 0)
    $q = $p.Clone(); $q.Transform($m)
    $path.AddPath($q, $false)
    $x += $b.Width + $spacing
  }
  return $path
}
function Move-Path($path, [double]$scale, [double]$centerX, [double]$top) {
  $b = $path.GetBounds()
  $m = New-Object System.Drawing.Drawing2D.Matrix
  $m.Translate($centerX, $top)
  $m.Scale($scale, $scale)
  $m.Translate(-($b.X + $b.Width / 2), -$b.Y)
  $path.Transform($m)
}

$g1 = Get-Glyphs $Line1
$p1 = Join-Glyphs $g1 ($em * $Tracking)
$b1 = $p1.GetBounds()
$scale = $TargetWidth / $b1.Width
$capH = $b1.Height * $scale

$gapCenterX = 236 - $cx
$gapCenterY = 273 - $cy

if ($Line2) {
  # stretch line 2's letter spacing so both lines are the same width
  $g2 = Get-Glyphs $Line2
  $spacing2 = ($b1.Width - (Get-GlyphSum $g2)) / ($g2.Count - 1)
  $p2 = Join-Glyphs $g2 $spacing2
  $blockH = $capH * (2 + $LineGap)
  $top = $gapCenterY - $blockH / 2
  Move-Path $p1 $scale $gapCenterX $top
  Move-Path $p2 $scale $gapCenterX ($top + $capH * (1 + $LineGap))
  $paths = @($p1, $p2)
} else {
  Move-Path $p1 $scale $gapCenterX ($gapCenterY - $capH / 2)
  $paths = @($p1)
}
"cap height: {0:N1}px" -f $capH

# ---- 4. Fill with the H's own stitch texture, then add a satin edge ----
$texRect = New-Object System.Drawing.Rectangle 112, 70, 36, 110      # inside the left stem of the H
$tex = $img.Clone($texRect, $img.PixelFormat)
$brush = New-Object System.Drawing.TextureBrush $tex, ([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)
$edge = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 24, 24, 24)), 1.6
$edge.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
foreach ($p in $paths) { $g.FillPath($brush, $p); $g.DrawPath($edge, $p) }
$g.Dispose()

# ---- 5. Export: white -> transparent, ink recoloured ----
function Export-Ink($bmp, $r, $gr, $b, $file) {
  $w = $bmp.Width; $h = $bmp.Height
  $rect = New-Object System.Drawing.Rectangle 0,0,$w,$h
  $d = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $bytes = New-Object byte[] ($d.Stride * $h)
  [System.Runtime.InteropServices.Marshal]::Copy($d.Scan0, $bytes, 0, $bytes.Length)
  $bmp.UnlockBits($d)
  $out = New-Object byte[] $bytes.Length
  for ($i = 0; $i -lt $bytes.Length; $i += 4) {
    $l = 0.3 * $bytes[$i+2] + 0.59 * $bytes[$i+1] + 0.11 * $bytes[$i]
    $a = (235 - $l) / 175.0          # >=235 transparent, <=60 opaque
    if ($a -lt 0) { $a = 0 } elseif ($a -gt 1) { $a = 1 }
    $out[$i] = $b; $out[$i+1] = $gr; $out[$i+2] = $r; $out[$i+3] = [byte]([math]::Round($a * 255))
  }
  $res = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $d2 = $res.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::WriteOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  [System.Runtime.InteropServices.Marshal]::Copy($out, 0, $d2.Scan0, $out.Length)
  $res.UnlockBits($d2)
  $res.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
  $res.Dispose()
}

if ($Final) {
  $work.Save((Join-Path $OutDir "logo-full-white-bg.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  Export-Ink $work 17 17 17 (Join-Path $OutDir "logo-full-dark.png")
  Export-Ink $work 236 230 220 (Join-Path $OutDir "logo-full-light.png")
  "Saved final logos to $OutDir"
} else {
  $file = Join-Path $OutDir ("preview" + $Suffix + ".png")
  $work.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
  "Saved $file"
}
