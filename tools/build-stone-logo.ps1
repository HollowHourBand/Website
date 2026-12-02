# Renders 3D versions of the Hollow Hour logo, as if carved in stone.
# Writes extra logo files for the design preview (the normal site still uses
# logo-full-dark.png):
#   Images/logo-stone-<name>.png  stone materials (granite, marble, ...)
#   Images/logo-3d-<colour>.png   the same 3D shape in each design's logo colour
# Compare them in the design preview bar (Logo menu) or in tools/logo-lab.html
# (http://localhost:8080/tools/logo-lab.html while the preview server runs).
#
# Usage, from the project folder:
#   powershell -ExecutionPolicy Bypass -File tools\build-stone-logo.ps1
#   ... -Only stone-granite,3d-gold   (render just some variants)
#
# How it works: the logo's ink becomes a height map (a chiselled bevel worked
# out from the distance to the letter edges, plus the embroidery stitches as
# fine detail), a stone texture is generated, and the surface is lit from the
# top left. "Raised" variants stand out of the background (transparent PNG);
# "tablet" variants cut the logo into a stone slab.
param(
  [string]$Src = (Join-Path (Split-Path $PSScriptRoot -Parent) "Images\logo-full-dark.png"),
  [string]$OutDir = (Join-Path (Split-Path $PSScriptRoot -Parent) "Images"),
  [string[]]$Only = @(),
  [double]$Scale = 1.6              # size relative to the original logo (1.6 = sharp on hi-res screens)
)
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = "Stop"

if (-not ("StoneLogo" -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public class StoneParams {
  public int Mode = 0;            // 0 = raised letters, 1 = carved into a tablet
  public int Profile = 0;         // 0 = chamfer (flat top), 1 = rounded, 2 = V-cut
  public float Bevel = 14f;       // bevel width in px
  public float Height = 14f;      // bevel height / cut depth in px
  public float Rough = 0f;        // edge chipping amount (px)
  public float RoughScale = 6f;
  public int Tex = 0;             // 0 granite, 1 marble, 2 obsidian, 3 sandstone, 4 slate, 5 limestone, 6 plain colour
  public float ColR = 0.5f, ColG = 0.5f, ColB = 0.5f;   // colour for Tex 6
  public float Metal = 0f;        // 0..1: tint the shine with the colour (gold)
  public float Bump = 0.6f;       // surface grain height
  public float Detail = 0f;       // embroidery stitch relief
  public float Ambient = 0.35f, Diffuse = 0.85f, Spec = 0.1f, Shine = 20f;
  public float Env = 0f;          // polished-edge sheen on the bevels (any direction)
  public float CutTint = 1.08f;   // tablet: how much lighter freshly cut stone is
  public float FillT = -1f;       // tablet: fill the cut with gold above this depth (0..1), -1 = none
  public float SlabBevel = 18f, SlabRough = 5f;
  public float Shadow = 0.55f, ShadowBlur = 9f, ShadowX = 7f, ShadowY = 11f;
  public int Seed = 11;
}

public static class StoneLogo {
  // ---------- noise ----------
  static int Hash(int x, int y, int s) {
    unchecked {
      int h = x * 374761393 + y * 668265263 + s * 1442695041;
      h = (h ^ (h >> 13)) * 1274126177;
      return h ^ (h >> 16);
    }
  }
  static float Rnd(int x, int y, int s) { return (Hash(x, y, s) & 0xFFFFFF) / 16777215f; }
  static float Sm(float t) { return t * t * (3 - 2 * t); }
  static float Val(float x, float y, int s) {
    int xi = (int)Math.Floor(x), yi = (int)Math.Floor(y);
    float fx = x - xi, fy = y - yi;
    float a = Rnd(xi, yi, s), b = Rnd(xi + 1, yi, s), c = Rnd(xi, yi + 1, s), d = Rnd(xi + 1, yi + 1, s);
    float u = Sm(fx), v = Sm(fy);
    return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
  }
  static float Fbm(float x, float y, int oct, int s) {
    float sum = 0, amp = 0.5f, f = 1, norm = 0;
    for (int i = 0; i < oct; i++) { sum += amp * Val(x * f, y * f, s + i * 31); norm += amp; f *= 2.03f; amp *= 0.5f; }
    return sum / norm;
  }
  static float Clamp(float v, float a, float b) { return v < a ? a : (v > b ? b : v); }

  // ---------- Euclidean distance transform (Felzenszwalb) ----------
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
  // distance from every pixel to the nearest pixel where target[] is true
  static float[] Edt(bool[] target, int w, int h) {
    int n = Math.Max(w, h);
    float[] g = new float[w * h], f = new float[n], d = new float[n], z = new float[n + 1];
    int[] v = new int[n];
    for (int i = 0; i < w * h; i++) g[i] = target[i] ? 0 : 1e10f;
    for (int x = 0; x < w; x++) {
      for (int y = 0; y < h; y++) f[y] = g[y * w + x];
      Edt1(f, h, d, v, z);
      for (int y = 0; y < h; y++) g[y * w + x] = d[y];
    }
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) f[x] = g[y * w + x];
      Edt1(f, w, d, v, z);
      for (int x = 0; x < w; x++) g[y * w + x] = (float)Math.Sqrt(d[x]);
    }
    return g;
  }

  static float[] Blur(float[] src, int w, int h, int r) {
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

  static float Prof(int p, float t) {
    if (p == 1) return (float)Math.Sqrt(Math.Max(0, 1 - (1 - t) * (1 - t)));
    return t;   // chamfer and V-cut are both linear; V-cut just uses a wide bevel
  }

  // ---------- stone colours ----------
  static void Albedo(StoneParams p, float x, float y, int s, out float r, out float g, out float b) {
    int tex = p.Tex;
    float n = Fbm(x / 90f, y / 90f, 4, s);
    float fine = Val(x / 1.6f, y / 1.6f, s + 5);
    switch (tex) {
      case 6: { // plain colour with a faint stone grain
        float k = 1f + 0.08f * (n - 0.5f) + 0.06f * (fine - 0.5f);
        r = p.ColR * k; g = p.ColG * k; b = p.ColB * k;
        break; }
      case 0: { // granite: grey with black and pale specks
        float k = 0.82f + 0.3f * (n - 0.5f) + 0.12f * (Fbm(x / 9f, y / 9f, 3, s + 2) - 0.5f);
        r = 0.56f * k; g = 0.56f * k; b = 0.58f * k;
        float sp = Val(x / 2.2f, y / 2.2f, s + 9);
        if (sp > 0.80f) { float t = Clamp((sp - 0.80f) * 8, 0, 1); r += (0.12f - r) * t; g += (0.12f - g) * t; b += (0.13f - b) * t; }
        else if (sp < 0.12f) { float t = Clamp((0.12f - sp) * 8, 0, 1); r += (0.85f - r) * t; g += (0.80f - g) * t; b += (0.78f - b) * t; }
        break; }
      case 1: { // white marble with grey veins
        float warp = Fbm(x / 260f, y / 260f, 5, s) * 5f + Fbm(x / 40f, y / 40f, 3, s + 3) * 0.6f;
        float vein = (float)Math.Abs(Math.Sin(x * 0.0022f + y * 0.0034f + warp));
        float v1 = (float)Math.Pow(1 - vein, 7), v2 = (float)Math.Pow(1 - vein, 2) * 0.18f;
        float cloud = Fbm(x / 160f, y / 160f, 4, s + 4);
        float base0 = 0.93f + 0.06f * (n - 0.5f) - 0.06f * cloud * cloud;
        float d = v1 * 0.32f + v2 * 0.2f;
        r = base0 - d; g = base0 - d * 0.98f; b = base0 - d * 0.9f + 0.01f;
        break; }
      case 2: { // obsidian / black polished stone
        float k = 0.07f + 0.04f * (n - 0.5f);
        r = k; g = k; b = k * 1.15f;
        break; }
      case 3: { // weathered sandstone with strata
        float strata = (float)Math.Sin(y * 0.06f + Fbm(x / 60f, y / 60f, 3, s) * 6f) * 0.05f;
        float k = 0.9f + 0.25f * (n - 0.5f) + strata + 0.08f * (fine - 0.5f);
        r = 0.80f * k; g = 0.64f * k; b = 0.45f * k;
        float pit = Val(x / 3f, y / 3f, s + 4);
        if (pit > 0.86f) { r *= 0.7f; g *= 0.68f; b *= 0.66f; }
        break; }
      case 4: { // dark slate with fine horizontal layers
        float layers = Fbm(x / 260f, y / 4f, 3, s + 1);
        float k = 0.85f + 0.3f * (layers - 0.5f) + 0.1f * (n - 0.5f);
        r = 0.23f * k; g = 0.25f * k; b = 0.28f * k;
        break; }
      default: { // pale limestone with tiny fossil specks
        float k = 0.95f + 0.12f * (n - 0.5f) + 0.05f * (fine - 0.5f);
        r = 0.86f * k; g = 0.82f * k; b = 0.73f * k;
        if (Val(x / 2.5f, y / 2.5f, s + 8) > 0.9f) { r *= 0.86f; g *= 0.84f; b *= 0.8f; }
        break; }
    }
  }

  public static Bitmap Render(Bitmap src, StoneParams p) {
    int w = src.Width, h = src.Height, N = w * h;
    var rect = new Rectangle(0, 0, w, h);
    var data = src.LockBits(rect, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    byte[] px = new byte[N * 4];
    Marshal.Copy(data.Scan0, px, 0, px.Length);
    src.UnlockBits(data);

    float[] a = new float[N];
    bool[] ink = new bool[N], paper = new bool[N];
    int minX = w, minY = h, maxX = 0, maxY = 0;
    for (int i = 0; i < N; i++) {
      a[i] = px[i * 4 + 3] / 255f;
      ink[i] = a[i] >= 0.5f; paper[i] = !ink[i];
      if (ink[i]) { int x = i % w, y = i / w; if (x < minX) minX = x; if (x > maxX) maxX = x; if (y < minY) minY = y; if (y > maxY) maxY = y; }
    }
    float[] dIn = Edt(paper, w, h), dOut = Edt(ink, w, h);
    float[] aSoft = Blur(a, w, h, 2);

    float[] H = new float[N], alpha = new float[N], depthT = new float[N];
    int s = p.Seed;
    // tablet rectangle: logo bounds plus a margin
    float mx = (minX + (w - 1 - maxX)) * 0.5f, my = (minY + (h - 1 - maxY)) * 0.5f;
    float sx0 = mx * 0.45f, sy0 = my * 0.45f, sx1 = w - 1 - sx0, sy1 = h - 1 - sy0;

    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int i = y * w + x;
      float sd = ink[i] ? dIn[i] - 0.5f : -(dOut[i] - 0.5f);
      if (p.Rough > 0) sd += (Fbm(x / p.RoughScale, y / p.RoughScale, 3, s + 3) - 0.5f) * 2f * p.Rough
                         + (Fbm(x / (p.RoughScale * 5), y / (p.RoughScale * 5), 2, s + 6) - 0.5f) * 1.5f * p.Rough;
      float grain = (Fbm(x / 3f, y / 3f, 3, s + 1) - 0.5f) * p.Bump + (Fbm(x / 18f, y / 18f, 3, s + 2) - 0.5f) * p.Bump * 2f;
      float stitch = (a[i] - aSoft[i]) * p.Detail;
      if (p.Mode == 0) {
        float t = Clamp(sd / p.Bevel, 0, 1);
        H[i] = Prof(p.Profile, t) * p.Height + (sd > 0 ? grain + stitch : 0);
        alpha[i] = Clamp(sd + 0.5f, 0, 1);
        depthT[i] = t;
      } else {
        float ex = Math.Min(x - sx0, sx1 - x), ey = Math.Min(y - sy0, sy1 - y);
        float ssd = Math.Min(ex, ey) + (Fbm(x / 7f, y / 7f, 3, s + 7) - 0.5f) * 2 * p.SlabRough
                    + (Fbm(x / 40f, y / 40f, 2, s + 8) - 0.5f) * 3 * p.SlabRough;
        float st = Clamp(ssd / p.SlabBevel, 0, 1);
        float slabH = Prof(1, st) * p.SlabBevel * 0.7f + grain;
        float t = Clamp(sd / p.Bevel, 0, 1);
        float cut = sd > 0 ? Prof(p.Profile, t) * p.Height : 0;
        H[i] = slabH - cut + (sd > 0 ? stitch * 0.5f : 0);
        alpha[i] = Clamp(ssd + 0.5f, 0, 1);
        depthT[i] = sd > 0 ? t : 0;
      }
    }

    // light from the top left
    float lx = -0.52f, ly = -0.62f, lz = 0.59f;
    float hx = lx, hy = ly, hz = lz + 1f; float hl = (float)Math.Sqrt(hx * hx + hy * hy + hz * hz); hx /= hl; hy /= hl; hz /= hl;

    float[] shadow = p.Shadow > 0 ? Blur(alpha, w, h, (int)p.ShadowBlur) : null;
    byte[] outPx = new byte[N * 4];
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int i = y * w + x;
      int xl = Math.Max(x - 1, 0), xr = Math.Min(x + 1, w - 1), yu = Math.Max(y - 1, 0), yd = Math.Min(y + 1, h - 1);
      float nx = -(H[y * w + xr] - H[y * w + xl]) * 0.5f, ny = -(H[yd * w + x] - H[yu * w + x]) * 0.5f, nz = 1f;
      float nl = (float)Math.Sqrt(nx * nx + ny * ny + nz * nz); nx /= nl; ny /= nl; nz /= nl;
      float diff = Math.Max(0, nx * lx + ny * ly + nz * lz);
      float spec = (float)Math.Pow(Math.Max(0, nx * hx + ny * hy + nz * hz), p.Shine) * p.Spec;

      float r, g, b;
      Albedo(p, x, y, s, out r, out g, out b);
      float sr = 1f + (r / Math.Max(Math.Max(r, g), Math.Max(b, 0.01f)) - 1f) * p.Metal;
      float sg = 1f + (g / Math.Max(Math.Max(r, g), Math.Max(b, 0.01f)) - 1f) * p.Metal;
      float sbl = 1f + (b / Math.Max(Math.Max(r, g), Math.Max(b, 0.01f)) - 1f) * p.Metal;
      float shade = p.Ambient + diff * p.Diffuse;
      float specMul = 1f;
      if (p.Mode == 1 && depthT[i] > 0) {
        // freshly cut stone is a little lighter, deep cuts get darker
        r *= p.CutTint; g *= p.CutTint; b *= p.CutTint;
        shade *= 1f - 0.28f * depthT[i];
        if (p.FillT >= 0 && depthT[i] > p.FillT) {
          float gn = 0.85f + 0.3f * (Fbm(x / 6f, y / 6f, 2, s + 12) - 0.5f);
          r = 0.86f * gn; g = 0.66f * gn; b = 0.26f * gn; specMul = 4f;
          shade = p.Ambient + diff * p.Diffuse * 1.1f;
        }
      } else if (p.Mode == 0) {
        shade *= 0.82f + 0.18f * depthT[i];   // a little darker at the foot of the bevel
      }
      float env = p.Env * (1f - nz) * 2.2f * (0.6f + 0.4f * Math.Max(0, -ny));
      r = r * shade + spec * specMul * sr + env; g = g * shade + spec * specMul * 0.97f * sg + env; b = b * shade + spec * specMul * 0.92f * sbl + env * 1.08f;

      float al = alpha[i];
      float sa = 0;
      if (shadow != null) {
        int sxp = (int)(x - p.ShadowX), syp = (int)(y - p.ShadowY);
        if (sxp >= 0 && syp >= 0 && sxp < w && syp < h) sa = shadow[syp * w + sxp] * p.Shadow;
      }
      float outA = al + sa * (1 - al);
      if (outA > 0) { r = r * al / outA; g = g * al / outA; b = b * al / outA; }
      outPx[i * 4 + 0] = (byte)(Clamp(b, 0, 1) * 255);
      outPx[i * 4 + 1] = (byte)(Clamp(g, 0, 1) * 255);
      outPx[i * 4 + 2] = (byte)(Clamp(r, 0, 1) * 255);
      outPx[i * 4 + 3] = (byte)(Clamp(outA, 0, 1) * 255);
    }
    var bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    var od = bmp.LockBits(rect, ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    Marshal.Copy(outPx, 0, od.Scan0, outPx.Length);
    bmp.UnlockBits(od);
    return bmp;
  }
}
"@
}

function New-StoneParams([hashtable]$h) {
  $p = New-Object StoneParams
  foreach ($k in $h.Keys) { $p.$k = $h[$k] }
  return $p
}

# The variants. Sizes (Bevel, Height, Rough...) are in pixels at 2x the original
# logo size; they are adjusted automatically for other -Scale values.
# "stone-*" = stone materials, "3d-*" = the chiselled shape in a design's logo colour.
$chisel = @{ Mode = 0; Tex = 6; Profile = 2; Bevel = 26; Height = 18; Rough = 0.3; Bump = 0.35; Detail = 2.5 }
function Merge($a, $b) { $m = @{}; foreach ($k in $a.Keys) { $m[$k] = $a[$k] }; foreach ($k in $b.Keys) { $m[$k] = $b[$k] }; return $m }
$variants = [ordered]@{
  "stone-granite"   = @{ Mode = 0; Tex = 0; Profile = 2; Bevel = 26; Height = 18; Rough = 0.7; Bump = 0.7; Detail = 3;   Spec = 0.08; Shine = 18 }
  "stone-marble"    = @{ Mode = 0; Tex = 1; Profile = 1; Bevel = 16; Height = 14; Rough = 0.2; Bump = 0.25; Detail = 1.5; Spec = 0.35; Shine = 40; Ambient = 0.45; Diffuse = 0.7 }
  "stone-obsidian"  = @{ Mode = 0; Tex = 2; Profile = 0; Bevel = 11; Height = 12; Rough = 0;   Bump = 0.15; Detail = 1.5; Spec = 1.3; Shine = 30; Ambient = 0.4; Diffuse = 0.9; Env = 0.22 }
  "stone-sandstone" = @{ Mode = 0; Tex = 3; Profile = 1; Bevel = 14; Height = 11; Rough = 2.4; RoughScale = 5; Bump = 1.3; Detail = 3; Spec = 0.04; Shine = 10 }
  "stone-slate"     = @{ Mode = 1; Tex = 4; Profile = 2; Bevel = 16; Height = 13; Bump = 0.5; Detail = 2; Spec = 0.12; Shine = 25; SlabRough = 5; CutTint = 1.9; Diffuse = 1.0 }
  "stone-gilded"    = @{ Mode = 1; Tex = 5; Profile = 2; Bevel = 16; Height = 13; Bump = 0.45; Detail = 1.5; Spec = 0.1; Shine = 30; FillT = 0.3; SlabRough = 4 }
  # same chiselled shape in the colours the designs use for the logo
  "3d-black" = Merge $chisel @{ ColR = 0.11; ColG = 0.10; ColB = 0.095; Spec = 0.55; Shine = 28; Ambient = 0.45; Diffuse = 0.9; Env = 0.12 }
  "3d-ivory" = Merge $chisel @{ ColR = 0.93; ColG = 0.90; ColB = 0.83; Spec = 0.15; Shine = 24; Ambient = 0.5; Diffuse = 0.62 }
  "3d-white" = Merge $chisel @{ ColR = 0.90; ColG = 0.92; ColB = 0.97; Spec = 0.2; Shine = 28; Ambient = 0.5; Diffuse = 0.62 }
  "3d-brown" = Merge $chisel @{ ColR = 0.34; ColG = 0.20; ColB = 0.12; Spec = 0.3; Shine = 24; Ambient = 0.5; Diffuse = 0.95; Env = 0.05 }
  "3d-green" = Merge $chisel @{ ColR = 0.30; ColG = 1.00; ColB = 0.53; Spec = 0.3; Shine = 24; Ambient = 0.55; Diffuse = 0.6 }
  "3d-gold"  = Merge $chisel @{ ColR = 0.86; ColG = 0.65; ColB = 0.26; Metal = 1; Spec = 1.0; Shine = 22; Ambient = 0.42; Diffuse = 0.8 }
  "3d-blue"  = Merge $chisel @{ ColR = 0.05; ColG = 0.42; ColB = 0.74; Spec = 0.3; Shine = 24; Ambient = 0.5; Diffuse = 0.85 }
}
$pxKeys = "Bevel", "Height", "Rough", "SlabBevel", "SlabRough", "ShadowBlur", "ShadowX", "ShadowY"
$k = $Scale / 2

$srcImg = New-Object System.Drawing.Bitmap $Src
$names = if ($Only.Count) { $Only } else { $variants.Keys }

foreach ($name in $names) {
  $v = $variants[$name]
  if (-not $v) { Write-Warning "Unknown variant '$name'"; continue }
  $v = Merge $v @{}
  $defaults = New-Object StoneParams
  foreach ($key in $pxKeys) { $v[$key] = $(if ($v.ContainsKey($key)) { $v[$key] } else { $defaults.$key }) * $k }
  # Upscale and pad (room for the shadow, or for the tablet around the logo)
  $pad = [int]$(if ($v.Mode -eq 1) { 70 * $Scale } else { 16 * $Scale })
  $sw0 = [int]($srcImg.Width * $Scale); $sh0 = [int]($srcImg.Height * $Scale)
  $w = $sw0 + 2 * $pad; $h = $sh0 + 2 * $pad
  $big = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($big)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.DrawImage($srcImg, $pad, $pad, $sw0, $sh0)
  $g.Dispose()

  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  $out = [StoneLogo]::Render($big, (New-StoneParams $v))
  $file = Join-Path $OutDir "logo-$name.png"
  $out.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
  "{0,-16} {1}x{2}  {3:n1}s  {4,5:n0} KB  -> {5}" -f $name, $w, $h, $sw.Elapsed.TotalSeconds, ((Get-Item $file).Length / 1KB), (Split-Path $file -Leaf)
  $out.Dispose(); $big.Dispose()
}
$srcImg.Dispose()
