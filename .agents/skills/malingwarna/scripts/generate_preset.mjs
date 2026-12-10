#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { decodeImageToRgb, writeComparisonStripPng } from "./image_io.mjs";
import { renderXmp, applyRecipeToRgb, renderCubeLut } from "./preset_engine.mjs";

function parseArgs(argv) {
  const args = {
    recipe: null,
    outXmp: null,
    outCube: null,
    cubeSize: 33,
    ref: null,
    target: null,
    outPreview: null,
    maxDim: 540,
  };
  const takeVal = (flag, idx) => {
    const val = argv[idx + 1];
    if (!val || val.startsWith("--")) {
      throw new Error(`Missing value for flag ${flag}`);
    }
    return val;
  };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--recipe") { args.recipe = takeVal(a, i); i++; }
    else if (a === "--out-xmp") { args.outXmp = takeVal(a, i); i++; }
    else if (a === "--out-cube") { args.outCube = takeVal(a, i); i++; }
    else if (a === "--cube-size") { args.cubeSize = Number.parseInt(takeVal(a, i), 10) || 33; i++; }
    else if (a === "--ref") { args.ref = takeVal(a, i); i++; }
    else if (a === "--target") { args.target = takeVal(a, i); i++; }
    else if (a === "--out-preview") { args.outPreview = takeVal(a, i); i++; }
    else if (a === "--max-dim") { args.maxDim = Number.parseInt(takeVal(a, i), 10) || 540; i++; }
    else {
      throw new Error(`Unknown argument: ${a}`);
    }
  }
  return args;
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!args.recipe || !args.outXmp) {
    console.error("Error: --recipe <json> and --out-xmp <path> are required.");
    process.exit(1);
  }
  if (!fs.existsSync(args.recipe)) {
    console.error(`Error: Recipe file not found: ${args.recipe}`);
    process.exit(1);
  }
  // Validate preview inputs upfront before writing any output files
  if (args.outPreview) {
    if (!args.target) {
      console.error("Error: --target <imagePath> is required when using --out-preview.");
      process.exit(1);
    }
    if (!fs.existsSync(args.target)) {
      console.error(`Error: Target image not found: ${args.target}`);
      process.exit(1);
    }
    if (args.ref && !fs.existsSync(args.ref)) {
      console.error(`Error: Reference image not found: ${args.ref}`);
      process.exit(1);
    }
  }

  const parsed = JSON.parse(fs.readFileSync(args.recipe, "utf-8"));
  const recipe = parsed.recipe ? parsed.recipe : parsed;

  const xmpText = renderXmp(recipe);
  const absXmp = path.resolve(args.outXmp);
  fs.mkdirSync(path.dirname(absXmp), { recursive: true });
  fs.writeFileSync(absXmp, xmpText, "utf-8");
  console.log(`XMP_WRITTEN: ${absXmp}`);

  if (args.outCube) {
    const cubeText = renderCubeLut(recipe, args.cubeSize);
    const absCube = path.resolve(args.outCube);
    fs.mkdirSync(path.dirname(absCube), { recursive: true });
    fs.writeFileSync(absCube, cubeText, "utf-8");
    console.log(`CUBE_WRITTEN: ${absCube}`);
  }

  if (args.outPreview) {
    const panels = [];
    if (args.ref) {
      const refImg = decodeImageToRgb(args.ref, args.maxDim);
      panels.push({ label: "REFERENCE", width: refImg.width, height: refImg.height, rgb: refImg.rgb });
    }
    const tgtImg = decodeImageToRgb(args.target, args.maxDim);
    panels.push({ label: "BEFORE (Target)", width: tgtImg.width, height: tgtImg.height, rgb: tgtImg.rgb });
    const afterRgb = applyRecipeToRgb(tgtImg.rgb, recipe);
    panels.push({
      label: `AFTER (${recipe.name || "Malingwarna"})`,
      width: tgtImg.width,
      height: tgtImg.height,
      rgb: afterRgb,
    });

    const absPreview = path.resolve(args.outPreview);
    writeComparisonStripPng(panels, absPreview);
    console.log(`PREVIEW_WRITTEN: ${absPreview}`);
  }
}

try {
  main();
} catch (err) {
  console.error(`Error: ${err.message}`);
  process.exit(1);
}
