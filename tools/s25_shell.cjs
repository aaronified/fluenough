#!/usr/bin/env node
// Renders the front of appscreen's 3D Samsung Galaxy S25 Ultra on a
// transparent background, twice: with a black screen and with a white one.
// tools/s25_frame.py takes the phone from the first and, from the difference,
// where the screen is and how much of each pixel it covers.
//
//   node tools/s25_shell.cjs <appscreen-dir> <node_modules-dir> <out-dir>
//
// Writes <out-dir>/shell_black.png and <out-dir>/shell_white.png.
//
// appscreen (https://github.com/yuzu-hub/appscreen, MIT) is a web page: this
// serves a checkout of it on 127.0.0.1 and drives it in headless Chromium
// (Playwright, found through NODE_PATH). The scripts the page takes from a
// CDN, three.js 0.128.0 and jszip 3.10.1, are answered from <node_modules-dir>
// (`npm install three@0.128.0 jszip@3.10.1`), and nothing else leaves the
// machine. The model is by mistJS, CC BY 4.0: docs/screenshots/CREDITS.md.

'use strict';

const fs = require('fs');
const http = require('http');
const path = require('path');
const { chromium } = require('playwright');

// The canvas the phone is drawn on: far larger than any picture made of it,
// so that shrinking it smooths the edges (the renderer does not antialias).
const WIDTH = 1400;
const HEIGHT = 2600;

const CDN = {
  '/ajax/libs/jszip/3.10.1/jszip.min.js': 'jszip/dist/jszip.min.js',
  '/ajax/libs/three.js/r128/three.min.js': 'three/build/three.min.js',
  '/npm/three@0.128.0/examples/js/loaders/GLTFLoader.js':
    'three/examples/js/loaders/GLTFLoader.js',
  '/npm/three@0.128.0/examples/js/controls/OrbitControls.js':
    'three/examples/js/controls/OrbitControls.js',
};

const TYPES = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.json': 'application/json',
  '.glb': 'model/gltf-binary',
};

function serve(root) {
  return http.createServer((req, res) => {
    const name = decodeURIComponent(req.url.split('?')[0]);
    const file = path.join(root, name === '/' ? 'index.html' : name);
    if (!file.startsWith(root + path.sep) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) {
      res.writeHead(404).end();
      return;
    }
    res.writeHead(200, { 'content-type': TYPES[path.extname(file)] || 'application/octet-stream' });
    fs.createReadStream(file).pipe(res);
  });
}

async function main() {
  const [appscreen, modules, out] = process.argv.slice(2);
  if (!out) throw new Error('usage: node s25_shell.cjs <appscreen-dir> <node_modules-dir> <out-dir>');
  const server = serve(path.resolve(appscreen));
  await new Promise((done) => server.listen(0, '127.0.0.1', done));
  const origin = `http://127.0.0.1:${server.address().port}`;
  const browser = await chromium.launch({
    args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'],
  });
  try {
    const page = await browser.newPage({ viewport: { width: 1200, height: 900 } });
    const errors = [];
    page.on('pageerror', (e) => errors.push(e.message));
    await page.route('**/*', (route) => {
      const url = new URL(route.request().url());
      if (url.origin === origin) return route.continue();
      const local = CDN[url.pathname];
      if (!local) return route.abort();
      return route.fulfill({ body: fs.readFileSync(path.join(modules, local)), contentType: 'text/javascript' });
    });
    await page.goto(`${origin}/index.html`, { waitUntil: 'load' });
    // The page restores its saved project after loading: let it finish.
    await page.waitForTimeout(2000);
    await page.evaluate(async () => {
      const solid = (colour) =>
        new Promise((done) => {
          const canvas = document.createElement('canvas');
          canvas.width = 1440;
          canvas.height = 3120;
          const context = canvas.getContext('2d');
          context.fillStyle = colour;
          context.fillRect(0, 0, canvas.width, canvas.height);
          const image = new Image();
          image.onload = () => done(image);
          image.src = canvas.toDataURL();
        });
      window.screens = { black: await solid('#000000'), white: await solid('#ffffff') };
      createNewScreenshot(window.screens.black, window.screens.black.src, 'shell', 'en', 'samsung');
      state.selectedIndex = 0;
      // Front on, in the middle, as large as the model is made.
      Object.assign(getScreenshotSettings(), {
        use3D: true,
        device3D: 'samsung',
        scale: 100,
        x: 50,
        y: 50,
        rotation3D: { x: 0, y: 0, z: 0 },
      });
      showThreeJS(true);
      switchPhoneModel('samsung');
    });
    await page.waitForFunction(
      () => phoneModelLoaded && !phoneModelLoading && currentDeviceModel === 'samsung',
      null,
      { timeout: 120000 },
    );
    fs.mkdirSync(out, { recursive: true });
    for (const colour of ['black', 'white']) {
      const url = await page.evaluate(
        ([name, width, height]) => {
          const image = window.screens[name];
          const shot = state.screenshots[0];
          shot.image = image;
          shot.localizedImages = { en: { image, src: image.src, name: 'shell' } };
          updateScreenTexture();
          const canvas = document.createElement('canvas');
          canvas.width = width;
          canvas.height = height;
          renderThreeJSToCanvas(canvas, width, height);
          return canvas.toDataURL('image/png');
        },
        [colour, WIDTH, HEIGHT],
      );
      const file = path.join(out, `shell_${colour}.png`);
      fs.writeFileSync(file, Buffer.from(url.split(',')[1], 'base64'));
      console.log(`wrote ${file}`);
    }
    if (errors.length) console.error(`page errors: ${errors.join('; ')}`);
  } finally {
    await browser.close();
    server.close();
  }
}

main().catch((e) => {
  console.error(e.stack || e.message);
  process.exit(1);
});
