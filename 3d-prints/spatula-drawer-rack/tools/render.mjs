// Render preview PNGs of the rack with three.js in headless Chromium.
// Needs: three.js (npm i three) and Playwright with a Chromium build.
//   THREE_DIR=/path/to/node_modules/three node tools/render.mjs
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const THREE_DIR = process.env.THREE_DIR;
if (!THREE_DIR) { console.error('Set THREE_DIR to node_modules/three'); process.exit(1); }

const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.stl': 'model/stl' };
const server = http.createServer((req, res) => {
  const url = decodeURIComponent(req.url.split('?')[0]);
  const file = url.startsWith('/three/')
    ? path.join(THREE_DIR, url.slice('/three/'.length))
    : path.join(ROOT, url);
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); res.end(); return; }
    res.writeHead(200, { 'Content-Type': TYPES[path.extname(file)] || 'application/octet-stream' });
    res.end(data);
  });
}).listen(0);
const port = server.address().port;

const M = '/renders/mesh/';
const S = '/stl/';
const combWithSpatulas = [
  { url: M + 'comb_in_place.stl', mat: 'rack', edges: true },
  { url: M + 'spatula_steel.stl', mat: 'steel' },
  { url: M + 'spatula_handles.stl', mat: 'handle' },
];
const drawer = [
  { url: M + 'drawer_floor.stl', mat: 'liner' },
  { url: M + 'drawer_walls.stl', mat: 'wood', opacity: 0.6 },
  { url: M + 'drawer_tray.stl', mat: 'tray' },
  { url: M + 'drawer_bamboo.stl', mat: 'bamboo' },
  { url: M + 'drawer_bowl.stl', mat: 'glass' },
];
const noWalls = drawer.filter((m) => !m.url.includes('walls'));

const VIEWS = {
  '01_in_drawer': {
    title: 'Spatula comb - v3, your layout',
    subtitle: 'One comb holds all four blades on edge; the handles splay freely like your mock-up (walls hidden).',
    meshes: [...noWalls, ...combWithSpatulas],
    cam: [-470, -300, 430], target: [-200, 70, 0], fov: 36, grid: false, floorColor: 0xb98b5e,
  },
  '02_in_drawer_top': {
    title: 'Top view in your drawer (drawer front at the bottom, right wall at the right)',
    subtitle: 'Comb sits 7.2-10.2 in from the right wall, against the drawer front. Bowl pushed to the left wall.',
    meshes: [...drawer, ...combWithSpatulas],
    cam: [-283, 110, 900], target: [-283, 110, 0], up: [0, 1, 0], ortho: 420, grid: false, floorColor: 0xb98b5e,
  },
  '03_comb': {
    title: 'The comb (3 x 3.9 in, 1.65 in tall)',
    subtitle: 'Front slot (low front fin) = 4 in turner, then scraper, then the two 3 in turners. Grid = 50 mm.',
    meshes: [{ url: M + 'comb_in_place.stl', mat: 'rack', edges: true }],
    cam: [-90, -140, 170], target: [-221, 50, 15], fov: 32, floorCenter: [-220, 60],
  },
  '04_end_view': {
    title: 'End view (looking from the right wall)',
    subtitle: 'Blades stand on a 1 mm floor: the 4 in blade tops out at 102.6 mm, under the 108 mm (4.25 in) ceiling.',
    meshes: [
      { url: M + 'drawer_ceiling.stl', mat: 'wood' },
      { url: M + 'comb_in_place.stl', mat: 'rack', edges: true },
      { url: M + 'spatula_steel.stl', mat: 'steel', opacity: 0.8 },
    ],
    cam: [400, 55, 60], target: [-200, 55, 60], ortho: 150, grid: false,
  },
  '05_print': {
    title: 'Print it standing on end - no supports',
    subtitle: 'Every layer is the same cross-section, so the slot walls are as strong as possible. ~1.5-2 h.',
    meshes: [{ url: S + 'comb.stl', mat: 'print', edges: true }],
    cam: [190, -150, 170], target: [50, 22, 35], fov: 32, floorCenter: [50, 40],
  },
};

const only = process.argv.slice(2);
const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1200, height: 800 }, deviceScaleFactor: 2 });
page.on('console', (m) => { if (m.type() === 'error') console.error('page:', m.text()); });
page.on('pageerror', (e) => console.error('pageerror:', e.message));
for (const [name, view] of Object.entries(VIEWS)) {
  if (only.length && !only.includes(name)) continue;
  await page.goto(`http://localhost:${port}/tools/render.html?view=${encodeURIComponent(JSON.stringify(view))}`);
  await page.waitForFunction(() => window.__done === true, null, { timeout: 60000 });
  const out = path.join(ROOT, 'renders', name + '.png');
  await page.screenshot({ path: out });
  console.log('wrote', path.relative(ROOT, out));
}
await browser.close();
server.close();
