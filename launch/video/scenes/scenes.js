/* Crew Chief launch film. window.seek(frame) draws the exact state of that frame.
   Pure function of the frame number: no CSS transitions, no timers, no Date.
   Grid (authoritative): 120 BPM, 1 beat = 30 frames, 1 bar = 120 frames, 26 bars = 3120 frames at 60 fps.
   launch/video/beats.json is loaded and cross-checked against the grid; the constants below always win. */
(() => {
  'use strict';
  const BEAT = 30, BAR = 120, TOTAL = 3120;
  /** frame of bar.beat (1-based), e.g. F(12,3) = 1380 */
  const F = (bar, beat = 1) => ((bar - 1) * 4 + (beat - 1)) * BEAT;

  const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
  const prog = (f, start, dur) => clamp((f - start) / dur);
  const lerp = (a, b, t) => a + (b - a) * t;
  const mix = (a, b, t) => a.map((v, i) => lerp(v, b[i], t));
  const eOutExpo = (t) => (t >= 1 ? 1 : 1 - Math.pow(2, -10 * t));
  const eOutQuart = (t) => 1 - Math.pow(1 - t, 4);
  const eInOut = (t) => (t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2);
  const fade2 = (f, t) => clamp((f - t + 1) / 2); // two-frame fade, first frame half-way
  const blink = (f) => Math.floor(f / BEAT) % 2 === 0; // on one beat, off one beat: on at beats 1 and 3
  const $ = (id) => document.getElementById(id);
  const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

  const sz = new Map();
  const dim = (el) => {
    if (!sz.has(el)) sz.set(el, [el.offsetWidth, el.offsetHeight]);
    return sz.get(el);
  };
  /** Centre el at (cx,cy), scale s (sy extra vertical squash), optionally drifted about the stage centre by d. */
  function atC(el, cx, cy, s = 1, o = 1, d = 1, sy = 1) {
    const [w, h] = dim(el);
    const X = 960 + (cx - 960) * d, Y = 540 + (cy - 540) * d, S = s * d, SY = S * sy;
    el.style.transform = `translate(${X - (w * S) / 2}px,${Y - (h * SY) / 2}px) scale(${S},${SY})`;
    el.style.opacity = o;
  }
  const typed = (el, str, n, cursor, ghost) => {
    const a = esc(str.slice(0, n)).replace(/^&gt;/, '<span class="gt">&gt;</span>');
    el.innerHTML = a + (cursor ? '<span class="cur"></span>' : '') + (ghost ? `<span style="visibility:hidden">${esc(str.slice(n))}</span>` : '');
  };

  /* ---------- shot 1: bars 1-3 ---------- */
  const PROMPT = '> fix the login bug';
  // Enter on f60; lines: one per beat in bar 1, per half beat in bar 2, per quarter beat in bar 3
  const LINE_T = [60, 90, ...Array.from({ length: 8 }, (_, i) => F(2, 1) + 15 * i), 240, 248, 255, 263, 270, 278, 285, 293];
  const PROMPT_TOP = 488, PITCH = 104, VIEW_BOTTOM = 900;
  const topOf = (k) => (k === 0 ? PROMPT_TOP : PROMPT_TOP + 36 + PITCH * k); // k = 1.. lines
  const logEl = $('log'), promptEl = $('prompt');
  const lines = LINE_T.map(() => {
    const d = document.createElement('div');
    d.textContent = 'editing...';
    logEl.appendChild(d);
    return d;
  });
  // camera: after each new line the column scrolls so the newest line sits at VIEW_BOTTOM
  const SCROLL = [0];
  LINE_T.forEach((_, i) => SCROLL.push(Math.max(0, topOf(i + 1) - VIEW_BOTTOM)));
  function r1(f) {
    const cut = f >= F(3, 3);
    logEl.style.visibility = cut ? 'hidden' : 'inherit';
    $('ae').style.visibility = cut ? 'inherit' : 'hidden';
    if (cut) {
      atC($('ae'), 960, 540, 1, 1, 1 + 0.012 * prog(f, F(3, 3), BEAT * 2));
      return;
    }
    // prompt types one char per 2 frames from frame 0 (cursor visible on frame 0), Enter on f60
    typed(promptEl, PROMPT, Math.min(PROMPT.length, Math.floor(f / 2)), f < 60, false);
    let scroll = 0;
    LINE_T.forEach((t, i) => (scroll += (SCROLL[i + 1] - SCROLL[i]) * eOutQuart(prog(f, t, 10))));
    promptEl.style.transform = `translateY(${PROMPT_TOP - scroll}px)`;
    lines.forEach((el, i) => {
      const e = eOutQuart(prog(f, LINE_T[i], 10));
      el.style.opacity = e;
      el.style.transform = `translateY(${topOf(i + 1) - scroll + 16 * (1 - e)}px)`;
    });
  }

  /* ---------- shot 2: bars 4-6 ---------- */
  function r2(f) {
    // exit starts f660 with the tape-stop: ease-in drop of 40px with a slight vertical squash, gone on f719
    const p = prog(f, 660, 59), q = p * p;
    const d = 1 + 0.02 * prog(f, F(4, 1), 660 - F(4, 1));
    atC($('ynsg'), 960, 540 + 40 * q, 1, 1 - q, d, 1 - 0.12 * q);
  }

  /* ---------- shots 3-5: bars 7-12 ---------- */
  const pf = $('pf'), card = $('card'), plan = $('plan'), push = $('push'), stops = $('stops');
  const wait = $('wait'), gate = $('gate'), flash = $('flash'), cardrect = $('cardrect');
  const ROW_T = [F(9, 1), F(9, 3), F(10, 1)];
  const FILES = [[560, 380], [480, 580], [420, 520]];
  const DONE = [260, 300, 230];
  const HDR = 92, ROWH = 140;
  const rows = [...card.querySelectorAll('.row')];
  const rowNames = rows.map((r) => r.querySelector('.name'));
  rows.forEach((row, i) => {
    const bars = row.querySelectorAll('i');
    bars[0].style.width = FILES[i][0] + 'px';
    bars[1].style.width = FILES[i][1] + 'px';
    bars[2].style.width = DONE[i] + 'px';
    row.style.top = HDR + ROWH * i + 'px';
  });
  const STOP_TXT = 'Then it stops.';
  const TIER_COL = ['var(--haiku)', 'var(--sonnet)', 'var(--opus)'];
  const OK_X = { v: 0 }; // width of "> OK" + cursor, so the gate line is anchored and does not shift while typing
  const ENTER = F(12, 3); // frame 1380
  const PUSH = F(12, 4); // push-in on the card runs 1410 to 1440
  const geo = { ty: 540, c0x: 0, c0y: 0 };
  push.style.transformOrigin = '0 0';
  plan.style.transformOrigin = '960px 540px';
  gate.style.left = '0px';
  gate.style.top = '0px';
  const words = [...pf.querySelectorAll('.mk > span')];

  function planScale(f) {
    // group drift 1.00 to 1.02 over the plan hold, frozen through the silent bar, resumes after the drop
    const drift = 1 + 0.02 * prog(Math.min(f, F(11, 1)), F(9, 1), F(11, 1) - F(9, 1)) + 0.012 * prog(f, ENTER, 60);
    const gateOn = f >= F(11, 1) && f < ENTER + 2;
    return drift * (gateOn ? 1 - 0.06 * eOutQuart(prog(f, F(11, 1), 12)) : 1);
  }

  function r345(f) {
    const dd = planScale(f);
    plan.style.transform = `scale(${dd})`;

    // approval gate: card goes to 6 percent, 8px blur, scale 0.94 over 12 frames; snaps back 2 frames after Enter
    const g = f >= F(11, 1) && f < ENTER + 2 ? eOutQuart(prog(f, F(11, 1), 12)) : 0;
    plan.style.opacity = 1 - 0.94 * g;
    plan.style.filter = g > 0 ? `blur(${8 * g}px)` : 'none';
    flash.style.visibility = f >= ENTER && f < ENTER + 2 ? 'inherit' : 'hidden';

    // shot 3: "Plan first." one word per beat; slide to the corner at 40 percent from 8.1 (f840)
    words.forEach((w, i) => {
      const e = eOutExpo(prog(f, F(7, 1) + i * BEAT, 14));
      w.style.transform = `translateY(${(1 - e) * 110}%)`;
    });
    const [pw, ph] = dim(pf);
    const hold = 1 + 0.02 * prog(f, F(7, 1), F(8, 1) - F(7, 1));
    const m = eInOut(prog(f, F(8, 1), BEAT));
    const cx1 = 120 + (pw * 0.4) / 2, cy1 = 88 + (ph * 0.4) / 2;
    atC(pf, lerp(960, cx1, m), lerp(540, cy1, m), lerp(hold, 0.4, m), 1);

    // card border draws around its perimeter f870 to f960 (linear), then the header and rows land on 9.1, 9.3, 10.1
    const shown = f >= F(8, 2);
    card.style.visibility = shown ? 'inherit' : 'hidden';
    if (shown) {
      cardrect.setAttribute('stroke-dashoffset', 1 - prog(f, F(8, 2), F(9, 1) - F(8, 2)));
      card.querySelector('.hdr').style.opacity = eOutExpo(prog(f, F(9, 1), 12));
      rows.forEach((row, i) => {
        row.style.opacity = eOutExpo(prog(f, ROW_T[i], 12));
        const en = eOutExpo(prog(f, ROW_T[i] + 4, 14));
        rowNames[i].style.opacity = en;
        rowNames[i].style.transform = `translateY(${14 * (1 - en)}px)`;
        // after the drop the row names take their tier colours
        rowNames[i].style.color = f >= ENTER + 2 ? TIER_COL[i] : '';
        const bars = row.querySelectorAll('i');
        [0, 6, 12].forEach((delay, j) => {
          const w = eInOut(prog(f, ROW_T[i] + 8 + delay, 54));
          bars[j].style.clipPath = `inset(0 ${(1 - w) * 100}% 0 0)`;
        });
      });
    }
    // "Then it stops." writes in on 10.3, two frames per character
    const n = f < F(10, 3) ? 0 : Math.min(STOP_TXT.length, 1 + Math.floor((f - F(10, 3)) / 2));
    stops.style.visibility = n ? 'inherit' : 'hidden';
    typed(stops, STOP_TXT, n, false, true);

    // shot 5: bar 11 stillness (only the cursor moves), bar 12 types OK, Enter flashes ink
    const waiting = f >= F(11, 1) && f < ENTER;
    wait.style.visibility = gate.style.visibility = waiting ? 'inherit' : 'hidden';
    if (waiting) {
      const e = eOutQuart(prog(f, F(11, 1), 14));
      atC(wait, 960, 450 + 14 * (1 - e), 1, e);
      const typedN = f >= F(12, 2) ? 2 : f >= F(12, 1) ? 1 : 0;
      typed(gate, '> OK', 2 + typedN, f >= F(12, 1) || blink(f), false);
      gate.style.transform = `translate(${960 - OK_X.v / 2}px,${580 + 14 * (1 - e)}px)`;
      gate.style.opacity = e;
    }

    // the drop: push in on the card 1.0 to 1.6 (f1410-1440), centring the green "scout" where "Haiku" will be
    const pm = eInOut(prog(f, PUSH, 30));
    if (pm > 0) {
      const cx = 960 + (geo.c0x - 960) * dd, cy = 540 + (geo.c0y - 540) * dd;
      const X = lerp(cx, 960, pm), Y = lerp(cy, geo.ty, pm);
      push.style.transform = `translate(${X}px,${Y}px) scale(${1 + 0.6 * pm}) translate(${-cx}px,${-cy}px)`;
    } else push.style.transform = 'none';
  }

  /* ---------- shot 6: bars 13-18 ---------- */
  const BLK = [0, 1, 2].map((i) => $('t' + i));
  const TS = [F(13, 1), F(15, 1), F(17, 1)];
  const SETTLE = F(18, 1), CONV = F(18, 4);
  const NAMES = BLK.map((b) => [...b.querySelectorAll('.nm span')]);
  const G = { W: [], H: [], big: [], stack: [], fin: [] };
  function r6(f) {
    BLK.forEach((el, i) => {
      const t0 = TS[i];
      el.style.visibility = f >= t0 ? 'inherit' : 'hidden';
      if (f < t0) return;
      // poses are [left, top, scale]: big (current tier), stack (0.4, left column), fin (three columns)
      const dr = 1 + 0.015 * prog(f, t0, SETTLE - t0);
      let cur = [G.big[i][0], G.big[i][1], dr];
      if (i < 2) cur = mix(cur, G.stack[i], eInOut(prog(f, TS[i + 1], 18)));
      cur = mix(cur, G.fin[i], eInOut(prog(f, SETTLE, 18)));
      const c = Math.pow(prog(f, CONV, 30), 3); // names converge to the centre (ease-in), no white gap before "11"
      const sc = 0.45;
      cur = mix(cur, [960 - (G.W[i] * sc) / 2, 540 - (G.H[i] * sc) / 2, sc], c);
      // Sonnet and Opus travel 700px in from the right over 12 frames; Haiku arrives by match cut from "scout"
      const e = eOutExpo(prog(f, t0, 12));
      el.style.transform = `translate(${cur[0] + (i ? 700 * (1 - e) : 0)}px,${cur[1]}px) scale(${cur[2]})`;
      el.style.opacity = i ? clamp((f - t0) / 4) : 1;
      const tw = el.querySelector('.tw'), td = el.querySelector('.td');
      const wf = 1 - clamp((prog(f, CONV, 30) - 0.3) * 2); // titles clear out first; only the names converge
      tw.style.opacity = wf;
      td.style.opacity = (i ? 1 : clamp((f - t0) / 4)) * wf;
      td.style.transform = i ? 'none' : `translateX(${-700 * (1 - e)}px)`;
      // agent names: two per beat, from beat 2 of the tier
      NAMES[i].forEach((nm, k) => {
        const ne = eOutQuart(prog(f, t0 + BEAT * (1 + Math.floor(k / 2)), 10));
        nm.style.opacity = ne;
        nm.style.transform = `translateY(${8 * (1 - ne)}px)`;
      });
    });
  }

  /* ---------- shot 7: bars 19-22 ---------- */
  const cards7 = ['c7a', 'c7b', 'c7c', 'c7d'].map($);
  const cap7 = [1, 1, 1, 1];
  function r7(f) {
    cards7.forEach((el, k) => {
      const t0 = F(19 + k, 1);
      const on = f >= t0 && f < t0 + BAR;
      el.style.visibility = on ? 'inherit' : 'hidden';
      if (!on) return;
      const local = f - t0;
      const num = el.querySelector('.num');
      const ws = [...el.querySelectorAll('.wd > span')];
      if (num) {
        // numeral hard-cuts in on beat 1; the words rise out of a mask on beat 2
        const e = eOutExpo(prog(local, BEAT, 12));
        ws[0].style.transform = `translateY(${(1 - e) * 110}%)`;
      } else {
        ws[0].style.transform = 'translateY(0)';
        const e = eOutExpo(prog(local, BEAT, 12));
        ws[1].style.transform = `translateY(${(1 - e) * 110}%)`;
      }
      atC(el, 960, 540, cap7[k], 1, 1 + 0.02 * prog(local, 0, BAR));
    });
  }

  /* ---------- shots 8-9: bars 22.4-26 ---------- */
  const logo = $('logo'), wm = $('wm'), sub = $('sub'), panel = $('panel');
  const url = $('url'), free = $('free'), cmd1 = $('cmd1'), cmd2 = $('cmd2');
  const lbar = $('lbar'), dots = [$('ld1'), $('ld2'), $('ld3')];
  sz.set(logo, [716.8, 400]); // SVG elements have no offsetWidth
  const DOT_R = [52.8, 79.2, 105.6], DOT_T = [F(23, 2), F(23, 3), F(23, 4)];
  const BAR_T = F(22, 4); // the bar starts drawing as "Every report checked." cuts, so there is no white hold
  // pose = [cx, cy, scale]; A is the shot 8 lockup, B is the shot 9 header
  const A = { logo: [960, 400, 1], wm: [960, 702, 1], sub: [960, 818, 1] };
  const B = { logo: [960, 170, 0.55], wm: [960, 330, 0.7], sub: [960, 400, 0.8] };
  const MOVE = F(24, 4); // starts one beat early so the canvas is clear when 25.1 lands
  function r89(f) {
    const last = f >= TOTAL - 1;
    [logo, wm, sub, panel, url, free].forEach((el) => (el.style.visibility = last ? 'hidden' : 'inherit'));
    if (last) return;
    const d = f < MOVE ? 1 + 0.02 * prog(f, BAR_T, MOVE - BAR_T) : 1.02 + 0.012 * prog(f, MOVE, TOTAL - 1 - MOVE);
    const m = eInOut(prog(f, MOVE, BEAT));

    // logo builds: bar draws up from f2610, dots pop on 23.2, 23.3, 23.4 (4 frames each)
    const hb = 352 * eOutExpo(prog(f, BAR_T, 30));
    lbar.setAttribute('y', 352 - hb);
    lbar.setAttribute('height', Math.max(hb, 0.001));
    lbar.setAttribute('rx', Math.min(42.2, hb / 2));
    dots.forEach((c, i) => c.setAttribute('r', DOT_R[i] * eOutQuart(prog(f, DOT_T[i], 4))));
    const [lx, ly, ls] = mix(A.logo, B.logo, m);
    atC(logo, lx, ly, ls, 1, d);

    const ew = eOutQuart(prog(f, F(24, 1), BEAT));
    const [wx, wy, ws] = mix(A.wm, B.wm, m);
    atC(wm, wx, wy + 16 * (1 - ew) * (1 - m), ws, ew, d);
    const es = eOutQuart(prog(f, F(24, 3), BEAT));
    const [sx, sy, ss] = mix(A.sub, B.sub, m);
    atC(sub, sx, sy + 12 * (1 - es) * (1 - m), ss, es, d);

    // shot 9: install lines fade over 2 frames on 25.1 and 25.3, URL on 25.4 (49.5 s), "Free. MIT licensed." on 26.1
    panel.style.visibility = f >= F(25, 1) ? 'inherit' : 'hidden';
    atC(panel, 960, 585, 1, fade2(f, F(25, 1)), d);
    cmd1.style.opacity = fade2(f, F(25, 1));
    cmd2.style.opacity = fade2(f, F(25, 3));
    const eu = eOutQuart(prog(f, F(25, 4), 14));
    url.style.visibility = f >= F(25, 4) ? 'inherit' : 'hidden';
    atC(url, 960, 795 + 12 * (1 - eu), 1, eu, d);
    const ef = eOutQuart(prog(f, F(26, 1), 14));
    free.style.visibility = f >= F(26, 1) ? 'inherit' : 'hidden';
    atC(free, 960, 925 + 12 * (1 - ef), 1, ef, d);
  }

  /* ---------- driver ---------- */
  const scenes = [
    [0, F(4), $('s1'), r1],
    [F(4), F(7), $('s2'), r2],
    [F(7), F(13), $('s3'), r345],
    [F(13), F(19), $('s6'), r6],
    [F(19), F(22, 4), $('s7'), r7],
    [F(22, 4), TOTAL, $('s8'), r89],
  ];
  function seek(frame) {
    const f = clamp(Math.round(frame), 0, TOTAL - 1);
    for (const [a, b, el, render] of scenes) {
      const on = f >= a && f < b;
      el.style.visibility = on ? 'inherit' : 'hidden';
      if (on) render(f);
    }
    return f;
  }
  window.seek = seek;
  window.TOTAL_FRAMES = TOTAL;

  function layout() {
    // anchor the "> OK" gate line, size the install panel, fit long stat cards
    typed(gate, '> OK', 4, true, false);
    OK_X.v = gate.offsetWidth;
    panel.style.width = cmd1.offsetWidth + 128 + 'px';
    cards7.forEach((el, k) => (cap7[k] = Math.min(1, 1680 / el.offsetWidth)));
    // shot 6 geometry: big (centre/right), stack (0.4, left column), fin (three columns across 1680px)
    BLK.forEach((b, i) => { G.W[i] = b.offsetWidth; G.H[i] = b.offsetHeight; });
    const gap = 120, s = (1680 - 2 * gap) / (G.W[0] + G.W[1] + G.W[2]);
    const cx = [960, 1200, 1200];
    G.big = BLK.map((_, i) => [cx[i] - G.W[i] / 2, (1080 - G.H[i]) / 2, 1]);
    G.stack = [[120, 110, 0.4], [120, 110 + G.H[0] * 0.4 + 48, 0.4]];
    let x = 120;
    G.fin = BLK.map((_, i) => { const p = [x, (1080 - Math.max(...G.H) * s) / 2, s]; x += G.W[i] * s + gap; return p; });
    // push-in anchor: the "scout" row name, and the centre of the "Haiku" word
    geo.c0x = 120 + 64 + dim(rowNames[0])[0] / 2;
    geo.c0y = 230 + HDR + ROWH / 2;
    geo.ty = G.big[0][1] + 172;
  }

  const q = new URLSearchParams(location.search);
  const renderMode = q.has('render');
  function fit() {
    if (renderMode) return;
    const k = Math.min(innerWidth / 1920, innerHeight / 1080);
    $('stage').style.transform = `scale(${k})`;
  }
  addEventListener('resize', fit);
  fit();

  const beats = fetch('../beats.json').then((r) => (r.ok ? r.json() : null)).catch(() => null);
  window.ready = Promise.all([document.fonts.ready, beats]).then(([, b]) => {
    window.BEATS = b;
    // grid check: beats.json must agree with the constants (they stay authoritative either way)
    window.BEATS_OK = !b || (b.bpm === 120 && Math.abs(b.duration - TOTAL / 60) < 1e-6 && b.beats.length === TOTAL / BEAT);
    layout();
    let cur = Math.max(0, parseInt(q.get('f') || '0', 10) || 0);
    seek(cur);
    addEventListener('keydown', (e) => {
      const step = e.key === 'ArrowRight' ? 1 : e.key === 'ArrowLeft' ? -1 : 0;
      if (step) seek((cur = clamp(cur + step * (e.shiftKey ? BEAT : 1), 0, TOTAL - 1)));
    });
    return true;
  });
})();
