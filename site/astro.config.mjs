import { defineConfig } from "astro/config";
import tailwindcss from "@tailwindcss/vite";

export default defineConfig({
  site: "https://handcut-sh.github.io",
  base: "/shinku",
  vite: { plugins: [tailwindcss()] },
});
