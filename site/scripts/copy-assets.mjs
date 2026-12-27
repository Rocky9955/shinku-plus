import { copyFileSync, existsSync, mkdirSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const siteDir = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const repoDir = resolve(siteDir, "..");
const imgDir = resolve(siteDir, "public/images");
mkdirSync(imgDir, { recursive: true });

copyFileSync(resolve(repoDir, "assets/shinku.png"), resolve(siteDir, "public/shinku.png"));
for (const name of ["shinku.png", "browsers.png", "social-preview.png"]) {
  const src = resolve(repoDir, "docs", name);
  if (existsSync(src)) copyFileSync(src, resolve(imgDir, name));
}
