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
const rackWithSpatulas = [
  { url: M + 'rack.stl', mat: 'rack', edges: true },
  { url: M + 'spatula_steel.stl', mat: 'steel' },
  { url: M + 'spatula_handles.stl', mat: 'handle' },
];

const VIEWS = {
  '01_hero_with_spatulas': {
    title: 'Spatula drawer rack - v1 (sizes estimated from your photo)',
    subtitle: 'Blades stand on edge in the left cradle; handles rest in offset saddles on the right. Grid = 50 mm.',
    meshes: rackWithSpatulas,
    cam: [90, -300, 400], target: [-195, 42, 8], fov: 34,
  },
  '02_rack_only': {
    title: 'Rack only',
    subtitle: 'Blade cradle (left) + handle cradle (right) + two dovetail rails. Grid = 50 mm.',
    meshes: [{ url: M + 'rack.stl', mat: 'rack', edges: true }],
    cam: [40, -250, 300], target: [-145, 45, 8], fov: 32,
  },
  '03_end_view': {
    title: 'End view of the handle cradle',
    subtitle: 'Each handle slot is shifted sideways by the neck offset, so offset spatulas pack ~21 mm apart.',
    meshes: [
      { url: M + 'handle_cradle_in_place.stl', mat: 'rack', edges: true },
      { url: M + 'spatula_steel.stl', mat: 'steel' },
      { url: M + 'spatula_handles.stl', mat: 'handle', opacity: 0.55 },
    ],
    cam: [600, 45, 28], target: [-150, 45, 28], ortho: 105, grid: false,
  },
  '04_top_view': {
    title: 'Top view',
    subtitle: 'Rack footprint ~232 x 109 mm; spatulas overhang to ~415 mm long. Grid = 50 mm.',
    meshes: rackWithSpatulas,
    cam: [-212, 45, 900], target: [-212, 45, 0], up: [0, 1, 0], ortho: 320,
  },
  '05_print_plate': {
    title: 'Print layout - no supports needed',
    subtitle: 'Cradles print standing on end (strongest slot walls); print the rail twice. Grid = 50 mm.',
    meshes: [{ url: S + 'plate.stl', mat: 'print', edges: true }],
    cam: [73, -150, 330], target: [73, 58, 15], fov: 32,
    floorCenter: [70, 60],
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
