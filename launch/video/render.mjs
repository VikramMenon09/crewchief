#!/usr/bin/env node
// Deterministic frame renderer for the Crew Chief launch film.
// Chrome (headless, CDP over the built-in WebSocket) draws window.seek(frame) from scenes/index.html,
// each frame is piped to ffmpeg. Node 24, no npm packages.
//   node launch/video/render.mjs [--from N] [--to N] [--preview] [--out FILE] [--jpeg]
//   node launch/video/render.mjs --stills 100,330,1200   (full-size PNGs to launch/video/out/stills/, no encode)
import { spawn } from 'node:child_process';
import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const CHROME = process.env.CHROME || '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const TOTAL = 3120, FPS = 60;

const args = process.argv.slice(2);
const opt = (name, def) => { const i = args.indexOf(name); return i < 0 ? def : args[i + 1]; };
const preview = args.includes('--preview');
const from = Number(opt('--from', 0));
const to = Number(opt('--to', TOTAL - 1)); // inclusive
const step = preview ? 6 : 1;
const outFps = preview ? 10 : FPS;
const png = !args.includes('--jpeg');
const partial = from !== 0 || to !== TOTAL - 1;
const outDir = path.join(here, 'out');
const out = path.resolve(opt('--out', path.join(outDir, preview ? 'crewchief-preview.mp4' : partial ? `crewchief-part-${from}-${to}.mp4` : 'crewchief-launch.mp4')));
const score = path.join(outDir, 'score.wav');
if (!(from >= 0 && to < TOTAL && from <= to)) { console.error(`bad range ${from}..${to} (0..${TOTAL - 1})`); process.exit(1); }
fs.mkdirSync(path.dirname(out), { recursive: true });

// static server for launch/video (scenes/ plus ../beats.json)
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json' };
const server = http.createServer((req, res) => {
  const p = path.join(here, decodeURIComponent(new URL(req.url, 'http://x').pathname));
  if (!p.startsWith(here) || !fs.existsSync(p) || fs.statSync(p).isDirectory()) { res.writeHead(404).end(); return; }
  res.writeHead(200, { 'content-type': MIME[path.extname(p)] || 'application/octet-stream', 'cache-control': 'no-store' });
  fs.createReadStream(p).pipe(res);
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const webPort = server.address().port;

const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'crewchief-chrome-'));
const dbgPort = 9300 + Math.floor(Math.random() * 500);
const chrome = spawn(CHROME, [
  '--headless=new', `--remote-debugging-port=${dbgPort}`, `--user-data-dir=${profile}`,
  '--window-size=1920,1080', '--hide-scrollbars', '--force-device-scale-factor=1', '--force-color-profile=srgb',
  '--no-first-run', '--no-default-browser-check', '--disable-background-timer-throttling',
  '--disable-renderer-backgrounding', '--disable-backgrounding-occluded-windows', '--font-render-hinting=none',
  'about:blank',
], { stdio: 'ignore' });

let ff;
let cleaned = false;
const cleanup = () => {
  if (cleaned) return; cleaned = true;
  try { chrome.kill('SIGKILL'); } catch {}
  try { ff?.kill('SIGKILL'); } catch {}
  try { server.close(); } catch {}
  try { fs.rmSync(profile, { recursive: true, force: true }); } catch {}
};
process.on('exit', cleanup);
for (const s of ['SIGINT', 'SIGTERM']) process.on(s, () => { cleanup(); process.exit(130); });

async function waitFor(fn, ms = 15000) {
  const t0 = Date.now();
  for (;;) { try { const v = await fn(); if (v) return v; } catch {} if (Date.now() - t0 > ms) throw new Error('timeout'); await new Promise((r) => setTimeout(r, 100)); }
}
const target = await waitFor(async () => (await (await fetch(`http://127.0.0.1:${dbgPort}/json/list`)).json()).find((t) => t.type === 'page'));
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((r, j) => { ws.onopen = r; ws.onerror = j; });
let id = 0; const pending = new Map();
ws.onmessage = (m) => { const d = JSON.parse(m.data); const p = pending.get(d.id); if (p) { pending.delete(d.id); d.error ? p.reject(new Error(JSON.stringify(d.error))) : p.resolve(d.result); } };
const cdp = (method, params = {}) => new Promise((resolve, reject) => { const i = ++id; pending.set(i, { resolve, reject }); ws.send(JSON.stringify({ id: i, method, params })); });

await cdp('Page.enable');
await cdp('Emulation.setDeviceMetricsOverride', { width: 1920, height: 1080, deviceScaleFactor: 1, mobile: false });
await cdp('Page.navigate', { url: `http://127.0.0.1:${webPort}/scenes/index.html?render=1` });
await waitFor(async () => (await cdp('Runtime.evaluate', { expression: "typeof window.seek === 'function'", returnByValue: true })).result.value);
const beatsOk = (await cdp('Runtime.evaluate', { expression: 'window.ready.then(() => window.BEATS_OK)', awaitPromise: true, returnByValue: true })).result.value;
if (beatsOk === false) console.warn('warning: beats.json disagrees with the 120 BPM / 3120 frame grid; the grid constants are used.');

const stills = opt('--stills', '');
if (stills) {
  const dir = path.join(outDir, 'stills'); fs.mkdirSync(dir, { recursive: true });
  for (const f of stills.split(',').map(Number)) {
    await cdp('Runtime.evaluate', { expression: `seek(${f})` });
    const shot = await cdp('Page.captureScreenshot', { format: 'png' });
    fs.writeFileSync(path.join(dir, `f${String(f).padStart(4, '0')}.png`), Buffer.from(shot.data, 'base64'));
  }
  console.log(`wrote ${stills.split(',').length} stills to ${dir}`);
  cleanup(); process.exit(0);
}

// ffmpeg: frames in on stdin, optional score muxed as AAC 320k
const frames = []; for (let f = from; f <= to; f += step) frames.push(f);
const useAudio = !preview && fs.existsSync(score);
const ffArgs = ['-hide_banner', '-loglevel', 'error', '-y', '-f', 'image2pipe', '-framerate', String(outFps), '-c:v', png ? 'png' : 'mjpeg', '-i', '-'];
if (useAudio) ffArgs.push('-ss', String(from / FPS), '-t', String(frames.length / FPS), '-i', score);
ffArgs.push('-vf', 'scale=in_range=full:out_range=limited:out_color_matrix=bt709:in_color_matrix=bt601,format=yuv420p');
if (png) ffArgs[ffArgs.indexOf('in_color_matrix=bt601') ] = 'in_color_matrix=bt709';
ffArgs.push('-c:v', 'libx264', '-preset', 'slow', '-crf', '16', '-r', String(outFps), '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-movflags', '+faststart');
if (useAudio) ffArgs.push('-map', '0:v', '-map', '1:a', '-c:a', 'aac', '-b:a', '320k', '-shortest');
ffArgs.push(out);
ff = spawn('ffmpeg', ffArgs, { stdio: ['pipe', 'inherit', 'inherit'] });
const ffDone = new Promise((r) => ff.on('close', r));
ff.stdin.on('error', () => {});

const t0 = Date.now();
for (let n = 0; n < frames.length; n++) {
  const f = frames[n];
  await cdp('Runtime.evaluate', { expression: `seek(${f})` });
  const shot = await cdp('Page.captureScreenshot', png ? { format: 'png', optimizeForSpeed: true } : { format: 'jpeg', quality: 95 });
  if (!ff.stdin.write(Buffer.from(shot.data, 'base64'))) await new Promise((r) => ff.stdin.once('drain', r));
  if (n % 120 === 0 || n === frames.length - 1) process.stderr.write(`\rframe ${f} (${n + 1}/${frames.length}) ${((Date.now() - t0) / 1000).toFixed(1)}s`);
}
ff.stdin.end();
const code = await ffDone;
process.stderr.write(`\n${code === 0 ? 'wrote' : 'ffmpeg failed for'} ${out} in ${((Date.now() - t0) / 1000).toFixed(1)}s${useAudio ? ' (with score.wav)' : ''}\n`);
cleanup();
process.exit(code === 0 ? 0 : 1);
