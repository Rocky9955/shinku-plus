import type { APIRoute } from "astro";

export const GET: APIRoute = ({ site }) => {
  const urls = ["https://handcut-sh.github.io/shinku/"];
  const base = site ? new URL("/shinku/", site).toString() : urls[0];
  const xml = `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n  <url><loc>${base}</loc></url>\n</urlset>\n`;
  return new Response(xml, { headers: { "Content-Type": "application/xml; charset=utf-8" } });
};
