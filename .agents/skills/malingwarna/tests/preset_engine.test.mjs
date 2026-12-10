import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import crypto from "node:crypto";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";

import { analyzePixels, suggestBaseRecipe } from "../scripts/color_math.mjs";
import { decodeImageToRgb, writeComparisonStripPng } from "../scripts/image_io.mjs";
import {
  normalizeCurve,
  renderXmp,
  applyRecipeToRgb,
  renderCubeLut,
} from "../scripts/preset_engine.mjs";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const GEN_CLI = path.resolve(__dirname, "..", "scripts", "generate_preset.mjs");

function makeIdentityRecipe(overrides = {}) {
  return {
    name: "Identity",
    group: "Test",
    convertToGrayscale: false,
    basic: {
      exposure: 0,
      contrast: 0,
      highlights: 0,
      shadows: 0,
      whites: 0,
      blacks: 0,
      vibrance: 0,
      saturation: 0,
      tempDelta: 0,
      tintDelta: 0,
    },
    toneCurve: {
      luma: [[0, 0], [255, 255]],
      red: [[0, 0], [255, 255]],
      green: [[0, 0], [255, 255]],
      blue: [[0, 0], [255, 255]],
    },
    hsl: {},
    colorGrading: {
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
    },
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
      grainAmount: 0,
      grainSize: 25,
      grainFrequency: 50,
      vignetteAmount: 0,
      sharpness: 0,
    },
    ...overrides,
  };
}

function parseXmlStrictly(xmlText) {
  const tmpXml = path.join(os.tmpdir(), `malingwarna-xml-${crypto.randomBytes(5).toString("hex")}.xmp`);
  fs.writeFileSync(tmpXml, xmlText, "utf-8");
  try {
    const ps = "$ErrorActionPreference='Stop'; [xml]$doc = Get-Content -LiteralPath $env:MW_XML_PATH -Raw -Encoding UTF8; Write-Output $doc.DocumentElement.LocalName";
    const encoded = Buffer.from(ps, "utf16le").toString("base64");
    const root = execFileSync(
      "powershell.exe",
      ["-NoProfile", "-ExecutionPolicy", "Bypass", "-EncodedCommand", encoded],
      { encoding: "utf-8", stdio: ["ignore", "pipe", "pipe"], env: { ...process.env, MW_XML_PATH: tmpXml } }
    ).trim();
    assert.equal(root, "xmpmeta");
  } finally {
    if (fs.existsSync(tmpXml)) fs.unlinkSync(tmpXml);
  }
}

test("normalizeCurve sorts, deduplicates x, skips non-finite points, clamps y, and anchors 0..255", () => {
  const curve = normalizeCurve([
    [128, 300],
    [0, -10],
    [Number.NaN, 100],
    [128, 140],
    [255, 230],
    [60, 70],
  ]);
  assert.equal(curve[0][0], 0);
  assert.equal(curve[0][1], 0);
  assert.equal(curve[curve.length - 1][0], 255);
  assert.equal(curve[curve.length - 1][1], 230);
  for (let i = 1; i < curve.length; i++) {
    assert.ok(curve[i][0] > curve[i - 1][0], "x must be strictly increasing");
    assert.ok(curve[i][1] >= 0 && curve[i][1] <= 255, "y must be clamped 0..255");
  }
});

test("renderXmp outputs strict valid XML with Version 17.4, escaping, exposure omission, and WhiteBalance Custom handling", () => {
  const neutralRecipe = makeIdentityRecipe({
    name: "Contoh & Sunset <1> \"Gold\" 'A'",
    group: "Malingwarna & Preset",
    description: "Warm <film> & 'grain'",
  });
  const xmpNeutral = renderXmp(neutralRecipe);
  parseXmlStrictly(xmpNeutral);
  assert.ok(xmpNeutral.includes('crs:Version="17.4"'));
  assert.ok(xmpNeutral.includes('crs:ProcessVersion="15.4"'));
  assert.ok(xmpNeutral.includes('crs:SupportsAmount="True"'));
  assert.match(xmpNeutral, /crs:UUID="[0-9A-F]{32}"/);
  assert.ok(xmpNeutral.includes("<crs:ToneCurvePV2012>"));
  assert.ok(xmpNeutral.includes("crs:HueAdjustmentOrange="));
  assert.ok(xmpNeutral.includes("crs:SplitToningShadowHue="));
  assert.ok(xmpNeutral.includes("Contoh &amp; Sunset &lt;1&gt; &quot;Gold&quot; &apos;A&apos;"));
  assert.ok(xmpNeutral.includes("Malingwarna &amp; Preset"));
  assert.ok(xmpNeutral.includes("Warm &lt;film&gt; &amp; &apos;grain&apos;"));
  assert.ok(!xmpNeutral.includes("crs:Exposure2012="), "Exposure2012 must be omitted when 0");
  assert.ok(!xmpNeutral.includes("crs:WhiteBalance="), "WhiteBalance must be omitted when temp/tint delta are 0");
  assert.ok(!xmpNeutral.includes("crs:IncrementalTemperature="));

  const customWbRecipe = structuredClone(neutralRecipe);
  customWbRecipe.basic.exposure = 0.45;
  customWbRecipe.basic.tempDelta = 8;
  customWbRecipe.basic.tintDelta = -4;
  const xmpWb = renderXmp(customWbRecipe);
  parseXmlStrictly(xmpWb);
  assert.ok(xmpWb.includes('crs:Exposure2012="+0.45"'));
  assert.ok(xmpWb.includes('crs:WhiteBalance="Custom"'), "Incremental WB must emit crs:WhiteBalance=\"Custom\"");
  assert.ok(xmpWb.includes('crs:IncrementalTemperature="+8"'));
  assert.ok(xmpWb.includes('crs:IncrementalTint="-4"'));
});

test("applyRecipeToRgb reflects identity, lifted warm preset, calibration primaries, and colorGrading lum/balance/blending", () => {
  const width = 8;
  const height = 8;
  const src = new Uint8Array(width * height * 3);
  for (let i = 0; i < width * height; i++) {
    src[i * 3] = (i * 4) % 256;
    src[i * 3 + 1] = (i * 3 + 20) % 256;
    src[i * 3 + 2] = (i * 2 + 40) % 256;
  }

  const identity = makeIdentityRecipe();
  const outId = applyRecipeToRgb(src, identity);
  let maxDiff = 0;
  for (let i = 0; i < src.length; i++) {
    maxDiff = Math.max(maxDiff, Math.abs(src[i] - outId[i]));
  }
  assert.ok(maxDiff <= 1, `Identity maxDiff=${maxDiff}`);

  const lifted = structuredClone(identity);
  lifted.toneCurve.luma = [[0, 28], [128, 134], [255, 232]];
  lifted.colorGrading.shadowHue = 40;
  lifted.colorGrading.shadowSat = 30;
  const blackPixel = new Uint8Array([0, 0, 0]);
  const outBlack = applyRecipeToRgb(blackPixel, lifted);
  assert.ok(outBlack[0] >= 22, `Expected lifted black >= 22, got ${outBlack[0]}`);
  assert.ok(outBlack[0] > outBlack[2], `Expected warm shadow R > B, got ${outBlack}`);

  // Calibration primaries must visibly affect applyRecipeToRgb
  const tealOrangeCal = structuredClone(identity);
  tealOrangeCal.calibration.blueHue = -60;
  tealOrangeCal.calibration.redHue = 40;
  tealOrangeCal.calibration.shadowTint = 40;
  const bluePx = new Uint8Array([40, 80, 220]);
  const calBlue = applyRecipeToRgb(bluePx, tealOrangeCal);
  assert.ok(calBlue[1] > bluePx[1] + 5, `Expected negative blueHue to shift blue toward teal/green, got ${calBlue}`);

  // Color Grading luminance + balance + blending must visibly affect output
  const lumGraded = structuredClone(identity);
  lumGraded.colorGrading.shadowLum = 60;
  lumGraded.colorGrading.highlightLum = -60;
  const darkPx = new Uint8Array([40, 40, 40]);
  const brightPx = new Uint8Array([220, 220, 220]);
  assert.ok(applyRecipeToRgb(darkPx, lumGraded)[0] > 48, "Expected positive shadowLum to brighten shadows");
  assert.ok(applyRecipeToRgb(brightPx, lumGraded)[0] < 212, "Expected negative highlightLum to darken highlights");

  const balLeft = structuredClone(identity);
  balLeft.colorGrading.shadowHue = 35;
  balLeft.colorGrading.shadowSat = 60;
  balLeft.colorGrading.highlightHue = 215;
  balLeft.colorGrading.highlightSat = 60;
  balLeft.colorGrading.balance = -80;
  const balRight = structuredClone(balLeft);
  balRight.colorGrading.balance = 80;
  const midPx = new Uint8Array([128, 128, 128]);
  const outLeft = applyRecipeToRgb(midPx, balLeft);
  const outRight = applyRecipeToRgb(midPx, balRight);
  assert.ok(outLeft[0] - outLeft[2] > outRight[0] - outRight[2], "Expected negative balance to push midtones toward shadow hue vs positive balance toward highlight hue");
});

test("renderCubeLut emits valid 33x33x33 .cube format in Red-fastest order with 35937 RGB rows in [0, 1]", () => {
  const identity = makeIdentityRecipe({ name: "Identity LUT" });
  const cube = renderCubeLut(identity, 33);
  const lines = cube.trim().split(/\r?\n/);
  assert.equal(lines[0], 'TITLE "Identity LUT"');
  assert.ok(lines.includes("LUT_3D_SIZE 33"));
  const dataLines = lines.filter((l) => /^\d+\.\d+\s+\d+\.\d+\s+\d+\.\d+$/.test(l.trim()));
  assert.equal(dataLines.length, 33 * 33 * 33);

  const parseRow = (idx) => dataLines[idx].trim().split(/\s+/).map(Number);
  assert.deepEqual(parseRow(0), [0, 0, 0]);
  // Row 1 is (r=1, g=0, b=0) -> Red varies fastest
  const r1 = parseRow(1);
  assert.ok(r1[0] > 0.02 && r1[1] === 0 && r1[2] === 0, `Expected Red-fastest at row 1, got ${r1}`);
  // Row 33 is (r=0, g=1, b=0) -> Green varies middle
  const g1 = parseRow(33);
  assert.ok(g1[0] === 0 && g1[1] > 0.02 && g1[2] === 0, `Expected Green-middle at row 33, got ${g1}`);
  // Row 33*33 = 1089 is (r=0, g=0, b=1) -> Blue varies slowest (outer loop)
  const b1 = parseRow(1089);
  assert.ok(b1[0] === 0 && b1[1] === 0 && b1[2] > 0.02, `Expected Blue-outer at row 1089, got ${b1}`);

  for (const idx of [0, 1000, 17968, dataLines.length - 1]) {
    const parts = parseRow(idx);
    assert.equal(parts.length, 3);
    for (const v of parts) {
      assert.ok(Number.isFinite(v) && v >= 0 && v <= 1, `Out of range LUT value: ${v}`);
    }
  }
});

test("image_io handles 1-panel PNG strip and Unicode curly single quotes in file paths safely without injection", () => {
  const tmpDir = path.join(os.tmpdir(), `malingwarna-io-${crypto.randomBytes(5).toString("hex")}`);
  fs.mkdirSync(tmpDir, { recursive: true });
  try {
    const panel = {
      label: "SINGLE PANEL",
      width: 16,
      height: 16,
      rgb: new Uint8Array(16 * 16 * 3).fill(140),
    };
    const curlyName = "User\u2019s Photo; Write-Output INJECTED #.png";
    const imgPath = path.join(tmpDir, curlyName);

    // Must succeed for 1 panel AND path with Unicode curly apostrophe + PS command separator
    writeComparisonStripPng([panel], imgPath);
    assert.ok(fs.existsSync(imgPath));
    const sig = fs.readFileSync(imgPath).subarray(0, 4);
    assert.deepEqual([...sig], [0x89, 0x50, 0x4e, 0x47]);

    const decoded = decodeImageToRgb(imgPath, 128);
    assert.ok(decoded.width > 0 && decoded.height > 0);
    assert.equal(decoded.rgb.length, decoded.width * decoded.height * 3);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});

test("generate_preset.mjs self-contained E2E creates .xmp, .cube, and PNG preview and rejects missing recipe or preview args cleanly", () => {
  let threw = false;
  try {
    execFileSync(process.execPath, [GEN_CLI, "--recipe", "Z:\\missing_recipe.json", "--out-xmp", "Z:\\out.xmp"], {
      encoding: "utf-8",
      stdio: "pipe",
    });
  } catch (err) {
    threw = true;
    assert.notEqual(err.status, 0);
  }
  assert.equal(threw, true);

  const tmpDir = path.join(os.tmpdir(), `malingwarna-e2e-${crypto.randomBytes(5).toString("hex")}`);
  fs.mkdirSync(tmpDir, { recursive: true });
  try {
    // Generate self-contained PNG sample inside tmpDir (never skips!)
    const samplePng = path.join(tmpDir, "sample.png");
    const sampleRgb = new Uint8Array(24 * 24 * 3);
    for (let i = 0; i < 24 * 24; i++) {
      sampleRgb[i * 3] = (i * 5) % 256;
      sampleRgb[i * 3 + 1] = 120;
      sampleRgb[i * 3 + 2] = 90;
    }
    writeComparisonStripPng([{ label: "SAMPLE", width: 24, height: 24, rgb: sampleRgb }], samplePng);

    const recipePath = path.join(tmpDir, "recipe.json");
    const outXmp = path.join(tmpDir, "test_preset.xmp");
    const outCube = path.join(tmpDir, "test_lut.cube");
    const outPreview = path.join(tmpDir, "preview.png");
    const stats = analyzePixels(sampleRgb, 24, 24);
    const recipe = suggestBaseRecipe(stats, null, { name: "CLI Test" });
    fs.writeFileSync(recipePath, JSON.stringify({ recipe }), "utf-8");

    // Verify missing --target with --out-preview fails BEFORE writing partial .xmp
    const partialXmp = path.join(tmpDir, "should_not_exist.xmp");
    assert.throws(() => {
      execFileSync(
        process.execPath,
        [GEN_CLI, "--recipe", recipePath, "--out-xmp", partialXmp, "--out-preview", outPreview],
        { encoding: "utf-8", stdio: "pipe" }
      );
    });
    assert.equal(fs.existsSync(partialXmp), false, "Must not write partial .xmp when preview validation fails");

    execFileSync(
      process.execPath,
      [
        GEN_CLI,
        "--recipe", recipePath,
        "--out-xmp", outXmp,
        "--out-cube", outCube,
        "--ref", samplePng,
        "--target", samplePng,
        "--out-preview", outPreview,
      ],
      { encoding: "utf-8", stdio: "pipe" }
    );

    const xmpContent = fs.readFileSync(outXmp, "utf-8");
    parseXmlStrictly(xmpContent);
    assert.ok(xmpContent.includes('crs:PresetType="Normal"'));
    assert.ok(fs.existsSync(outCube) && fs.readFileSync(outCube, "utf-8").includes("LUT_3D_SIZE 33"));
    const pngSig = fs.readFileSync(outPreview).subarray(0, 4);
    assert.deepEqual([...pngSig], [0x89, 0x50, 0x4e, 0x47]);
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});
