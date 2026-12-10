const BAND_CENTERS = {
  red: 0,
  orange: 30,
  yellow: 60,
  green: 120,
  aqua: 180,
  blue: 225,
  purple: 275,
  magenta: 320,
};

const BAND_NAMES = Object.keys(BAND_CENTERS);

function clamp(v, lo, hi) {
  if (!Number.isFinite(v)) return lo;
  return v < lo ? lo : v > hi ? hi : v;
}

function roundInt(v, lo, hi) {
  return Math.round(clamp(v, lo, hi));
}

function circularDelta(hue, center) {
  let d = ((hue - center + 540) % 360) - 180;
  if (d === -180) d = 180;
  return d;
}

export function rgbToHsl(r, g, b) {
  const rn = clamp(r, 0, 255) / 255;
  const gn = clamp(g, 0, 255) / 255;
  const bn = clamp(b, 0, 255) / 255;
  const max = Math.max(rn, gn, bn);
  const min = Math.min(rn, gn, bn);
  const l = (max + min) / 2;
  const d = max - min;
  if (d === 0) {
    return { h: 0, s: 0, l };
  }
  const s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
  let h;
  if (max === rn) {
    h = ((gn - bn) / d + (gn < bn ? 6 : 0)) * 60;
  } else if (max === gn) {
    h = ((bn - rn) / d + 2) * 60;
  } else {
    h = ((rn - gn) / d + 4) * 60;
  }
  return { h: (h + 360) % 360, s, l };
}

export function hslToRgbFloat(h, s, l) {
  const hf = Number.isFinite(h) ? h : 0;
  const hn = (((hf % 360) + 360) % 360) / 360;
  const sn = clamp(s, 0, 1);
  const ln = clamp(l, 0, 1);
  if (sn === 0) {
    return [ln, ln, ln];
  }
  const q = ln < 0.5 ? ln * (1 + sn) : ln + sn - ln * sn;
  const p = 2 * ln - q;
  const hue2rgb = (t) => {
    let tn = t;
    if (tn < 0) tn += 1;
    if (tn > 1) tn -= 1;
    if (tn < 1 / 6) return p + (q - p) * 6 * tn;
    if (tn < 1 / 2) return q;
    if (tn < 2 / 3) return p + (q - p) * (2 / 3 - tn) * 6;
    return p;
  };
  return [
    clamp(hue2rgb(hn + 1 / 3), 0, 1),
    clamp(hue2rgb(hn), 0, 1),
    clamp(hue2rgb(hn - 1 / 3), 0, 1),
  ];
}

export function hslToRgb(h, s, l) {
  const [rf, gf, bf] = hslToRgbFloat(h, s, l);
  return [
    Math.round(rf * 255),
    Math.round(gf * 255),
    Math.round(bf * 255),
  ];
}

function nearestBand(hue) {
  let best = "red";
  let bestDist = 360;
  for (const name of BAND_NAMES) {
    const dist = Math.abs(circularDelta(hue, BAND_CENTERS[name]));
    if (dist < bestDist) {
      bestDist = dist;
      best = name;
    }
  }
  return best;
}

function percentileFromHist(hist, total, q) {
  if (total <= 0) return 0;
  const target = total * q;
  let acc = 0;
  for (let i = 0; i < 256; i++) {
    acc += hist[i];
    if (acc >= target) return i;
  }
  return 255;
}

function summarizeZone(zoneAcc) {
  if (zoneAcc.count === 0) {
    return { hue: 0, sat: 0, lum: 0, count: 0 };
  }
  const r = zoneAcc.r / zoneAcc.count;
  const g = zoneAcc.g / zoneAcc.count;
  const b = zoneAcc.b / zoneAcc.count;
  const hsl = rgbToHsl(r, g, b);
  // Measure chroma relative to neutral gray so highlights with subtle cool/warm tint stay detectable
  const maxC = Math.max(r, g, b);
  const minC = Math.min(r, g, b);
  const chromaStrength = (maxC - minC) / 255;
  const effectiveSat = chromaStrength < 0.012 ? 0 : Math.round(clamp(chromaStrength * 180 + hsl.s * 20, 0, 100));
  return {
    hue: effectiveSat === 0 ? 0 : Math.round(hsl.h),
    sat: effectiveSat,
    lum: Math.round((hsl.l - 0.5) * 200),
    count: zoneAcc.count,
  };
}

function zoneChromaDelta(refZone, tgtZone) {
  const rSat = refZone ? Number(refZone.sat) || 0 : 0;
  const rHue = refZone ? Number(refZone.hue) || 0 : 0;
  if (!tgtZone) {
    return { hue: rHue, sat: rSat };
  }
  const tSat = Number(tgtZone.sat) || 0;
  const tHue = Number(tgtZone.hue) || 0;
  const rRad = (rHue * Math.PI) / 180;
  const tRad = (tHue * Math.PI) / 180;
  const dx = rSat * Math.cos(rRad) - tSat * Math.cos(tRad);
  const dy = rSat * Math.sin(rRad) - tSat * Math.sin(tRad);
  const sat = clamp(Math.hypot(dx, dy), 0, 100);
  if (sat < 0.5) {
    return { hue: 0, sat: 0 };
  }
  const hue = ((Math.atan2(dy, dx) * 180) / Math.PI + 360) % 360;
  return { hue, sat };
}

export function analyzePixels(rgb, width, height) {
  if (
    !rgb ||
    !Number.isInteger(width) ||
    !Number.isInteger(height) ||
    width <= 0 ||
    height <= 0 ||
    rgb.length < width * height * 3
  ) {
    throw new Error("Invalid RGB buffer or dimensions for pixel analysis.");
  }
  const total = width * height;
  const hist = new Uint32Array(256);
  const lumaGrid = new Float32Array(total);

  const zones = {
    shadows: { r: 0, g: 0, b: 0, count: 0 },
    midtones: { r: 0, g: 0, b: 0, count: 0 },
    highlights: { r: 0, g: 0, b: 0, count: 0 },
  };
  const bandAcc = {};
  for (const name of BAND_NAMES) {
    bandAcc[name] = { count: 0, hueDeltaSum: 0, satSum: 0, lumSum: 0 };
  }

  let satSum = 0;
  let chromaPx = 0;
  let warmthSum = 0;
  let tintSum = 0;
  let rMean = 0;
  let gMean = 0;
  let bMean = 0;

  for (let i = 0; i < total; i++) {
    const r = rgb[i * 3];
    const g = rgb[i * 3 + 1];
    const b = rgb[i * 3 + 2];
    rMean += r;
    gMean += g;
    bMean += b;

    const lum = 0.2126 * r + 0.7152 * g + 0.0722 * b;
    lumaGrid[i] = lum;
    hist[clamp(Math.round(lum), 0, 255)]++;

    const lumNorm = lum / 255;
    if (lumNorm < 0.28) {
      zones.shadows.r += r;
      zones.shadows.g += g;
      zones.shadows.b += b;
      zones.shadows.count++;
    } else if (lumNorm <= 0.72) {
      zones.midtones.r += r;
      zones.midtones.g += g;
      zones.midtones.b += b;
      zones.midtones.count++;
    } else {
      zones.highlights.r += r;
      zones.highlights.g += g;
      zones.highlights.b += b;
      zones.highlights.count++;
    }

    warmthSum += (r - b) / 255;
    tintSum += (0.5 * (r + b) - g) / 255;

    const hsl = rgbToHsl(r, g, b);
    satSum += hsl.s;
    if (hsl.s >= 0.05) chromaPx++;

    if (hsl.s >= 0.08 && hsl.l >= 0.06 && hsl.l <= 0.94) {
      const band = nearestBand(hsl.h);
      const bObj = bandAcc[band];
      bObj.count++;
      bObj.hueDeltaSum += circularDelta(hsl.h, BAND_CENTERS[band]);
      bObj.satSum += hsl.s;
      bObj.lumSum += hsl.l;
    }
  }

  const p01 = percentileFromHist(hist, total, 0.01);
  const p05 = percentileFromHist(hist, total, 0.05);
  const p25 = percentileFromHist(hist, total, 0.25);
  const p50 = percentileFromHist(hist, total, 0.50);
  const p75 = percentileFromHist(hist, total, 0.75);
  const p95 = percentileFromHist(hist, total, 0.95);
  const p99 = percentileFromHist(hist, total, 0.99);

  // Only measure matte blackLift when shadow pixels actually exist, and whiteRollOff when highlights exist
  const hasShadows = zones.shadows.count / total >= 0.02;
  const hasHighlights = zones.highlights.count / total >= 0.02;
  const blackLift = hasShadows ? Math.round(clamp(p01, 0, 72)) : 0;
  const whiteRollOff = hasHighlights ? Math.round(clamp(255 - p99, 0, 72)) : 0;

  // High-frequency Laplacian residual for grain estimate
  let grainAcc = 0;
  let grainSamples = 0;
  if (width >= 3 && height >= 3) {
    for (let y = 1; y < height - 1; y++) {
      for (let x = 1; x < width - 1; x++) {
        const idx = y * width + x;
        const center = lumaGrid[idx];
        const neighbors =
          lumaGrid[idx - 1] +
          lumaGrid[idx + 1] +
          lumaGrid[idx - width] +
          lumaGrid[idx + width];
        grainAcc += Math.abs(center - neighbors * 0.25);
        grainSamples++;
      }
    }
  }
  const grainEstimate = grainSamples > 0 ? Number((grainAcc / grainSamples).toFixed(2)) : 0;

  const meanSaturation = Number((satSum / total).toFixed(4));
  const chromaRatio = chromaPx / total;
  const isMonochrome = meanSaturation < 0.015 || chromaRatio < 0.01;

  const hslBands = {};
  for (const name of BAND_NAMES) {
    const bObj = bandAcc[name];
    if (bObj.count === 0) {
      hslBands[name] = { coveragePct: 0, meanHueOffset: 0, meanSat: 0, meanLum: 0 };
    } else {
      hslBands[name] = {
        coveragePct: Number(((bObj.count / total) * 100).toFixed(2)),
        meanHueOffset: Number((bObj.hueDeltaSum / bObj.count).toFixed(1)),
        meanSat: Number(((bObj.satSum / bObj.count) * 100).toFixed(1)),
        meanLum: Number(((bObj.lumSum / bObj.count) * 100).toFixed(1)),
      };
    }
  }

  return {
    dimensions: { width, height },
    luminancePercentiles: { p01, p05, p25, p50, p75, p95, p99 },
    blackLift,
    whiteRollOff,
    contrastScore: Number(((p95 - p05) / 255).toFixed(4)),
    meanRgb: [
      Math.round(rMean / total),
      Math.round(gMean / total),
      Math.round(bMean / total),
    ],
    meanSaturation,
    isMonochrome,
    wbWarmth: Number(((warmthSum / total) * 100).toFixed(1)),
    wbTint: Number(((tintSum / total) * 100).toFixed(1)),
    zones: {
      shadows: summarizeZone(zones.shadows),
      midtones: summarizeZone(zones.midtones),
      highlights: summarizeZone(zones.highlights),
    },
    hslBands,
    grainEstimate,
  };
}

export function suggestBaseRecipe(refStats, targetStats = null, options = {}) {
  const {
    name = "Malingwarna Preset",
    group = "Malingwarna",
    skinGuard = true,
    lockExposure = false,
  } = options;

  const rp = refStats.luminancePercentiles;
  const tp = targetStats ? targetStats.luminancePercentiles : null;
  const baseP50 = tp ? tp.p50 : 128;

  // Exposure kept 0 unless explicitly locked
  let exposure = 0;
  if (lockExposure) {
    exposure = Number(clamp((rp.p50 - baseP50) / 85, -1.5, 1.5).toFixed(2));
  }

  const baseContrast = targetStats ? targetStats.contrastScore : 0.72;
  const contrast = roundInt((refStats.contrastScore - baseContrast) * 75, -35, 45);

  const rawBlackDelta = targetStats
    ? refStats.blackLift - targetStats.blackLift
    : refStats.blackLift;
  const rawWhiteDelta = targetStats
    ? refStats.whiteRollOff - targetStats.whiteRollOff
    : refStats.whiteRollOff;

  const blackLift = roundInt(Math.max(0, rawBlackDelta), 0, 44);
  const whiteRollOff = roundInt(Math.max(0, rawWhiteDelta), 0, 44);
  const blackDeepen = rawBlackDelta < 0 ? roundInt(rawBlackDelta * 0.35, -25, 0) : 0;
  const whiteBoost = rawWhiteDelta < 0 ? roundInt(-rawWhiteDelta * 0.35, 0, 25) : 0;

  // Keep basic sliders restrained so they do not double-stack with ToneCurvePV2012 fade/roll-off
  const highlights = roundInt(-whiteRollOff * 0.55 + whiteBoost, -45, 25);
  const shadows = roundInt(blackLift * 0.35 + blackDeepen * 0.5 - contrast * 0.15, -25, 30);
  const whites = roundInt(-whiteRollOff * 0.35 + whiteBoost * 0.7, -30, 25);
  const blacks = roundInt(blackLift * 0.25 + blackDeepen - (contrast > 15 ? 8 : 0), -25, 12);

  const baseSat = targetStats ? targetStats.meanSaturation : 0.34;
  const satDelta = refStats.isMonochrome ? -100 : roundInt((refStats.meanSaturation - baseSat) * 90, -55, 35);
  const vibrance = refStats.isMonochrome ? 0 : roundInt(-satDelta * 0.25, -20, 25);

  // Subtle WB shift (only relative; skipped for monochrome)
  const baseWarm = targetStats ? targetStats.wbWarmth : 0;
  const baseTint = targetStats ? targetStats.wbTint : 0;
  const tempDelta = refStats.isMonochrome ? 0 : roundInt((refStats.wbWarmth - baseWarm) * 0.35, -18, 18);
  const tintDelta = refStats.isMonochrome ? 0 : roundInt((refStats.wbTint - baseTint) * 0.3, -15, 15);

  // 5-point monotonic luminance tone curve reflecting black lift & highlight roll-off
  const y0 = roundInt(blackLift * 0.6, 0, 28);
  const y64 = roundInt(clamp(64 + (y0 * 0.3) - (contrast * 0.2), y0 + 8, 110), 8, 110);
  const y128 = roundInt(clamp(128 + (rp.p50 - baseP50) * 0.1, y64 + 16, 170), 60, 170);
  const y255 = roundInt(255 - whiteRollOff * 0.55, 224, 255);
  const y192 = roundInt(clamp(192 + (contrast * 0.16) - (whiteRollOff * 0.22), y128 + 16, y255 - 8), 140, 247);

  const lumaCurve = [
    [0, y0],
    [64, y64],
    [128, y128],
    [192, y192],
    [255, y255],
  ];

  // Delta zone vectors (reduces to absolute ref zones in Mode 1, true vector delta in Mode 2)
  const shDelta = refStats.isMonochrome
    ? { hue: 0, sat: 0 }
    : zoneChromaDelta(refStats.zones.shadows, targetStats ? targetStats.zones.shadows : null);
  const midDelta = refStats.isMonochrome
    ? { hue: 0, sat: 0 }
    : zoneChromaDelta(refStats.zones.midtones, targetStats ? targetStats.zones.midtones : null);
  const hiDelta = refStats.isMonochrome
    ? { hue: 0, sat: 0 }
    : zoneChromaDelta(refStats.zones.highlights, targetStats ? targetStats.zones.highlights : null);

  // Subtle RGB channel crossover from shadow/highlight tint delta
  const shWarm = shDelta.sat > 0 ? Math.cos(((shDelta.hue - 35) * Math.PI) / 180) * (shDelta.sat / 100) : 0;
  const hiCool = hiDelta.sat > 0 ? Math.cos(((hiDelta.hue - 210) * Math.PI) / 180) * (hiDelta.sat / 100) : 0;
  const rCurve = [
    [0, 0],
    [64, roundInt(64 + shWarm * 8, 52, 76)],
    [128, 128],
    [192, roundInt(192 - hiCool * 6, 180, 204)],
    [255, 255],
  ];
  const gCurve = [
    [0, 0],
    [64, 64],
    [128, 128],
    [192, 192],
    [255, 255],
  ];
  const bCurve = [
    [0, 0],
    [64, roundInt(64 - shWarm * 9, 50, 78)],
    [128, 128],
    [192, roundInt(192 + hiCool * 8, 180, 206)],
    [255, 255],
  ];

  // 8-channel HSL suggestions
  const hsl = {};
  for (const band of BAND_NAMES) {
    const rb = refStats.hslBands[band];
    const tb = targetStats ? targetStats.hslBands[band] : null;
    if (refStats.isMonochrome || rb.coveragePct < 0.3) {
      hsl[band] = { hue: 0, sat: 0, lum: 0 };
      continue;
    }
    const baseHueOff = tb && tb.coveragePct >= 0.3 ? tb.meanHueOffset : 0;
    const baseBandSat = tb && tb.coveragePct >= 0.3 ? tb.meanSat : 38;
    const baseBandLum = tb && tb.coveragePct >= 0.3 ? tb.meanLum : 50;

    let hAdj = roundInt((rb.meanHueOffset - baseHueOff) * 1.4, -45, 45);
    let sAdj = roundInt((rb.meanSat - baseBandSat) * 0.9, -65, 55);
    let lAdj = roundInt((rb.meanLum - baseBandLum) * 0.5, -35, 35);

    if (skinGuard && band === "orange") {
      hAdj = roundInt(hAdj, -12, 12);
      sAdj = roundInt(sAdj, -20, 18);
      lAdj = roundInt(lAdj, -15, 20);
    } else if (skinGuard && band === "red") {
      hAdj = roundInt(hAdj, -15, 15);
      sAdj = roundInt(sAdj, -25, 20);
      lAdj = roundInt(lAdj, -20, 20);
    }

    hsl[band] = { hue: hAdj, sat: sAdj, lum: lAdj };
  }

  const colorGrading = refStats.isMonochrome
    ? {
        shadowHue: 0,
        shadowSat: 0,
        shadowLum: 0,
        midtoneHue: 0,
        midtoneSat: 0,
        midtoneLum: 0,
        highlightHue: 0,
        highlightSat: 0,
        highlightLum: 0,
        blending: 50,
        balance: 0,
      }
    : {
        shadowHue: roundInt(shDelta.hue, 0, 360),
        shadowSat: roundInt(shDelta.sat * 0.45, 0, 35),
        shadowLum: 0,
        midtoneHue: roundInt(midDelta.hue, 0, 360),
        midtoneSat: roundInt(midDelta.sat * 0.2, 0, 18),
        midtoneLum: 0,
        highlightHue: roundInt(hiDelta.hue, 0, 360),
        highlightSat: roundInt(hiDelta.sat * 0.38, 0, 30),
        highlightLum: 0,
        blending: 75,
        balance: 0,
      };

  const grainAmount = refStats.grainEstimate > 2.5 ? roundInt((refStats.grainEstimate - 2) * 3.2, 0, 35) : 0;

  return {
    name,
    group,
    convertToGrayscale: Boolean(refStats.isMonochrome),
    cameraProfile: "Adobe Color",
    basic: {
      exposure,
      contrast,
      highlights,
      shadows,
      whites,
      blacks,
      texture: 0,
      clarity: 0,
      dehaze: 0,
      vibrance,
      saturation: satDelta,
      tempDelta,
      tintDelta,
    },
    toneCurve: {
      luma: lumaCurve,
      red: rCurve,
      green: gCurve,
      blue: bCurve,
    },
    hsl,
    colorGrading,
    calibration: {
      shadowTint: 0,
      redHue: 0,
      redSat: 0,
      greenHue: 0,
      greenSat: 0,
      blueHue: 0,
      blueSat: 0,
    },
    effects: {
      grainAmount,
      grainSize: grainAmount > 0 ? 35 : 25,
      grainFrequency: 50,
      vignetteAmount: 0,
      sharpness: 35,
    },
  };
}
