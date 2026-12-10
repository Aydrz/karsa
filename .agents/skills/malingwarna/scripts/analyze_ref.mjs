#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { decodeImageToRgb } from "./image_io.mjs";
import { analyzePixels, suggestBaseRecipe } from "./color_math.mjs";

function parseArgs(argv) {
  const args = {
    ref: null,
    target: null,
    name: "Malingwarna Preset",
    group: "Malingwarna",
    skinGuard: true,
    lockExposure: false,
    maxDim: 384,
    out: null,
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
    if (a === "--ref") { args.ref = takeVal(a, i); i++; }
    else if (a === "--target") { args.target = takeVal(a, i); i++; }
    else if (a === "--name") { args.name = takeVal(a, i); i++; }
    else if (a === "--group") { args.group = takeVal(a, i); i++; }
    else if (a === "--no-skin-guard") { args.skinGuard = false; }
    else if (a === "--lock-exposure") { args.lockExposure = true; }
    else if (a === "--max-dim") { args.maxDim = Number.parseInt(takeVal(a, i), 10) || 384; i++; }
    else if (a === "--out") { args.out = takeVal(a, i); i++; }
    else {
      throw new Error(`Unknown argument: ${a}`);
    }
  }
  return args;
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!args.ref) {
    console.error("Error: --ref <path-to-reference-image> is required.");
    process.exit(1);
  }
  if (!fs.existsSync(args.ref)) {
    console.error(`Error: Reference image not found: ${args.ref}`);
    process.exit(1);
  }
  if (args.target && !fs.existsSync(args.target)) {
    console.error(`Error: Target image not found: ${args.target}`);
    process.exit(1);
  }

  const refImg = decodeImageToRgb(args.ref, args.maxDim);
  const refStats = analyzePixels(refImg.rgb, refImg.width, refImg.height);

  let targetStats = null;
  if (args.target) {
    const tgtImg = decodeImageToRgb(args.target, args.maxDim);
    targetStats = analyzePixels(tgtImg.rgb, tgtImg.width, tgtImg.height);
  }

  const recipe = suggestBaseRecipe(refStats, targetStats, {
    name: args.name,
    group: args.group,
    skinGuard: args.skinGuard,
    lockExposure: args.lockExposure,
  });

  const payload = {
    referencePath: path.resolve(args.ref),
    targetPath: args.target ? path.resolve(args.target) : null,
    reference: refStats,
    target: targetStats,
    recipe,
  };

  const jsonText = JSON.stringify(payload, null, 2) + "\n";
  if (args.out) {
    fs.mkdirSync(path.dirname(path.resolve(args.out)), { recursive: true });
    fs.writeFileSync(args.out, jsonText, "utf-8");
    console.log(`Saved analysis & base recipe JSON to: ${path.resolve(args.out)}`);
  } else {
    process.stdout.write(jsonText);
  }
}

try {
  main();
} catch (err) {
  console.error(`Error: ${err.message}`);
  process.exit(1);
}
