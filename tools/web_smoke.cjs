#!/usr/bin/env node
/*
 * Smoke test of the built web app, in headless Chromium (wiki: Plan-Web-Pwa).
 *
 *   node tools/web_smoke.cjs build/web [--base /fluenough/] [--shots dir]
 *
 * Serves the build under the base path it was built for, opens it as a new
 * visitor and walks: the first frame and title, the first launch's setup
 * (the app's language with the welcome under it, Bengali to learn and the
 * first lessons, with the offer to find its level), the first lesson as far
 * as its first card (past the question whether its letters show and the
 * guide to its script), which is closed again, then the four tabs (Today,
 * Decks, Progress, Settings, which draws no Reminders or Updates row in a
 * browser), and a reload, which opens the app on Today because progress and
 * settings are kept in the browser. The page must raise no uncaught error and
 * log no console error, and the manifest and the service worker must not get
 * in the way.
 *
 * Needs Playwright (`npm install playwright`, `npx playwright install
 * chromium`) and network access, because the first decks are downloaded
 * from GitHub. Exits 0 when everything held, 1 with the problems listed.
 *
 * Flutter draws to a canvas, so the page is read through its accessibility
 * tree, which Flutter builds once its hidden placeholder button is pressed.
 */
'use strict';

const fs = require('fs');
const http = require('http');
const path = require('path');
const { chromium } = require('playwright');

const args = process.argv.slice(2);
const flag = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : fallback;
};
const root = path.resolve(args.find((a) => !a.startsWith('--') && args.indexOf(a) === 0) || 'build/web');
const base = flag('--base', '/fluenough/');
const shots = flag('--shots', '');

const TYPES = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.mjs': 'text/javascript',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.otf': 'font/otf',
  '.ttf': 'font/ttf',
  '.css': 'text/css',
  '.ico': 'image/x-icon',
  '.svg': 'image/svg+xml',
};

function serve() {
  const server = http.createServer((req, res) => {
    let p = decodeURIComponent(req.url.split('?')[0]);
    if (!p.startsWith(base)) {
      res.writeHead(404);
      return res.end();
    }
    p = p.slice(base.length) || 'index.html';
    const file = path.join(root, p);
    if (!file.startsWith(root) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) {
      res.writeHead(404);
      return res.end();
    }
    res.writeHead(200, { 'content-type': TYPES[path.extname(file)] || 'application/octet-stream' });
    fs.createReadStream(file).pipe(res);
  });
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve(server)));
}

let offline = false; // failed requests are expected while offline
const problems = [];
const problem = (text) => {
  problems.push(text);
  console.log(`  PROBLEM ${text}`);
};

async function main() {
  if (!fs.existsSync(path.join(root, 'index.html'))) {
    console.error(`No index.html in ${root}: build the web app first.`);
    process.exit(2);
  }
  const server = await serve();
  const origin = `http://127.0.0.1:${server.address().port}`;
  const browser = await chromium.launch({
    args: [
      // CanvasKit needs WebGL; a headless runner has software GL only.
      '--use-gl=angle',
      '--use-angle=swiftshader',
      '--enable-unsafe-swiftshader',
      // A microphone that plays a beep, allowed without a prompt.
      '--use-fake-device-for-media-stream',
      '--use-fake-ui-for-media-stream',
    ],
  });
  const context = await browser.newContext({
    viewport: { width: 430, height: 900 },
    locale: 'en-US',
    permissions: ['microphone'],
  });
  const page = await context.newPage();

  page.on('pageerror', (e) => problem(`uncaught error: ${String(e).split('\n')[0]}`));
  page.on('console', (m) => {
    if (m.type() !== 'error' || offline) return;
    problem(`console error: ${m.text().slice(0, 300)}`);
  });
  page.on('response', (r) => {
    if (r.url().startsWith(origin) && r.status() >= 400) {
      problem(`${r.status()} for ${r.url().slice(origin.length)}`);
    }
  });

  let n = 0;
  const shot = async (name) => {
    if (!shots) return;
    fs.mkdirSync(shots, { recursive: true });
    await page.screenshot({ path: path.join(shots, `${String(++n).padStart(2, '0')}-${name}.png`) });
  };

  // Every labelled node of the accessibility tree: [role, label].
  const nodes = () =>
    page.$$eval('flt-semantics', (els) =>
      els
        .map((e) => [e.getAttribute('role') || '', e.getAttribute('aria-label') || e.textContent || ''])
        .filter(([, label]) => label),
    );
  const has = async (text) => (await nodes()).some(([, label]) => label.includes(text));
  const waitFor = async (text, what, timeout = 30000) => {
    const end = Date.now() + timeout;
    while (Date.now() < end) {
      if (await has(text)) return;
      await page.waitForTimeout(250);
    }
    const seen = (await nodes()).map(([role, label]) => `${role}:${label.slice(0, 40)}`);
    throw new Error(`${what}: no "${text}" within ${timeout / 1000}s; saw ${JSON.stringify(seen).slice(0, 600)}`);
  };
  // Presses the first node whose label has [text], at its centre.
  const press = async (text, roles = ['button', 'tab', 'checkbox', 'radio']) => {
    await waitFor(text, `press ${text}`, 15000);
    const box = await page.evaluateHandle(
      ([t, rs]) => {
        for (const e of document.querySelectorAll('flt-semantics')) {
          const label = e.getAttribute('aria-label') || e.textContent || '';
          if (rs.includes(e.getAttribute('role') || '') && label.includes(t)) return e;
        }
        return null;
      },
      [text, roles],
    );
    const el = box.asElement();
    if (!el) throw new Error(`press ${text}: no such control`);
    const rect = await el.boundingBox();
    await page.mouse.click(rect.x + rect.width / 2, rect.y + rect.height / 2);
    await page.waitForTimeout(700);
  };
  const step = async (name, body) => {
    process.stdout.write(`- ${name}\n`);
    try {
      await body();
    } catch (e) {
      problem(`${name}: ${e.message}`);
      await shot(`failed-${name.replace(/\W+/g, '-')}`);
      throw e;
    }
  };
  const openApp = async () => {
    await page.goto(`${origin}${base}`);
    await page.waitForSelector('flt-glass-pane', { state: 'attached', timeout: 60000 });
    // Flutter builds the accessibility tree once this button is pressed.
    await page.waitForSelector('flt-semantics-placeholder', { state: 'attached', timeout: 60000 });
    await page.evaluate(() => document.querySelector('flt-semantics-placeholder').click());
  };
  // The launch's deck update check can finish at any time while the tab bar
  // draws, and its modal dialog then hides Today. So can the question whether
  // the letters of a new script show. Wait for Today, answering "Not now" to
  // the one and "Yes, they show" to the other whenever it is up; done once
  // Today is visible with neither on two polls in a row, 2.5 s apart.
  const waitForToday = async (what, timeout) => {
    const end = Date.now() + timeout;
    let clean = 0;
    while (Date.now() < end) {
      if (await has('Deck updates')) {
        console.log('  a deck update was offered on the launch: answered "Not now"');
        await press('Not now', ['button']);
        clean = 0;
      } else if (await has('Yes, they show')) {
        console.log('  asked whether the letters show: answered "Yes, they show"');
        await press('Yes, they show', ['button']);
        await press('Done', ['button']);
        clean = 0;
      } else if (await has('Today')) {
        if (++clean >= 2) return;
        await page.waitForTimeout(2500);
        continue;
      } else {
        clean = 0;
      }
      await page.waitForTimeout(250);
    }
    throw new Error(`${what}: no "Today" within ${timeout / 1000}s`);
  };
  const scrollDown = async () => {
    await page.mouse.move(215, 450);
    await page.mouse.wheel(0, 500);
    await page.waitForTimeout(500);
  };

  try {
    await step('the first frame and the title', async () => {
      await openApp();
      const title = await page.title();
      if (title !== 'Fluenough') throw new Error(`title is "${title}"`);
      await waitFor('Choose the app’s language', "the app's language", 60000);
      await shot('app-language');
    });

    await step("setup: the app's language with the welcome, and what to learn", async () => {
      await waitFor('No account needed', 'the welcome under the languages');
      await press('English', ['radio']);
      await press('Next', ['button']);
      await waitFor('What do you want to learn?', 'what to learn');
      // The list arrives with the deck index from GitHub.
      await waitFor('Bengali', 'the list of languages', 150000);
      await press('Bengali', ['button']);
      await shot('learn');
      await press('Start বাংলা', ['button']);
    });

    await step('the first lessons come down, with the offer to find the level', async () => {
      // Downloaded from GitHub before the first lesson opens.
      await waitFor('Your first lessons are here', 'the first lessons', 150000);
      // Bengali has levels to find.
      await waitFor('I already know some', 'the Find my level link');
      await shot('first-lessons');
      await press('Start বাংলা', ['button']);
    });

    await step('the first lesson opens, and is closed', async () => {
      // Before the first card: whether the letters of the new script show,
      // and the guide to the script. A card has "End session".
      const end = Date.now() + 150000;
      while (!(await has('End session'))) {
        if (await has('Yes, they show')) {
          console.log('  asked whether the letters show: answered "Yes, they show"');
          await press('Yes, they show', ['button']);
          await press('Done', ['button']);
        } else if (await has('Start the letters')) {
          await press('Start the letters', ['button']);
        } else if (Date.now() > end) {
          const seen = (await nodes()).map(([role, label]) => `${role}:${label.slice(0, 40)}`);
          throw new Error(`no first card within 150s; saw ${JSON.stringify(seen).slice(0, 600)}`);
        } else {
          await page.waitForTimeout(250);
        }
      }
      await shot('first-lesson');
      // Nothing is answered yet, so it closes at once.
      await press('End session', ['button']);
    });

    await step('Today, Decks, Progress and Settings are reachable', async () => {
      // The catalogue may still be reading the decks.
      await waitForToday('the tab bar', 150000);
      await page.waitForTimeout(1000);
      const tabs = [
        // The first lesson was opened and closed: the seconds its clock ran
        // are spent of today's minutes (#886), so the button reads Continue.
        ['Today', 'Continue'],
        // The hours show only once the whole course has arrived from GitHub.
        ['Decks', 'hours left', 150000],
        ['Progress', 'No reviews yet'],
        ['Settings', 'Support'],
      ];
      for (const [tab, marker, timeout = 20000] of tabs) {
        await press(tab, ['tab']);
        if (tab === 'Settings') {
          for (let i = 0; i < 8 && !(await has('Support')); i++) await scrollDown();
        }
        await waitFor(marker, `the ${tab} tab`, timeout);
        await shot(`tab-${tab.toLowerCase()}`);
      }
    });

    await step('Settings draws no Reminders or Updates row', async () => {
      // The list builds its rows as they scroll into view: back to the top,
      // then down, noting every label on the way.
      await page.mouse.move(215, 450);
      await page.mouse.wheel(0, -3000);
      await page.waitForTimeout(500);
      const seen = new Set();
      for (let i = 0; i < 8; i++) {
        for (const [, label] of await nodes()) seen.add(label);
        await scrollDown();
      }
      const all = [...seen].join('\n');
      if (!/Your languages/.test(all) || !/Your data/.test(all)) throw new Error('the Your languages or Your data row is missing, so the list was not read');
      if (/Reminders|Daily reminder/.test(all)) throw new Error('Settings draws Reminders in a browser');
      if (/\bUpdates\b/.test(all)) throw new Error('Settings draws Updates in a browser');
    });

    await step('a reload opens the app on Today: progress and settings are kept', async () => {
      await openApp();
      // The decks come from the decks repository on GitHub, which changes under
      // the test: if the launch finds a deck update, the learner's answer is
      // "Not now". What is tested is the kept progress, not the live decks.
      await waitForToday('the tab bar after a reload', 60000);
      if ((await has('Choose the app’s language')) || (await has('I have a backup file'))) {
        throw new Error('first launch again after a reload');
      }
    });

    await step('the manifest and the service worker do not get in the way', async () => {
      const manifest = await page.evaluate(async (b) => {
        const link = document.querySelector('link[rel="manifest"]');
        if (!link) return { error: 'no <link rel="manifest">' };
        const r = await fetch(link.href);
        if (!r.ok) return { error: `manifest ${r.status}` };
        return r.json();
      }, base);
      if (manifest.error) throw new Error(manifest.error);
      for (const key of ['name', 'start_url', 'display', 'icons']) {
        if (!manifest[key] || (Array.isArray(manifest[key]) && !manifest[key].length)) {
          throw new Error(`manifest has no ${key}`);
        }
      }
      for (const icon of manifest.icons) {
        const r = await page.request.get(new URL(icon.src, `${origin}${base}`).toString());
        if (!r.ok()) throw new Error(`icon ${icon.src} is ${r.status()}`);
      }
      // A page under a service worker must still be there offline; one
      // without (the worker is not registered yet) is left alone.
      const controlled = await page.evaluate(async () => {
        if (!('serviceWorker' in navigator)) return false;
        const registrations = await navigator.serviceWorker.getRegistrations();
        return registrations.some((r) => r.active) && !!navigator.serviceWorker.controller;
      });
      console.log(`  service worker controls the page: ${controlled}`);
      if (controlled) {
        offline = true;
        await context.setOffline(true);
        await openApp();
        await waitForToday('the app offline, under its service worker', 60000);
        await context.setOffline(false);
        offline = false;
      }
    });
  } catch (e) {
    console.log(`stopped: ${e.message}`);
  }

  await browser.close();
  server.close();
  if (problems.length) {
    console.log(`\n${problems.length} problem(s):`);
    for (const p of problems) console.log(`  - ${p}`);
    process.exit(1);
  }
  console.log('\nThe web app passed its smoke test.');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
