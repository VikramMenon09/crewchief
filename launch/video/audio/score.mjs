// Crew Chief launch film: score + sound design, synthesized in plain JS (no deps).
// Run: node launch/video/audio/score.mjs  ->  launch/video/out/score.wav + launch/video/beats.json
import { writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';

const VIDEO = join(import.meta.dirname, '..');
const SR = 48000, BPM = 120, BEAT = 60 / BPM, BAR = 4 * BEAT, BARS = 26;
const DUR = BARS * BAR, N = DUR * SR; // 52 s, 2,496,000 frames
const GAIN = Number(process.env.GAIN ?? 0.71); // pre-limiter gain, tuned for -14 LUFS
const CEIL = 0.8; // limiter ceiling (about -1.9 dBFS)

const T = (bar, beat = 1) => (bar - 1) * BAR + (beat - 1) * BEAT;

// Every named moment: [name, bar, beat]. The schedule and beats.json both read this list.
const CUES = [
  ['shot1_start', 1, 1], ['ticks_quarters', 1, 1], ['ticks_eighths', 3, 1],
  ['punchline-hit', 3, 3], ['shot2_start', 4, 1], ['sub_enter', 4, 1], ['ticks_out', 6, 3], ['tape_stop', 6, 4],
  ['shot3_start', 7, 1], ['kick_single', 7, 1], ['riser_start', 8, 1],
  ['shot4_start', 9, 1], ['plan_click_row1', 9, 1], ['plan_click_row2', 9, 3],
  ['plan_click_row3', 10, 1], ['plan_click_last_line', 10, 3],
  ['riser_cut', 11, 1], ['shot5_start', 11, 1], ['silence_start', 11, 1],
  ['silence_end', 12, 1], ['key_click_O', 12, 1], ['key_click_K', 12, 2], ['drop', 12, 3],
  ['shot6_start', 13, 1], ['kick_four_on_floor', 13, 1], ['chime_haiku', 13, 1],
  ['chime_sonnet', 15, 1], ['chime_opus', 17, 1], ['snare_roll', 18, 4],
  ['shot7_start', 19, 1], ['bass_enter', 19, 1], ['clap_1', 19, 1], ['clap_2', 20, 1],
  ['clap_3_kick_out', 21, 1], ['kick_back', 21, 2], ['clap_4', 22, 1], ['snare_fill', 22, 4],
  ['shot8_start', 23, 1], ['drums_out', 23, 1], ['pluck_1_bar', 23, 1], ['pluck_2_dot1', 23, 2],
  ['pluck_3_dot2', 23, 3], ['pluck_4_dot3', 23, 4], ['chord_soft', 24, 1],
  ['shot9_start', 25, 1], ['click_cmd1', 25, 1], ['click_cmd2', 25, 3], ['url-click', 25, 4], ['logo_hit', 26, 1],
  ['end', 27, 1],
];
const at = (name) => { const c = CUES.find((x) => x[0] === name); if (!c) throw new Error(name); return T(c[1], c[2]); };

// ---------- DSP helpers ----------
let seed = 0x1badf00d;
const rnd = () => { seed = (seed + 0x6d2b79f5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const TAU = Math.PI * 2;
const mk = (d) => new Float64Array(Math.round(d * SR));
const noise = (d) => { const s = mk(d); for (let i = 0; i < s.length; i++) s[i] = rnd() * 2 - 1; return s; };
// linear attack/release so no voice starts or ends on a click
const ramp = (s, a = 0.003, r = 0.01) => {
  const n = s.length, A = Math.max(1, (a * SR) | 0), R = Math.max(1, (r * SR) | 0);
  for (let i = 0; i < n; i++) s[i] *= Math.min(1, i / A, (n - 1 - i) / R);
  return s;
};
// raised-cosine fade to zero over the last `len` seconds
const fadeOut = (s, len) => { const m = Math.round(len * SR), n = s.length; for (let i = 0; i < m && i < n; i++) s[n - 1 - i] *= 0.5 - 0.5 * Math.cos(Math.PI * i / m); return s; };
// TPT state-variable filter; fc may be a number or fn(i). mode: low | high | band
function svf(x, fc, q, mode) {
  const y = new Float64Array(x.length), k = 1 / q; let s1 = 0, s2 = 0;
  for (let i = 0; i < x.length; i++) {
    const g = Math.tan(Math.PI * Math.min(typeof fc === 'function' ? fc(i) : fc, 20000) / SR);
    const a1 = 1 / (1 + g * (g + k)), a2 = g * a1, a3 = g * a2;
    const v3 = x[i] - s2, v1 = a1 * s1 + a2 * v3, v2 = s2 + a2 * s1 + a3 * v3;
    s1 = 2 * v1 - s1; s2 = 2 * v2 - s2;
    y[i] = mode === 'low' ? v2 : mode === 'band' ? v1 * k : x[i] - k * v1 - v2;
  }
  return y;
}

// ---------- mix bus ----------
const L = new Float64Array(N), R = new Float64Array(N);
function put(t, sig, g = 1, pan = 0) {
  const st = Array.isArray(sig), l = st ? sig[0] : sig, r = st ? sig[1] : sig;
  const gl = st ? g : g * Math.cos((pan + 1) * Math.PI / 4), gr = st ? g : g * Math.sin((pan + 1) * Math.PI / 4);
  const i0 = Math.round(t * SR);
  for (let i = 0; i < l.length && i0 + i < N; i++) { L[i0 + i] += l[i] * gl; R[i0 + i] += r[i] * gr; }
}

// ---------- voices ----------
function kick(d = 0.45) {
  const s = mk(d); let ph = 0;
  for (let i = 0; i < s.length; i++) { const t = i / SR; ph += TAU * (46 + 120 * Math.exp(-t * 34)) / SR; s[i] = Math.sin(ph) * Math.exp(-t * 7.5); }
  return ramp(s, 0.002, 0.03);
}
function hat(d, decay, hp) { // short filtered-noise hat
  const s = svf(noise(d), hp, 0.7, 'high');
  for (let i = 0; i < s.length; i++) s[i] *= Math.exp(-i / SR * decay);
  return ramp(s, 0.0005, 0.01);
}
function sub(freqFn, d, decay = 0, harm = 0.2) { // round sine bass; freqFn(t) in Hz
  const s = mk(d); let ph = 0;
  for (let i = 0; i < s.length; i++) { const t = i / SR; ph += TAU * freqFn(t) / SR; s[i] = (Math.sin(ph) + harm * Math.sin(2 * ph)) * Math.exp(-t * decay); }
  return s;
}
function pad(freqs, d, fc, att, rel) { // detuned saws -> 2x low-pass, stereo from opposite detunes
  const n = Math.round(d * SR), out = [new Float64Array(n), new Float64Array(n)];
  out.forEach((o, c) => {
    for (const f of freqs) for (const cents of (c ? [0, 11] : [-11, 0])) {
      const inc = f * 2 ** (cents / 1200) / SR; let ph = rnd();
      for (let i = 0; i < n; i++) { o[i] += (2 * ph - 1) / (freqs.length * 2); ph += inc; if (ph >= 1) ph -= 1; }
    }
  });
  return out.map((o) => ramp(svf(svf(o, fc, 0.7, 'low'), fc, 0.7, 'low'), att, rel));
}
function chime(f, d = 3.2) { // inharmonic bell partials, each with its own decay
  const s = mk(d);
  for (const [ratio, amp, tau] of [[1, 1, 1.6], [2, 0.35, 1.0], [2.76, 0.3, 0.7], [5.4, 0.12, 0.35]])
    for (let i = 0; i < s.length; i++) s[i] += amp * Math.sin(TAU * f * ratio * i / SR) * Math.exp(-i / SR / tau);
  return ramp(s.map((v) => v * 0.6), 0.002, 0.08);
}
function pluck(f, d = 0.9) {
  const n = Math.round(d * SR), x = new Float64Array(n);
  let p1 = 0, p2 = 0;
  for (let i = 0; i < n; i++) { x[i] = (2 * p1 - 1 + 2 * p2 - 1) * 0.5; p1 = (p1 + f / SR) % 1; p2 = (p2 + f * 1.004 / SR) % 1; }
  const y = svf(x, (i) => 500 + 3500 * Math.exp(-i / SR * 9), 0.8, 'low');
  for (let i = 0; i < n; i++) y[i] *= Math.exp(-i / SR * 4.5);
  return ramp(y, 0.002, 0.05);
}
function click(f, dec, d = 0.04) { // dry key / UI click: tone burst + band noise
  const nz = svf(noise(d), f * 1.8, 1.5, 'band'), s = mk(d);
  for (let i = 0; i < s.length; i++) { const t = i / SR; s[i] = (Math.sin(TAU * f * t) * 0.6 + nz[i]) * Math.exp(-t * dec); }
  return ramp(s, 0.0003, 0.008);
}
function clap(d = 0.25) {
  const nz = svf(noise(d), 1500, 1.2, 'band'), s = mk(d);
  for (let i = 0; i < s.length; i++) {
    const t = i / SR; let e = Math.exp(-t * 26) * 0.7;
    for (const o of [0, 0.011, 0.022]) if (t >= o) e += Math.exp(-(t - o) * 300) * 0.5;
    s[i] = nz[i] * e;
  }
  return ramp(s, 0.0005, 0.02);
}
function snare(d = 0.22, vel = 1) {
  const nz = svf(noise(d), 2400, 0.8, 'band'), s = mk(d);
  for (let i = 0; i < s.length; i++) { const t = i / SR; s[i] = vel * (nz[i] * Math.exp(-t * 22) + 0.5 * Math.sin(TAU * 190 * t) * Math.exp(-t * 30)); }
  return ramp(s, 0.0005, 0.02);
}
function riser(d) { // filtered-noise sweep, stereo, with a faint rising tone; hard 2 ms stop at the end
  const n = Math.round(d * SR), amp = (i) => 0.3 + 0.7 * Math.min(1, (i / n) * 1.6);
  return [0, 1].map(() => {
    const y = svf(noise(d), (i) => 300 * Math.pow(30, i / n), 1.4, 'band'); let ph = 0;
    for (let i = 0; i < n; i++) { ph += TAU * 180 * Math.pow(10, i / n) / SR; y[i] = (y[i] * 1.6 + 0.12 * Math.sin(ph)) * amp(i); }
    return ramp(y, 0.01, 0.002);
  });
}
function roll(t0, hits, span, vel0, vel1) { // crescendo snare roll
  for (let k = 0; k < hits; k++) put(t0 + span * k / hits, snare(0.12, vel0 + (vel1 - vel0) * k / (hits - 1)), 0.5, (k % 2 ? 0.1 : -0.1));
}

// ---------- chords (Hz) ----------
const AM = [220, 261.63, 329.63], F = [174.61, 220, 261.63], C = [261.63, 329.63, 392], G = [196, 246.94, 293.66];
const FMAJ7 = [174.61, 220, 261.63, 329.63], AM9 = [110, 164.81, 220, 261.63, 329.63, 493.88];
const ROOT = { AM: 55, F: 43.65, C: 65.41, G: 49 };

// ---------- arrangement ----------
// Shot 1-2 intro: closed-hat ticks (quarters, eighths from 3.1), sub from 4.1, ticks stop at 6.3.
for (let t = at('ticks_quarters'); t < at('ticks_out') - 1e-9; t += BEAT / 2) {
  const onBeat = Math.abs(t / BEAT - Math.round(t / BEAT)) < 1e-9;
  if (!onBeat && t < at('ticks_eighths')) continue;
  if (Math.abs(t - at('punchline-hit')) < 1e-9 || Math.abs(t - (at('punchline-hit') - BEAT / 2)) < 1e-9) continue; // gap, then the hit
  put(t, hat(0.05, 90, 9000), onBeat ? 0.5 : 0.3, onBeat ? 0.15 : -0.15);
}
{ // sub holds from 4.1, then tape-stop fall from 6.4 to the cut at 7.1
  const t0 = at('sub_enter'), hold = at('tape_stop') - t0, d = at('shot3_start') - t0;
  const f = (t) => (t < hold ? 55 : 55 * (1 - (t - hold) / (d - hold)) ** 2 + 14);
  const s = sub(f, d, 0, 0.15);
  put(t0, ramp(s.map((v, i) => v * (i / SR > d - 0.06 ? (d - i / SR) / 0.06 : 1)), 0.05, 0.002), 0.8);
  // falling tone riding the tape-stop (phase-integrated)
  const tone = mk(d - hold); let ph = 0;
  for (let i = 0; i < tone.length; i++) { const x = i / tone.length; ph += TAU * (330 * (1 - x) ** 2 + 40) / SR; tone[i] = Math.sin(ph) * (1 - x) * 0.18; }
  put(t0 + hold, ramp(tone, 0.01, 0.01));
}
{ // punchline: sine-sweep kick + short filtered-noise burst at 3.3
  const t0 = at('punchline-hit'), nz = svf(noise(0.08), 3000, 0.9, 'band');
  for (let i = 0; i < nz.length; i++) nz[i] *= Math.exp(-i / SR * 50);
  put(t0, kick(0.35), 0.9);
  put(t0, ramp(nz, 0.0005, 0.02), 0.6);
}
// Shot 3-4 build: one kick, then riser to the hard cut, plan clicks.
put(at('kick_single'), kick(), 1.0);
put(at('riser_start'), riser(at('riser_cut') - at('riser_start')), 0.55);
for (const c of ['plan_click_row1', 'plan_click_row2', 'plan_click_row3', 'plan_click_last_line']) put(at(c), click(2600, 700), 0.45, 0.2);
// Bar 11: nothing is scheduled. Bar 12: two key clicks, then the drop.
put(at('key_click_O'), click(1300, 450), 0.8, -0.1);
put(at('key_click_K'), click(1150, 450), 0.8, 0.1);
put(at('drop'), kick(0.6), 1.2);
put(at('drop'), sub(() => 55, 1.2, 3.0), 1.1);
// Shot 6-7 drop: four-on-the-floor kick, off-beat hats, pad on Am-F-C-G-Am, chimes, bass from 19.1.
const kickOut = at('clap_3_kick_out'), kickBack = at('kick_back');
for (let t = at('kick_four_on_floor'); t < at('drums_out') - 1e-9; t += BEAT) {
  if (Math.abs(t - at('snare_roll')) < 1e-9 || Math.abs(t - at('snare_fill')) < 1e-9) continue; // fills take the beat
  if (t >= kickOut - 1e-9 && t < kickBack - 1e-9) continue;
  put(t, kick(), 1.0);
  put(t + BEAT / 2, hat(0.09, 45, 7500), 0.35, 0.2);
}
[[AM, 13], [F, 15], [C, 17], [G, 19], [AM, 21]].forEach(([ch, bar]) => put(T(bar), pad(ch, 2 * BAR, 1100, 0.2, 0.3), 0.3));
put(at('chime_haiku'), chime(523.25), 0.35, -0.3);
put(at('chime_sonnet'), chime(659.25), 0.35, 0);
put(at('chime_opus'), chime(880), 0.35, 0.3);
roll(at('snare_roll'), 8, BEAT, 0.3, 1.0);
[['clap_1', 'G'], ['clap_2', 'G'], ['clap_3_kick_out', 'AM'], ['clap_4', 'AM']].forEach(([c]) => put(at(c), clap(), 0.6, 0.1));
for (let bar = 19; bar <= 22; bar++) {
  const f = ROOT[bar <= 20 ? 'G' : 'AM'];
  for (let b = 1; b <= 4; b++) put(T(bar, b) + BEAT / 2, ramp(sub(() => f, 0.26, 7, 0.3), 0.005, 0.05), 0.9);
}
roll(at('snare_fill'), 6, BEAT, 0.4, 1.0);
// Shot 8: drums out, sub only, four rising plucks, soft chord at 24.1.
put(at('drums_out'), ramp(sub(() => 55, at('click_cmd1') + 2 - at('drums_out'), 0, 0.15), 0.03, 0.05), 0.7);
['pluck_1_bar', 'pluck_2_dot1', 'pluck_3_dot2', 'pluck_4_dot3'].forEach((c, k) => put(at(c), pluck([440, 523.25, 659.25, 880][k]), 0.55, -0.3 + 0.2 * k));
put(at('chord_soft'), pad(FMAJ7, at('logo_hit') - at('chord_soft') + 0.1, 1300, 0.35, 0.3), 0.3);
// Shot 9: install clicks, logo hit (kick + sub + chord + bells) that decays to silence at 52.0.
put(at('click_cmd1'), click(2200, 800), 0.4, -0.15);
put(at('click_cmd2'), click(2200, 800), 0.4, 0.15);
put(at('url-click'), click(2200, 800), 0.4, 0);
{
  const t0 = at('logo_hit'), d = at('end') - t0;
  put(t0, kick(), 1.0);
  put(t0, fadeOut(sub(() => 55, d, 1.6, 0.2), 0.8), 1.0);
  put(t0, pad(AM9, d, 1500, 0.06, 0.01).map((s) => fadeOut(s.map((v, i) => v * Math.exp(-i / SR * 0.9)), d)), 0.4);
  put(t0, fadeOut(chime(880, d), 1.2), 0.3, -0.2);
  put(t0, fadeOut(chime(440, d), 1.2), 0.25, 0.2);
}

// ---------- verify bar 11 is untouched, then master ----------
const sil0 = Math.round(at('silence_start') * SR), sil1 = Math.round(at('silence_end') * SR);
for (let i = sil0; i < sil1; i++) if (L[i] !== 0 || R[i] !== 0) throw new Error(`sound leaked into bar 11 at sample ${i}`);

// look-ahead peak limiter: hold the needed gain for W samples, then average over the next W so it ramps in before the peak
function limit(ceil, W = 240) {
  const g = new Float64Array(N).fill(1);
  for (let i = 0; i < N; i++) {
    const p = Math.max(Math.abs(L[i]), Math.abs(R[i]));
    if (p > ceil) { const need = ceil / p; for (let j = i; j < Math.min(N, i + W); j++) if (need < g[j]) g[j] = need; }
  }
  const pre = new Float64Array(N + 1); for (let i = 0; i < N; i++) pre[i + 1] = pre[i] + g[i];
  for (let i = 0; i < N; i++) { 
    const a = Math.min(N, i + W), m = (pre[a] - pre[i] + (i + W - a)) / W;
    L[i] *= m; R[i] *= m;
  }
}
for (let i = 0; i < N; i++) { L[i] *= GAIN; R[i] *= GAIN; }
limit(CEIL);
for (let i = sil0; i < sil1; i++) { L[i] = 0; R[i] = 0; }
L[N - 1] = 0; R[N - 1] = 0;

// ---------- write files ----------
const buf = Buffer.alloc(44 + N * 4);
buf.write('RIFF', 0); buf.writeUInt32LE(36 + N * 4, 4); buf.write('WAVEfmt ', 8); buf.writeUInt32LE(16, 16);
buf.writeUInt16LE(1, 20); buf.writeUInt16LE(2, 22); buf.writeUInt32LE(SR, 24); buf.writeUInt32LE(SR * 4, 28);
buf.writeUInt16LE(4, 32); buf.writeUInt16LE(16, 34); buf.write('data', 36); buf.writeUInt32LE(N * 4, 40);
const q = (v) => Math.max(-32768, Math.min(32767, Math.round(v * 32767)));
for (let i = 0; i < N; i++) { buf.writeInt16LE(q(L[i]), 44 + i * 4); buf.writeInt16LE(q(R[i]), 46 + i * 4); }
mkdirSync(join(VIDEO, 'out'), { recursive: true });
writeFileSync(join(VIDEO, 'out', 'score.wav'), buf);

const beats = Array.from({ length: BARS * 4 }, (_, i) => i * BEAT);
const cues = CUES.map(([name, bar, beat]) => ({ t: T(bar, beat), name })).sort((a, b) => a.t - b.t);
writeFileSync(join(VIDEO, 'beats.json'), JSON.stringify({ bpm: BPM, duration: DUR, beats, cues }, null, 2) + '\n');
console.log(`wrote score.wav (${N} frames, ${DUR}s) and beats.json (${beats.length} beats, ${cues.length} cues)`);
