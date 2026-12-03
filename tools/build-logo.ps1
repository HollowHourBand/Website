# Builds the Hollow Hour logo: takes the split-H artwork (Images/LOGO.png),
# removes its screenshot frame and stray marks, cleans it up into a solid
# black shape (fills the light stitch gaps, smooths the edges, mirrors one
# half onto the other so both sides match exactly), writes the band name
# into the gap, and exports PNGs.
#
# Usage, from the project folder (defaults reproduce the current logo):
#   Preview only (writes Images/preview.png):
#     powershell -ExecutionPolicy Bypass -File tools\build-logo.ps1
#   Overwrite the logo files used by the site:
#     powershell -ExecutionPolicy Bypass -File tools\build-logo.ps1 -Final
#   Try another look, e.g. two lines:
#     ... -Line1 "HOLLOW" -Line2 "HOUR" -TargetWidth 280 -Tracking 0.06
#   Mirror the right half instead of the left:   ... -Mirror right
#   The old embroidered look (no cleanup):         ... -Textured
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
  [ValidateSet("left", "right", "none")]
  [string]$Mirror = "left",         # which half of the H to copy onto the other side
  [ValidateSet("left", "right")]
  [string]$BottomSides = "right",   # which side the bottom H's outer hanging leaves come from
  [double]$SideZone = 138,          # "outer" = further than this many px from the centre
  # touch-ups: areas to make paper-coloured, "x0,y0,x1,y1" in final logo pixels,
  # left side only (the right side is mirrored). Default: the thin string between
  # the top thin leaf and the second leaf of the bottom H's hanging leaves.
  [string[]]$Erase = @("78.5,357.5,82.5,368.5", "80,350.5,82.5,358"),
  [double]$Close = 0.5,             # fill light gaps up to about 2x this many px wide
  [double]$Smooth = 1.0,            # edge smoothing (px)
  [int]$MinHole = 40,               # fill enclosed light spots smaller than this (px²)
  [switch]$Textured,                # old look: embroidered texture, no cleanup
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

if (-not $Textured) {
# ==================== Clean, solid, mirrored logo ====================
$g.Dispose()
if (-not ("LogoClean" -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class LogoClean {
  public static byte[] ReadBgra(Bitmap b) {
    var r = new Rectangle(0, 0, b.Width, b.Height);
    var d = b.LockBits(r, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    byte[] px = new byte[b.Width * b.Height * 4];
    for (int y = 0; y < b.Height; y++) Marshal.Copy(d.Scan0 + y * d.Stride, px, y * b.Width * 4, b.Width * 4);
    b.UnlockBits(d);
    return px;
  }
  public static void WriteBgra(Bitmap b, byte[] px) {
    var r = new Rectangle(0, 0, b.Width, b.Height);
    var d = b.LockBits(r, ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    for (int y = 0; y < b.Height; y++) Marshal.Copy(px, y * b.Width * 4, d.Scan0 + y * d.Stride, b.Width * 4);
    b.UnlockBits(d);
  }
  // how much ink each pixel has: white = 0, dark = 1 (same scale as the old export)
  public static float[] Darkness(Bitmap b) {
    byte[] px = ReadBgra(b);
    int n = b.Width * b.Height; float[] a = new float[n];
    for (int i = 0; i < n; i++) {
      float l = 0.3f * px[i * 4 + 2] + 0.59f * px[i * 4 + 1] + 0.11f * px[i * 4];
      a[i] = Math.Max(0, Math.Min(1, (235 - l) / 175f));
    }
    return a;
  }
  public static float[] Upscale(float[] a, int w, int h, int s) {
    int W = w * s, H = h * s; float[] o = new float[W * H];
    for (int Y = 0; Y < H; Y++) {
      float fy = (Y + 0.5f) / s - 0.5f; int y0 = (int)Math.Floor(fy); float ty = fy - y0;
      int ya = Math.Max(0, Math.Min(h - 1, y0)), yb = Math.Max(0, Math.Min(h - 1, y0 + 1));
      for (int X = 0; X < W; X++) {
        float fx = (X + 0.5f) / s - 0.5f; int x0 = (int)Math.Floor(fx); float tx = fx - x0;
        int xa = Math.Max(0, Math.Min(w - 1, x0)), xb = Math.Max(0, Math.Min(w - 1, x0 + 1));
        float top = a[ya * w + xa] * (1 - tx) + a[ya * w + xb] * tx;
        float bot = a[yb * w + xa] * (1 - tx) + a[yb * w + xb] * tx;
        o[Y * W + X] = top * (1 - ty) + bot * ty;
      }
    }
    return o;
  }
  public static float[] Blur(float[] src, int w, int h, int r) {
    if (r <= 0) return (float[])src.Clone();
    float[] a = (float[])src.Clone(), b = new float[w * h];
    for (int pass = 0; pass < 3; pass++) {
      for (int y = 0; y < h; y++) {
        float acc = 0; int cnt = 0;
        for (int x = -r; x < w + r; x++) {
          if (x + r < w) { acc += a[y * w + x + r]; cnt++; }
          if (x - r - 1 >= 0) { acc -= a[y * w + x - r - 1]; cnt--; }
          if (x >= 0 && x < w) b[y * w + x] = acc / Math.Max(cnt, 1);
        }
      }
      for (int x = 0; x < w; x++) {
        float acc = 0; int cnt = 0;
        for (int y = -r; y < h + r; y++) {
          if (y + r < h) { acc += b[(y + r) * w + x]; cnt++; }
          if (y - r - 1 >= 0) { acc -= b[(y - r - 1) * w + x]; cnt--; }
          if (y >= 0 && y < h) a[y * w + x] = acc / Math.Max(cnt, 1);
        }
      }
    }
    return a;
  }
  public static bool[] Threshold(float[] a, float t) {
    bool[] m = new bool[a.Length];
    for (int i = 0; i < a.Length; i++) m[i] = a[i] >= t;
    return m;
  }
  // ---- exact distance transform (Felzenszwalb), used for round dilate/erode ----
  static void Edt1(float[] f, int n, float[] d, int[] v, float[] z) {
    int k = 0; v[0] = 0; z[0] = -1e20f; z[1] = 1e20f;
    for (int q = 1; q < n; q++) {
      float s = ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2 * q - 2 * v[k]);
      while (s <= z[k]) { k--; s = ((f[q] + q * q) - (f[v[k]] + v[k] * v[k])) / (2 * q - 2 * v[k]); }
      k++; v[k] = q; z[k] = s; z[k + 1] = 1e20f;
    }
    k = 0;
    for (int q = 0; q < n; q++) { while (z[k + 1] < q) k++; d[q] = (q - v[k]) * (q - v[k]) + f[v[k]]; }
  }
  static float[] Edt(bool[] target, int w, int h) {
    int n = Math.Max(w, h);
    float[] g = new float[w * h], f = new float[n], d = new float[n], z = new float[n + 1];
    int[] v = new int[n];
    for (int i = 0; i < w * h; i++) g[i] = target[i] ? 0 : 1e10f;
    for (int x = 0; x < w; x++) { for (int y = 0; y < h; y++) f[y] = g[y * w + x]; Edt1(f, h, d, v, z); for (int y = 0; y < h; y++) g[y * w + x] = d[y]; }
    for (int y = 0; y < h; y++) { for (int x = 0; x < w; x++) f[x] = g[y * w + x]; Edt1(f, w, d, v, z); for (int x = 0; x < w; x++) g[y * w + x] = (float)Math.Sqrt(d[x]); }
    return g;
  }
  // morphological closing: fills light gaps narrower than about 2*r
  public static bool[] CloseGaps(bool[] m, int w, int h, float r) {
    if (r <= 0) return m;
    float[] dToInk = Edt(m, w, h);
    bool[] dil = new bool[m.Length];
    for (int i = 0; i < m.Length; i++) dil[i] = dToInk[i] <= r;
    bool[] notDil = new bool[m.Length];
    for (int i = 0; i < m.Length; i++) notDil[i] = !dil[i];
    float[] dToPaper = Edt(notDil, w, h);
    bool[] o = new bool[m.Length];
    for (int i = 0; i < m.Length; i++) o[i] = dToPaper[i] > r;
    return o;
  }
  // connected areas of value 'val'; areas smaller than 'max' (and, for paper,
  // not touching the border) are flipped
  public static void FlipSmallAreas(bool[] m, int w, int h, bool val, int max, bool keepBorder) {
    int[] lab = new int[m.Length];
    var stack = new Stack<int>(); var comp = new List<int>();
    int id = 0;
    for (int s = 0; s < m.Length; s++) {
      if (m[s] != val || lab[s] != 0) continue;
      id++; comp.Clear(); bool border = false;
      stack.Push(s); lab[s] = id;
      while (stack.Count > 0) {
        int p = stack.Pop(); comp.Add(p);
        int x = p % w, y = p / w;
        if (x == 0 || y == 0 || x == w - 1 || y == h - 1) border = true;
        if (x > 0 && m[p - 1] == val && lab[p - 1] == 0) { lab[p - 1] = id; stack.Push(p - 1); }
        if (x < w - 1 && m[p + 1] == val && lab[p + 1] == 0) { lab[p + 1] = id; stack.Push(p + 1); }
        if (y > 0 && m[p - w] == val && lab[p - w] == 0) { lab[p - w] = id; stack.Push(p - w); }
        if (y < h - 1 && m[p + w] == val && lab[p + w] == 0) { lab[p + w] = id; stack.Push(p + w); }
      }
      if (comp.Count < max && !(keepBorder && border)) foreach (int p in comp) m[p] = !val;
    }
  }
  // best vertical mirror axis (in pixel-edge units, half-pixel steps)
  public static double FindAxis(bool[] m, int w, int h, int y0, int y1) {
    double best = w / 2.0; long bestScore = long.MinValue;
    for (int a2 = w - 60; a2 <= w + 60; a2++) {          // a2 = 2 * axis
      long score = 0;
      for (int y = y0; y < y1; y++) for (int x = 0; x < w; x++) {
        int j = a2 - x - 1; if (j < 0 || j >= w) continue;
        if (m[y * w + x] && m[y * w + j]) score += 2; else if (m[y * w + x] != m[y * w + j]) score -= 1;
      }
      if (score > bestScore) { bestScore = score; best = a2 / 2.0; }
    }
    return best;
  }
  // copy one half onto the other around 'axis', and move the result so the
  // axis lands exactly on the image centre
  // (only rows y0..y1-1 are changed; the rest is copied as is)
  public static bool[] MirrorCentered(bool[] m, int w, int h, double axis, bool keepLeft, int y0, int y1) {
    int a2 = 2 * (int)Math.Round(axis);                  // axis on a whole pixel edge -> exact symmetry
    int shift = (w - a2) / 2;                            // moves the axis to w/2 (w is even)
    bool[] o = (bool[])m.Clone();
    for (int y = y0; y < y1; y++) for (int X = 0; X < w; X++) {
      o[y * w + X] = false;
      int x = X - shift;                                 // column before shifting
      bool leftSide = 2 * x + 1 <= a2;
      int src = (leftSide == keepLeft) ? x : a2 - x - 1;
      if (src >= 0 && src < w) o[y * w + X] = m[y * w + src];
    }
    return o;
  }
  // widest row of ink between y0 and y1 (= the horizontal bar of that half of the H)
  public static int InkWidth(bool[] m, int w, int y0, int y1) {
    int best = 0;
    for (int y = y0; y < y1; y++) {
      int l = -1, r = -1;
      for (int x = 0; x < w; x++) if (m[y * w + x]) { if (l < 0) l = x; r = x; }
      if (l >= 0 && r - l + 1 > best) best = r - l + 1;
    }
    return best;
  }
  // stretch rows y0..y1-1 horizontally around the image centre
  public static bool[] ScaleRowsX(bool[] m, int w, int h, int y0, int y1, double f) {
    bool[] o = (bool[])m.Clone(); double cx = w / 2.0;
    for (int y = y0; y < y1; y++) for (int X = 0; X < w; X++) {
      int src = (int)Math.Floor(cx + (X + 0.5 - cx) / f);
      o[y * w + X] = src >= 0 && src < w && m[y * w + src];
    }
    return o;
  }
  // rows y0..y1-1: use 'b' where the column is further than d from the centre, else 'a'
  public static bool[] CombineOuter(bool[] a, bool[] b, int w, int y0, int y1, double d) {
    bool[] o = (bool[])a.Clone(); double cx = w / 2.0;
    for (int y = y0; y < y1; y++) for (int x = 0; x < w; x++)
      if (Math.Abs(x + 0.5 - cx) > d) o[y * w + x] = b[y * w + x];
    return o;
  }
  // make a rectangle paper-coloured, and the same rectangle mirrored on the other side
  public static void EraseMirrored(bool[] m, int w, int h, int x0, int y0, int x1, int y1) {
    for (int y = Math.Max(0, y0); y < Math.Min(h, y1); y++)
      for (int x = Math.Max(0, x0); x < Math.Min(w, x1); x++) {
        m[y * w + x] = false;
        m[y * w + (w - 1 - x)] = false;
      }
  }
  // round off edges inside one small area (blur + threshold, only there)
  public static void SmoothRegion(bool[] m, int w, int h, int x0, int y0, int x1, int y1, int r) {
    x0 = Math.Max(0, x0); y0 = Math.Max(0, y0); x1 = Math.Min(w, x1); y1 = Math.Min(h, y1);
    int ww = x1 - x0, hh = y1 - y0; if (ww <= 0 || hh <= 0) return;
    float[] f = new float[ww * hh];
    for (int y = 0; y < hh; y++) for (int x = 0; x < ww; x++) f[y * ww + x] = m[(y + y0) * w + x + x0] ? 1f : 0f;
    float[] b = Blur(f, ww, hh, r);
    // keep a border of r untouched so the patch blends in
    for (int y = r; y < hh - r; y++) for (int x = r; x < ww - r; x++) m[(y + y0) * w + x + x0] = b[y * ww + x] >= 0.5f;
  }
  public static float[] ToFloat(bool[] m) {
    float[] f = new float[m.Length];
    for (int i = 0; i < m.Length; i++) f[i] = m[i] ? 1f : 0f;
    return f;
  }
  // back to normal size: average each s x s block (shape, or the text's own
  // anti-aliased alpha where there is no shape) -> smooth edges
  public static float[] Downsample(bool[] m, byte[] textBgra, int W, int H, int s) {
    int w = W / s, h = H / s; float[] a = new float[w * h];
    for (int Y = 0; Y < H; Y++) for (int X = 0; X < W; X++) {
      int i = Y * W + X;
      float v = m[i] ? 1f : textBgra[i * 4 + 3] / 255f;
      a[(Y / s) * w + X / s] += v;
    }
    for (int i = 0; i < a.Length; i++) a[i] /= s * s;
    return a;
  }
  // write the logo in one colour with the given alpha; bg = optional background colour
  public static Bitmap Render(float[] alpha, int w, int h, int r, int g, int b, int bgR, int bgG, int bgB, bool withBg) {
    var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    byte[] px = new byte[w * h * 4];
    for (int i = 0; i < w * h; i++) {
      float a = Math.Max(0, Math.Min(1, alpha[i]));
      if (withBg) {
        px[i * 4 + 0] = (byte)Math.Round(b * a + bgB * (1 - a));
        px[i * 4 + 1] = (byte)Math.Round(g * a + bgG * (1 - a));
        px[i * 4 + 2] = (byte)Math.Round(r * a + bgR * (1 - a));
        px[i * 4 + 3] = 255;
      } else {
        px[i * 4 + 0] = (byte)b; px[i * 4 + 1] = (byte)g; px[i * 4 + 2] = (byte)r;
        px[i * 4 + 3] = (byte)Math.Round(a * 255);
      }
    }
    WriteBgra(bmp, px);
    return bmp;
  }
}
"@
}

$S = 4                                   # work at 4x resolution
$w0 = $work.Width; $h0 = $work.Height
$W = $w0 * $S; $H = $h0 * $S

# 1. ink amount, upscaled, with light stitch lines softened, then made solid
$dark = [LogoClean]::Darkness($work)
$big = [LogoClean]::Upscale($dark, $w0, $h0, $S)
$big = [LogoClean]::Blur($big, $W, $H, [int][math]::Round(0.6 * $S))
$mask = [LogoClean]::Threshold($big, 0.42)
# 2. fill light gaps and small light spots inside the shapes, drop specks of dirt
$mask = [LogoClean]::CloseGaps($mask, $W, $H, [float]($Close * $S))
[LogoClean]::FlipSmallAreas($mask, $W, $H, $false, $MinHole * $S * $S, $true)
[LogoClean]::FlipSmallAreas($mask, $W, $H, $true, 30 * $S * $S, $false)
# 3. smooth the edges (round off jaggies), keeping the shape's size
$mask = [LogoClean]::Threshold(([LogoClean]::Blur(([LogoClean]::ToFloat($mask)), $W, $H, [int][math]::Round($Smooth * $S))), 0.5)
# 4. mirror each half of the H around its own centre line (the top and bottom
#    parts of the artwork are slightly offset), and centre both in the image.
#    The text band in between is empty at this point.
$gapTop = [int](($gapCenterY - 30) * $S); $gapBot = [int](($gapCenterY + 30) * $S)
$axisTop = [LogoClean]::FindAxis($mask, $W, $H, 0, $gapTop)
$axisBot = [LogoClean]::FindAxis($mask, $W, $H, $gapBot, $H)
"mirror axis: top x = {0:N2}px, bottom x = {1:N2}px (image centre {2}px)" -f ($axisTop / $S), ($axisBot / $S), ($w0 / 2)
if ($Mirror -ne "none") {
  $keepLeft = ($Mirror -eq "left")
  $mask = [LogoClean]::MirrorCentered($mask, $W, $H, $axisTop, $keepLeft, 0, $gapTop)
  $botMain = [LogoClean]::MirrorCentered($mask, $W, $H, $axisBot, $keepLeft, $gapBot, $H)
  if ($BottomSides -ne $Mirror) {
    # the hanging leaves outside the bottom stems come from the other side
    # (in the artwork only the right ones are attached to the bar)
    $botSides = [LogoClean]::MirrorCentered($mask, $W, $H, $axisBot, ($BottomSides -eq "left"), $gapBot, $H)
    $botMain = [LogoClean]::CombineOuter($botMain, $botSides, $W, $gapBot, $H, $SideZone * $S)
  }
  $mask = $botMain
  # the two halves of the artwork aren't the same width: give both the average
  # width (measured at their horizontal bars), then mirror again to stay exact
  $wTop = [LogoClean]::InkWidth($mask, $W, 0, $gapTop)
  $wBot = [LogoClean]::InkWidth($mask, $W, $gapBot, $H)
  $target = ($wTop + $wBot) / 2.0
  "bar widths: top {0:N1}px, bottom {1:N1}px -> both {2:N1}px" -f ($wTop / $S), ($wBot / $S), ($target / $S)
  $mask = [LogoClean]::ScaleRowsX($mask, $W, $H, 0, $gapTop, $target / $wTop)
  $mask = [LogoClean]::ScaleRowsX($mask, $W, $H, $gapBot, $H, $target / $wBot)
  # small touch-ups, in final logo pixels (done on the left side, then mirrored)
  foreach ($r in $Erase) {
    $c = $r -split "," | ForEach-Object { [double]$_ }
    [LogoClean]::EraseMirrored($mask, $W, $H, [int]($c[0] * $S), [int]($c[1] * $S), [int]($c[2] * $S), [int]($c[3] * $S))
    $pad = 4 * $S
    [LogoClean]::SmoothRegion($mask, $W, $H, [int]($c[0] * $S) - $pad, [int]($c[1] * $S) - $pad, [int]($c[2] * $S) + $pad, [int]($c[3] * $S) + $pad, [int](1.2 * $S))
  }
  $mask = [LogoClean]::MirrorCentered($mask, $W, $H, $W / 2.0, $keepLeft, 0, $gapTop)
  $mask = [LogoClean]::MirrorCentered($mask, $W, $H, $W / 2.0, $keepLeft, $gapBot, $H)
  $axisOut = $W / 2.0
} else { $axisOut = $axisTop }

# 5. the band name, solid, centred on the mirror axis
$tb = New-Object System.Drawing.Bitmap $W, $H, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$tg = [System.Drawing.Graphics]::FromImage($tb)
$tg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$tg.Clear([System.Drawing.Color]::Transparent)
$tg.ScaleTransform($S, $S)
$tg.TranslateTransform(($axisOut / $S) - $gapCenterX, 0)
foreach ($p in $paths) { $tg.FillPath([System.Drawing.Brushes]::Black, $p) }
$tg.Dispose()
$tpx = [LogoClean]::ReadBgra($tb); $tb.Dispose()

# 6. back to normal size: average each 4x4 block -> smooth (anti-aliased) edges
$alpha = [LogoClean]::Downsample($mask, $tpx, $W, $H, $S)

if ($Final) {
  $files = @(
    @("logo-full-white-bg.png", 17, 17, 17, $true),
    @("logo-full-dark.png",     17, 17, 17, $false),
    @("logo-full-light.png",   236, 230, 220, $false))
} else {
  $files = @(, @(("preview" + $Suffix + ".png"), 17, 17, 17, $true))
}
foreach ($fd in $files) {
  $bmp = [LogoClean]::Render($alpha, $w0, $h0, $fd[1], $fd[2], $fd[3], 255, 255, 255, $fd[4])
  $bmp.Save((Join-Path $OutDir $fd[0]), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  "Saved " + $fd[0]
}
return
}

# ---- 4. Fill with the H's own stitch texture, then add a satin edge (old look) ----
if ($Textured) {
$texRect = New-Object System.Drawing.Rectangle 112, 70, 36, 110      # inside the left stem of the H
$tex = $img.Clone($texRect, $img.PixelFormat)
$brush = New-Object System.Drawing.TextureBrush $tex, ([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)
$edge = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 24, 24, 24)), 1.6
$edge.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
foreach ($p in $paths) { $g.FillPath($brush, $p); $g.DrawPath($edge, $p) }
$g.Dispose()
}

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
