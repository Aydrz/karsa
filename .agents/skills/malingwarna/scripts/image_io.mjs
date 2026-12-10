import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import crypto from "node:crypto";
import { execFileSync } from "node:child_process";

function cleanPowerShellError(err) {
  const rawStderr = err && err.stderr ? String(err.stderr) : "";
  if (!rawStderr.trim()) {
    return err && err.message ? err.message : "PowerShell execution failed";
  }
  const cleaned = rawStderr
    .replace(/^#<\s*CLIXML\s*/i, "")
    .replace(/<[^>]+>/g, " ")
    .replace(/_x000D__x000A_/g, "\n")
    .replace(/\s+/g, " ")
    .trim();
  return cleaned || "PowerShell execution failed";
}

function runPowerShellScript(psCode, extraEnv = {}) {
  const encoded = Buffer.from(psCode, "utf16le").toString("base64");
  try {
    return execFileSync(
      "powershell.exe",
      ["-NoProfile", "-ExecutionPolicy", "Bypass", "-EncodedCommand", encoded],
      {
        encoding: "utf-8",
        stdio: ["ignore", "pipe", "pipe"],
        env: { ...process.env, ...extraEnv },
      }
    );
  } catch (err) {
    throw new Error(`Image I/O failed: ${cleanPowerShellError(err)}`);
  }
}

// Static PowerShell scripts: all paths and parameters are passed strictly via environment variables
const DECODE_IMAGE_PS = `
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Drawing
$srcPath = $env:MW_SRC_PATH
$outRaw = $env:MW_OUT_RAW
$maxDim = [int]$env:MW_MAX_DIM
$img = [System.Drawing.Image]::FromFile($srcPath)
try {
  $w = $img.Width
  $h = $img.Height
  $scale = 1.0
  if ($w -gt $maxDim -or $h -gt $maxDim) {
    $scale = [Math]::Min($maxDim / [double]$w, $maxDim / [double]$h)
  }
  $nw = [Math]::Max(1, [int][Math]::Round($w * $scale))
  $nh = [Math]::Max(1, [int][Math]::Round($h * $scale))
  $bmp = New-Object System.Drawing.Bitmap($nw, $nh, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
  try {
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    try {
      $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
      $g.DrawImage($img, 0, 0, $nw, $nh)
    } finally {
      $g.Dispose()
    }
    $rect = New-Object System.Drawing.Rectangle(0, 0, $nw, $nh)
    $data = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    try {
      $stride = $data.Stride
      $rawBgr = New-Object byte[] ($stride * $nh)
      [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $rawBgr, 0, $rawBgr.Length)
    } finally {
      $bmp.UnlockBits($data)
    }
    [System.IO.File]::WriteAllBytes($outRaw, $rawBgr)
    Write-Output "$nw,$nh,$stride"
  } finally {
    $bmp.Dispose()
  }
} finally {
  $img.Dispose()
}
`;

const WRITE_STRIP_PS = `
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Drawing
$root = Get-Content -LiteralPath $env:MW_SPEC_PATH -Raw -Encoding UTF8 | ConvertFrom-Json
if ($root.panels -is [System.Array]) { $specs = $root.panels } else { $specs = @($root.panels) }
$outPng = $env:MW_OUT_PNG
$targetH = 420
$headerH = 34
$gap = 12
$pad = 12

$bitmaps = @()
$scaledWidths = @()
try {
  foreach ($sp in $specs) {
    $w = [int]$sp.width
    $h = [int]$sp.height
    $bgr = [System.IO.File]::ReadAllBytes($sp.rawPath)
    $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $bitmaps += $bmp
    $rect = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
    $data = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::WriteOnly, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    try {
      $stride = $data.Stride
      if ($bgr.Length -eq ($stride * $h)) {
        [System.Runtime.InteropServices.Marshal]::Copy($bgr, 0, $data.Scan0, $bgr.Length)
      } else {
        $rowBytes = $w * 3
        $padded = New-Object byte[] ($stride * $h)
        for ($y = 0; $y -lt $h; $y++) {
          [System.Buffer]::BlockCopy($bgr, $y * $rowBytes, $padded, $y * $stride, $rowBytes)
        }
        [System.Runtime.InteropServices.Marshal]::Copy($padded, 0, $data.Scan0, $padded.Length)
      }
    } finally {
      $bmp.UnlockBits($data)
    }
    $sw = [Math]::Max(120, [int][Math]::Round($w * ($targetH / [double]$h)))
    $scaledWidths += $sw
  }

  $totalW = ($pad * 2) + ($gap * ($bitmaps.Count - 1))
  foreach ($sw in $scaledWidths) { $totalW += $sw }
  $totalH = ($pad * 2) + $headerH + $targetH

  $canvas = New-Object System.Drawing.Bitmap($totalW, $totalH, [System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
  try {
    $g = [System.Drawing.Graphics]::FromImage($canvas)
    try {
      $g.Clear([System.Drawing.Color]::FromArgb(18, 20, 24))
      $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
      $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
      $font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
      $brushBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(30, 34, 42))
      $brushTxt = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(242, 244, 248))
      $sf = New-Object System.Drawing.StringFormat
      $sf.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter
      $sf.FormatFlags = [System.Drawing.StringFormatFlags]::NoWrap
      try {
        $curX = $pad
        for ($i = 0; $i -lt $bitmaps.Count; $i++) {
          $sw = $scaledWidths[$i]
          $g.FillRectangle($brushBg, $curX, $pad, $sw, $headerH - 4)
          $txtRect = New-Object System.Drawing.RectangleF(($curX + 8), ($pad + 5), ($sw - 16), ($headerH - 8))
          $g.DrawString([string]$specs[$i].label, $font, $brushTxt, $txtRect, $sf)
          $g.DrawImage($bitmaps[$i], $curX, ($pad + $headerH), $sw, $targetH)
          $curX += $sw + $gap
        }
      } finally {
        $sf.Dispose()
        $font.Dispose()
        $brushBg.Dispose()
        $brushTxt.Dispose()
      }
    } finally {
      $g.Dispose()
    }
    $canvas.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png)
  } finally {
    $canvas.Dispose()
  }
} finally {
  foreach ($b in $bitmaps) { $b.Dispose() }
}
`;

export function decodeImageToRgb(imagePath, maxDim = 512) {
  if (!imagePath || !fs.existsSync(imagePath)) {
    throw new Error(`Image file not found: ${imagePath}`);
  }
  const absPath = path.resolve(imagePath);
  const safeMaxDim = Math.max(16, Math.round(Number(maxDim) || 512));
  const tmpRaw = path.join(os.tmpdir(), `malingwarna-dec-${crypto.randomBytes(6).toString("hex")}.raw`);

  try {
    const out = runPowerShellScript(DECODE_IMAGE_PS, {
      MW_SRC_PATH: absPath,
      MW_OUT_RAW: tmpRaw,
      MW_MAX_DIM: String(safeMaxDim),
    }).trim();
    const lastLine = out.split(/\r?\n/).pop().trim();
    const [wStr, hStr, strideStr] = lastLine.split(",");
    const width = Number.parseInt(wStr, 10);
    const height = Number.parseInt(hStr, 10);
    const stride = Number.parseInt(strideStr, 10);
    if (!Number.isFinite(width) || !Number.isFinite(height) || !Number.isFinite(stride) || width <= 0 || height <= 0 || stride < width * 3) {
      throw new Error(`Failed to decode image dimensions for ${absPath}`);
    }
    const bgr = fs.readFileSync(tmpRaw);
    const rgb = new Uint8Array(width * height * 3);
    for (let y = 0; y < height; y++) {
      const rowSrc = y * stride;
      const rowDst = y * width * 3;
      for (let x = 0; x < width; x++) {
        const si = rowSrc + x * 3;
        const di = rowDst + x * 3;
        rgb[di] = bgr[si + 2];
        rgb[di + 1] = bgr[si + 1];
        rgb[di + 2] = bgr[si];
      }
    }
    return { width, height, rgb };
  } finally {
    if (fs.existsSync(tmpRaw)) {
      fs.unlinkSync(tmpRaw);
    }
  }
}

export function writeComparisonStripPng(panels, outPath) {
  if (!Array.isArray(panels) || panels.length === 0) {
    throw new Error("At least one panel is required for comparison strip.");
  }
  const absOut = path.resolve(outPath);
  fs.mkdirSync(path.dirname(absOut), { recursive: true });
  const tempFiles = [];

  try {
    const panelSpecs = panels.map((p, idx) => {
      if (!p || !Number.isInteger(p.width) || !Number.isInteger(p.height) || p.width <= 0 || p.height <= 0) {
        throw new Error(`Invalid panel dimensions at index ${idx}.`);
      }
      if (!p.rgb || p.rgb.length < p.width * p.height * 3) {
        throw new Error(`Invalid panel RGB buffer length at index ${idx}.`);
      }
      // Convert RGB to BGR in Node.js (fast) before passing raw bytes to GDI+
      const pxCount = p.width * p.height;
      const bgr = Buffer.allocUnsafe(pxCount * 3);
      for (let i = 0; i < pxCount; i++) {
        const off = i * 3;
        bgr[off] = p.rgb[off + 2];
        bgr[off + 1] = p.rgb[off + 1];
        bgr[off + 2] = p.rgb[off];
      }
      const tmp = path.join(os.tmpdir(), `malingwarna-p${idx}-${crypto.randomBytes(5).toString("hex")}.raw`);
      fs.writeFileSync(tmp, bgr);
      tempFiles.push(tmp);
      return {
        label: p.label || `Panel ${idx + 1}`,
        width: p.width,
        height: p.height,
        rawPath: tmp,
      };
    });

    const specJson = JSON.stringify({ panels: panelSpecs });
    const specFile = path.join(os.tmpdir(), `malingwarna-spec-${crypto.randomBytes(5).toString("hex")}.json`);
    fs.writeFileSync(specFile, specJson, "utf-8");
    tempFiles.push(specFile);

    runPowerShellScript(WRITE_STRIP_PS, {
      MW_SPEC_PATH: specFile,
      MW_OUT_PNG: absOut,
    });
  } finally {
    for (const f of tempFiles) {
      if (fs.existsSync(f)) {
        fs.unlinkSync(f);
      }
    }
  }
}
