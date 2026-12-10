import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import path from "node:path";
import { fileURLToPath } from "node:url";

import {
  rgbToHsl,
  hslToRgb,
  analyzePixels,
  suggestBaseRecipe,
} from "../scripts/color_math.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ANALYZE_CLI = path.resolve(__dirname, "..", "scripts", "analyze_ref.mjs");

function makeSolidRgb(width, height, r, g, b) {
  const buf = new Uint8Array(width * height * 3);
  for (let i = 0; i < width * height; i++) {
    buf[i * 3] = r;
    buf[i * 3 + 1] = g;
    buf[i * 3 + 2] = b;
  }
  return buf;
}

function makeSplitToneFrame(width = 32, height = 32, addNoise = true) {
  const rgb = new Uint8Array(width * height * 3);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const idx = (y * width + x) * 3;
      const noise = addNoise ? ((x + y) % 2 === 0 ? 10 : -10) : 0;
      if (y < height / 2) {
        // Lifted warm shadows (around lum ~46, warm amber tint)
        rgb[idx] = Math.max(0, Math.min(255, 58 + noise));
        rgb[idx + 1] = Math.max(0, Math.min(255, 44 + noise));
        rgb[idx + 2] = Math.max(0, Math.min(255, 30 + noise));
      } else {
        // Rolled cool highlights (around lum ~210, cool blue tint)
        rgb[idx] = Math.max(0, Math.min(255, 195 + noise));
        rgb[idx + 1] = Math.max(0, Math.min(255, 212 + noise));
        rgb[idx + 2] = Math.max(0, Math.min(255, 232 + noise));
      }
    }
  }
  return rgb;
}

test("rgbToHsl and hslToRgb round-trip primary and skin-tone colors within 1 unit", () => {
  const samples = [
    [255, 0, 0],
    [0, 255, 0],
    [0, 0, 255],
    [214, 158, 122],
    [128, 128, 128],
    [24, 30, 36],
  ];
  for (const [r, g, b] of samples) {
    const hsl = rgbToHsl(r, g, b);
    const [r2, g2, b2] = hslToRgb(hsl.h, hsl.s, hsl.l);
    assert.ok(Math.abs(r - r2) <= 1, `R mismatch for ${r},${g},${b} -> ${r2}`);
    assert.ok(Math.abs(g - g2) <= 1, `G mismatch for ${r},${g},${b} -> ${g2}`);
    assert.ok(Math.abs(b - b2) <= 1, `B mismatch for ${r},${g},${b} -> ${b2}`);
  }
});

test("analyzePixels detects lifted warm shadows, cool highlights, and checkerboard grain", () => {
  const stats = analyzePixels(makeSplitToneFrame(32, 32, true), 32, 32);
  assert.equal(stats.isMonochrome, false);
  assert.ok(stats.blackLift >= 20, `expected blackLift >= 20, got ${stats.blackLift}`);
  assert.ok(stats.zones.shadows.hue >= 15 && stats.zones.shadows.hue <= 70, `shadow hue ${stats.zones.shadows.hue}`);
  assert.ok(stats.zones.highlights.hue >= 180 && stats.zones.highlights.hue <= 250, `highlight hue ${stats.zones.highlights.hue}`);
  assert.ok(stats.grainEstimate > 5, `expected grainEstimate > 5, got ${stats.grainEstimate}`);
  assert.ok(stats.hslBands.orange && stats.hslBands.blue);
});

test("analyzePixels and suggestBaseRecipe handle pure monochrome grayscale with zero color grading hues", () => {
  const width = 16;
  const height = 16;
  const rgb = new Uint8Array(width * height * 3);
  for (let i = 0; i < width * height; i++) {
    const v = i % 256;
    rgb[i * 3] = v;
    rgb[i * 3 + 1] = v;
    rgb[i * 3 + 2] = v;
  }
  const stats = analyzePixels(rgb, width, height);
  assert.equal(stats.isMonochrome, true);
  assert.equal(stats.meanSaturation, 0);
  const serialized = JSON.stringify(stats);
  assert.ok(!serialized.includes("NaN") && !serialized.includes("null"));

  const recipe = suggestBaseRecipe(stats, null, { name: "BW Film" });
  assert.equal(recipe.convertToGrayscale, true);
  assert.equal(recipe.basic.saturation, -100);
  assert.equal(recipe.basic.tempDelta, 0);
  assert.equal(recipe.basic.tintDelta, 0);
  assert.equal(recipe.colorGrading.shadowHue, 0);
  assert.equal(recipe.colorGrading.shadowSat, 0);
  assert.equal(recipe.colorGrading.midtoneHue, 0);
  assert.equal(recipe.colorGrading.midtoneSat, 0);
  assert.equal(recipe.colorGrading.highlightHue, 0);
  assert.equal(recipe.colorGrading.highlightSat, 0);
  for (const band of Object.values(recipe.hsl)) {
    assert.deepEqual(band, { hue: 0, sat: 0, lum: 0 });
  }
});

test("analyzePixels and suggestBaseRecipe handle extreme clipped all-white and all-black frames safely", () => {
  for (const val of [0, 255]) {
    const stats = analyzePixels(makeSolidRgb(16, 16, val, val, val), 16, 16);
    assert.ok(Number.isFinite(stats.contrastScore));
    assert.equal(stats.blackLift, 0, `clipped ${val} frame must not report matte blackLift`);
    assert.equal(stats.whiteRollOff, 0, `clipped ${val} frame must not report highlight whiteRollOff`);
    const p = stats.luminancePercentiles;
    assert.ok(p.p01 <= p.p05 && p.p05 <= p.p25 && p.p25 <= p.p50 && p.p50 <= p.p75 && p.p75 <= p.p95 && p.p95 <= p.p99);

    const recipe = suggestBaseRecipe(stats, null, { name: `Clipped ${val}` });
    const luma = recipe.toneCurve.luma;
    for (let i = 1; i < luma.length; i++) {
      assert.ok(luma[i][0] > luma[i - 1][0], "tone curve x must increase strictly");
      assert.ok(luma[i][1] >= luma[i - 1][1], "tone curve y must stay non-decreasing");
    }
    assert.ok(!JSON.stringify(recipe).includes("NaN"));
  }
});

test("high-key and low-key frames are not misclassified as heavy matte fade or highlight roll-off", () => {
  // High-key bright studio frame (no shadow pixels at all, lum ~180..240)
  const highKeyRgb = makeSolidRgb(32, 32, 195, 195, 195);
  const highStats = analyzePixels(highKeyRgb, 32, 32);
  assert.equal(highStats.blackLift, 0, `high-key blackLift should be 0, got ${highStats.blackLift}`);
  const highRecipe = suggestBaseRecipe(highStats, null, { name: "High Key" });
  assert.equal(highRecipe.toneCurve.luma[0][1], 0, "high-key must not lift y0 blacks");
  assert.ok(highRecipe.basic.blacks <= 0, `high-key blacks=${highRecipe.basic.blacks} should be <= 0`);

  // Low-key night frame (no highlight pixels at all, lum ~55)
  const lowKeyRgb = makeSolidRgb(32, 32, 55, 55, 55);
  const lowStats = analyzePixels(lowKeyRgb, 32, 32);
  assert.equal(lowStats.whiteRollOff, 0, `low-key whiteRollOff should be 0, got ${lowStats.whiteRollOff}`);
  const lowRecipe = suggestBaseRecipe(lowStats, null, { name: "Low Key" });
  assert.equal(lowRecipe.toneCurve.luma[4][1], 255, "low-key must not pull down y255 highlights");
  assert.ok(lowRecipe.basic.highlights >= 0, `low-key highlights=${lowRecipe.basic.highlights} should be >= 0`);
});

test("suggestBaseRecipe enforces lockExposure=false and skinGuard hue+sat bounds, relaxing when disabled", () => {
  // Off-center intense red-orange frame (hue ~19.7 deg, offset ~-10.3 deg from 30 deg -> raw hue shift ~-14, sat ~91% -> raw sat shift ~+48)
  const orangeRef = analyzePixels(makeSolidRgb(32, 32, 245, 92, 15), 32, 32);
  const safeRecipe = suggestBaseRecipe(orangeRef, null, {
    name: "Sunset Portrait",
    group: "Malingwarna",
    skinGuard: true,
    lockExposure: false,
  });
  assert.equal(safeRecipe.basic.exposure, 0);
  assert.equal(safeRecipe.hsl.orange.hue, -12, `expected skinGuard orange hue clamp -12, got ${safeRecipe.hsl.orange.hue}`);
  assert.equal(safeRecipe.hsl.orange.sat, 18, `expected skinGuard orange sat clamp 18, got ${safeRecipe.hsl.orange.sat}`);

  const rawRecipe = suggestBaseRecipe(orangeRef, null, {
    name: "Sunset Stylized",
    skinGuard: false,
    lockExposure: true,
  });
  assert.ok(rawRecipe.hsl.orange.hue < safeRecipe.hsl.orange.hue, `expected raw orange hue < -12, got ${rawRecipe.hsl.orange.hue}`);
  assert.ok(rawRecipe.hsl.orange.sat > safeRecipe.hsl.orange.sat, `expected raw orange sat > 18, got ${rawRecipe.hsl.orange.sat}`);
  assert.notEqual(rawRecipe.basic.exposure, 0, "expected lockExposure=true to produce non-zero exposure for lum != 128");
});

test("suggestBaseRecipe Mode 2 (targetStats) computes true deltas across fade, curves, and color grading", () => {
  const refStats = analyzePixels(makeSplitToneFrame(32, 32, false), 32, 32);
  // When target already matches reference identically, Mode 2 must not double-apply fade or split-toning
  const matched = suggestBaseRecipe(refStats, refStats, { name: "Already Matched" });
  assert.equal(matched.basic.contrast, 0);
  assert.equal(matched.basic.highlights, 0);
  assert.equal(matched.basic.shadows, 0);
  assert.equal(matched.basic.blacks, 0);
  assert.equal(matched.basic.whites, 0);
  assert.equal(matched.toneCurve.luma[0][1], 0);
  assert.equal(matched.toneCurve.luma[4][1], 255);
  assert.equal(matched.colorGrading.shadowSat, 0);
  assert.equal(matched.colorGrading.highlightSat, 0);
  assert.equal(matched.toneCurve.red[1][1], 64);
  assert.equal(matched.toneCurve.blue[1][1], 64);
});

test("analyzePixels buckets red hues accurately across the 0/360 degree wrap-around boundary", () => {
  const negRed = analyzePixels(makeSolidRgb(16, 16, 240, 20, 40), 16, 16); // hue ~354.5 deg (-5.5 deg)
  assert.ok(negRed.hslBands.red.coveragePct > 99);
  assert.ok(negRed.hslBands.red.meanHueOffset < 0 && negRed.hslBands.red.meanHueOffset > -15);

  const posRed = analyzePixels(makeSolidRgb(16, 16, 240, 40, 20), 16, 16); // hue ~5.5 deg (+5.5 deg)
  assert.ok(posRed.hslBands.red.coveragePct > 99);
  assert.ok(posRed.hslBands.red.meanHueOffset > 0 && posRed.hslBands.red.meanHueOffset < 15);
});

test("analyzePixels rejects NaN, non-integer, or under-sized buffer dimensions", () => {
  assert.throws(() => analyzePixels(new Uint8Array(12), Number.NaN, 2));
  assert.throws(() => analyzePixels(new Uint8Array(12), 2, Number.NaN));
  assert.throws(() => analyzePixels(new Uint8Array(12), 1.5, 2));
  assert.throws(() => analyzePixels(new Uint8Array(0), 0, 0));
});

test("suggestBaseRecipe prevents double-lifting shadows when matte fade is already in luma curve", () => {
  const darkMatte = analyzePixels(makeSolidRgb(32, 32, 34, 34, 34), 32, 32);
  const recipe = suggestBaseRecipe(darkMatte, null, { name: "Matte Guard" });
  assert.ok(recipe.basic.blacks <= 15, `basic.blacks=${recipe.basic.blacks} should stay <= 15 to avoid double haze`);
  assert.ok(recipe.toneCurve.luma[0][1] <= 30, `luma y0=${recipe.toneCurve.luma[0][1]} should stay <= 30`);
});

test("analyze_ref.mjs exits non-zero with clear error on missing image path", () => {
  let threw = false;
  try {
    execFileSync(process.execPath, [ANALYZE_CLI, "--ref", "Z:\\definitely_missing_malingwarna_file.jpg"], {
      encoding: "utf-8",
      stdio: "pipe",
    });
  } catch (err) {
    threw = true;
    assert.notEqual(err.status, 0);
    const msg = `${err.stderr || ""} ${err.stdout || ""}`.toLowerCase();
    assert.ok(msg.includes("not found") || msg.includes("tidak ditemukan") || msg.includes("missing"));
  }
  assert.equal(threw, true);
});
