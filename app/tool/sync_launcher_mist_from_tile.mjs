#!/usr/bin/env node
/**
 * Regenerate default (mist) legacy mipmap launcher PNGs from assets/brand/xrk-mark-tile.png.
 *
 *   node tool/sync_launcher_mist_from_tile.mjs
 *
 * Adaptive icons (API 26+) already use vector drawables; these PNGs are the
 * pre-26 / installer / store fallbacks. The tile already has rounded corners —
 * resize preserves alpha. `_round` variants get a circular mask.
 *
 * Requires `sharp` (resolved from sibling XRK-harness desktop package, or PATH).
 */
import { createRequire } from "node:module";
import { existsSync, mkdirSync, readdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const APP = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const TILE = path.join(APP, "assets", "brand", "xrk-mark-tile.png");
const RES = path.join(APP, "android", "app", "src", "main", "res");
const HARNESS = path.resolve(APP, "..", "..", "XRK-harness");

/** Android density → launcher icon px (mdpi baseline 48). */
const DENSITIES = {
  "mipmap-mdpi": 48,
  "mipmap-hdpi": 72,
  "mipmap-xhdpi": 96,
  "mipmap-xxhdpi": 144,
  "mipmap-xxxhdpi": 192,
};

function loadSharp() {
  const attempts = [
    path.join(HARNESS, "apps", "desktop", "package.json"),
    path.join(HARNESS, "package.json"),
    path.join(APP, "package.json"),
  ];
  for (const pkg of attempts) {
    try {
      return createRequire(pkg)("sharp");
    } catch {
      // next
    }
  }
  const pnpm = path.join(HARNESS, "node_modules", ".pnpm");
  if (existsSync(pnpm)) {
    for (const entry of readdirSync(pnpm)) {
      if (!entry.startsWith("sharp@")) continue;
      const mod = path.join(pnpm, entry, "node_modules", "sharp");
      if (existsSync(path.join(mod, "package.json"))) {
        return createRequire(path.join(mod, "package.json"))(mod);
      }
    }
  }
  throw new Error("sharp not found (install in XRK-harness desktop or set NODE_PATH)");
}

/**
 * Circular alpha mask (fully opaque disk).
 * @param {typeof import("sharp")} sharp
 * @param {number} size
 */
function circleMask(sharp, size) {
  const r = size / 2;
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${size}" height="${size}">
  <circle cx="${r}" cy="${r}" r="${r}" fill="white"/>
</svg>`;
  return sharp(Buffer.from(svg)).ensureAlpha().png().toBuffer();
}

if (!existsSync(TILE)) {
  throw new Error(`missing brand tile: ${TILE}`);
}

const sharp = loadSharp();
const tile = await sharp(TILE).ensureAlpha().png().toBuffer();

for (const [folder, size] of Object.entries(DENSITIES)) {
  const dir = path.join(RES, folder);
  mkdirSync(dir, { recursive: true });
  const rounded = await sharp(tile)
    .resize(size, size, { fit: "cover" })
    .png()
    .toBuffer();
  writeFileSync(path.join(dir, "ic_launcher.png"), rounded);
  writeFileSync(path.join(dir, "ic_launcher_foreground.png"), rounded);

  const mask = await circleMask(sharp, size);
  const circular = await sharp(rounded)
    .composite([{ input: mask, blend: "dest-in" }])
    .png()
    .toBuffer();
  writeFileSync(path.join(dir, "ic_launcher_round.png"), circular);
  process.stdout.write(`sync_launcher_mist: ${folder} ${size}px\n`);
}

process.stdout.write("sync_launcher_mist: done (rounded tile → mist mipmaps)\n");
