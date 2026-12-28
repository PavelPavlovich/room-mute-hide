(() => {
  const api = globalThis.wbApi;
  const CHECK_MS = 200;
  const GREEN_CHECKS = 3; // green checks in a row before acting
  const TILE = '.jstest-client-video[data-clientid]:not(.jstest-local-client-video)';
  const STAGE = '[class*="_VideoStageLayout_"]';
  const CELL = '[class*="_gridVideoCell_"]';
  const EMBED = 'embed';
  const STORE = 'wb-mute-hide';

  let settings = { ...globalThis.WB_DEFAULTS };
  let manual = loadManual();     // id -> { mute?, hide? }, chosen in the popup
  let active = new Map();        // id -> what the popup shows
  const greens = new Set();      // ids recognised as green screens
  const hits = new Map();        // id -> green checks in a row
  const saved = new Map();       // element or track -> { id, undo }
  const frames = new Map();      // unloaded iframe -> original address
  const style = document.createElement('style');
  document.documentElement.append(style);

  const canvas = document.createElement('canvas');
  canvas.width = 32;
  canvas.height = 18;
  const ctx = canvas.getContext('2d', { willReadFrequently: true });

  // Choices for single ids last as long as the tab, because ids do not outlive the call.
  function loadManual() {
    try { return JSON.parse(sessionStorage.getItem(STORE)) ?? {}; } catch { return {}; }
  }
  function saveManual() {
    try { sessionStorage.setItem(STORE, JSON.stringify(manual)); } catch { /* storage blocked */ }
  }

  // --- Recognising windows ---

  const isScreen = id => id.startsWith('pres-');

  const nameOf = tile =>
    tile.querySelector('[class*="_nameBanner_"],[class*="_displayNameLabel_"]')?.textContent.trim()
    || tile.title || '';

  function greenShare(video) {
    if (video.readyState < 2 || !video.videoWidth) return null;
    ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
    const { data } = ctx.getImageData(0, 0, canvas.width, canvas.height);
    let green = 0;
    for (let i = 0; i < data.length; i += 4) {
      const r = data[i], g = data[i + 1], b = data[i + 2];
      if (g > 70 && g > r * 1.35 && g > b * 1.35) green++;
    }
    return green / (data.length / 4);
  }

  function checkGreen(tile, id) {
    if (greens.has(id) || !(settings.greenMute || settings.greenHide)) return;
    const shares = [...tile.querySelectorAll('video')].map(greenShare).filter(s => s !== null);
    if (!shares.length) return;
    const n = Math.max(...shares) >= settings.greenLevel / 100 ? (hits.get(id) ?? 0) + 1 : 0;
    hits.set(id, n);
    if (n >= GREEN_CHECKS) greens.add(id);
  }

  // Finds the line of the names list that fits: 'Name' or 'Name = nickname'.
  function listed(name) {
    for (const line of settings.names) {
      const [who, nick = ''] = line.split(/\s=\s/).map(part => part.trim());
      const at = who ? name.toLowerCase().indexOf(who.toLowerCase()) : -1;
      if (at >= 0) return { shown: nick ? name.slice(0, at) + nick + name.slice(at + who.length) : name };
    }
    return null;
  }

  // A choice made in the popup always wins over the automatic rules.
  function decide(id, onList) {
    const auto = { mute: false, hide: false, why: '' };
    if (onList) {
      Object.assign(auto, { mute: true, hide: true, why: 'name' });
    } else if (settings.screens && isScreen(id)) {
      Object.assign(auto, { mute: true, hide: true, why: 'screen' });
    } else if (greens.has(id) && (settings.greenMute || settings.greenHide)) {
      Object.assign(auto, { mute: settings.greenMute, hide: settings.greenHide, why: 'green' });
    }
    return { mute: manual[id]?.mute ?? auto.mute, hide: manual[id]?.hide ?? auto.hide, why: auto.why };
  }

  // --- Muting ---

  function silence(root, id) {
    for (const el of root.querySelectorAll('audio,video')) {
      if (!saved.has(el)) {
        const was = el.muted;
        saved.set(el, { id, undo: () => { el.muted = was; } });
      }
      if (!el.muted) el.muted = true;
      for (const t of el.srcObject?.getAudioTracks?.() ?? []) {
        if (!saved.has(t)) {
          const was = t.enabled;
          saved.set(t, { id, undo: () => { t.enabled = was; } });
        }
        if (t.enabled) t.enabled = false;
      }
    }
  }

  function unsilence(keepIds) {
    for (const [key, s] of saved) {
      if (keepIds.has(s.id)) continue;
      s.undo();
      saved.delete(key);
    }
  }

  // --- Embedded apps (YouTube etc.) ---

  const isEmbedCell = cell => !cell.querySelector('[data-clientid]') &&
    !!cell.querySelector('.jstest-integration-cell-more-button,iframe');

  // Another site's player can't be muted from here, so it is unloaded.
  function unloadFrames(cell) {
    for (const f of cell.querySelectorAll('iframe')) {
      if (!/^https?:/.test(f.src)) continue;
      frames.set(f, f.src);
      f.src = 'about:blank';
    }
  }
  function reloadFrames() {
    for (const [f, src] of frames) if (f.src === 'about:blank') f.src = src;
    frames.clear();
  }

  function embedName(cell) {
    const title = cell.querySelector('header')?.textContent.trim();
    if (title) return title;
    const f = cell.querySelector('iframe');
    try { return new URL(frames.get(f) ?? f.src).hostname; } catch { return ''; }
  }

  // --- Closing the gaps ---

  let cellCount = 0;

  // Whereby's own position for a cell. Ours goes in a stylesheet, so this stays intact.
  function frameOf(cell) {
    const m = /translate3d\((-?[\d.]+)px, (-?[\d.]+)px/.exec(cell.style.transform);
    const width = parseFloat(cell.style.width), height = parseFloat(cell.style.height);
    return m && width && height ? { left: +m[1], top: +m[2], width, height } : null;
  }

  function union(list) {
    const left = Math.min(...list.map(f => f.left)), top = Math.min(...list.map(f => f.top));
    return {
      left, top,
      width: Math.max(...list.map(f => f.left + f.width)) - left,
      height: Math.max(...list.map(f => f.top + f.height)) - top,
    };
  }

  // Areas published by page-layout.js, ignored when they don't match what is on screen.
  function readAreas(stage, main, big) {
    let all = [];
    try { all = JSON.parse(stage.dataset.wbAreas ?? '[]'); } catch { /* use the estimate */ }
    const near = (a, b) => Math.abs(a - b) < 2;
    const matches = (first, items) => !items.length || (first && near(first.left, items[0].frame.left) &&
      near(first.top, items[0].frame.top) && near(first.width, items[0].frame.width));
    const hit = all.find(a => matches(a.main.first, main) && matches(a.big.first, big));
    return hit && { main: hit.main.area, big: hit.big.area, gap: hit.gap };
  }

  // Largest equal cells that fit the area, rows centred.
  function arrange(items, area, gap) {
    const n = items.length;
    const ratio = items.reduce((sum, i) => sum + i.ratio, 0) / n;
    let best = { width: 0 };
    for (let cols = 1; cols <= n; cols++) {
      const rows = Math.ceil(n / cols);
      const w = (area.width - gap * (cols - 1)) / cols, h = (area.height - gap * (rows - 1)) / rows;
      const width = Math.min(w, h * ratio);
      if (width > best.width) best = { cols, rows, width, height: width / ratio };
    }
    if (!best.cols) return [];
    if (n === 1 && items[0].fill) return [{ ...items[0], to: area }];
    const { cols, rows, width, height } = best;
    const top = area.top + (area.height - rows * height - (rows - 1) * gap) / 2;
    return items.map((item, i) => {
      const row = Math.floor(i / cols), inRow = Math.min(cols, n - row * cols);
      const left = area.left + (area.width - inRow * width - (inRow - 1) * gap) / 2;
      return { ...item, to: { left: left + (i % cols) * (width + gap), top: top + row * (height + gap), width, height } };
    });
  }

  function placeRule({ cell, content, ratio, fill, to }) {
    const px = v => `${Math.round(v)}px`;
    const box = (l, t, w, h) =>
      `transform:translate3d(${px(l)},${px(t)},0)!important;width:${px(w)}!important;height:${px(h)}!important`;
    const w = fill ? to.width : Math.min(to.width, to.height * ratio);
    const h = fill ? to.height : w / ratio;
    const sel = `[data-wbcell="${cell.dataset.wbcell}"]`;
    return `${sel}{${box(to.left, to.top, to.width, to.height)}}` +
      (content ? `\n${sel}>[class*="_VideoCellContent_"]{${box((to.width - w) / 2, (to.height - h) / 2, w, h)}}` : '');
  }

  function layoutRules(hidden) {
    const css = [];
    for (const stage of document.querySelectorAll(STAGE)) {
      const groups = { main: [], big: [], small: [] };
      for (const cell of stage.querySelectorAll(CELL)) {
        const tile = cell.querySelector('[data-clientid]');
        const gone = tile ? hidden.has(tile.dataset.clientid) : hidden.has(EMBED) && isEmbedCell(cell);
        cell.dataset.wbcell ??= ++cellCount;
        // Hide the whole cell, so it can't catch clicks meant for the windows below.
        if (gone) css.push(`[data-wbcell="${cell.dataset.wbcell}"]{display:none!important}`);
        const frame = frameOf(cell);
        if (!frame) continue;
        const content = cell.querySelector('[class*="_VideoCellContent_"]');
        const ratio = parseFloat(content?.style.width) / parseFloat(content?.style.height) || frame.width / frame.height;
        const group = cell.classList.contains('jstest-supersized-content') ? 'big'
          : !tile || tile.matches('[data-testid^="WebRtcOverflowVideo-"]') ? 'small' : 'main';
        groups[group].push({ cell, content, frame, ratio, fill: !tile, gone });
      }
      const { main, big, small } = groups;
      const anyGone = [...main, ...big, ...small].some(i => i.gone);
      stage.toggleAttribute('data-wb-want', anyGone && settings.closeGaps);
      if (!anyGone || !settings.closeGaps) continue;

      const keep = items => items.filter(i => !i.gone);
      const placed = [];
      // Small tiles keep their size and move up into the first slots.
      if (small.some(i => i.gone)) keep(small).forEach((i, n) => placed.push({ ...i, to: small[n].frame }));
      if ([...main, ...big].some(i => i.gone)) {
        const areas = readAreas(stage, main, big);
        const gap = areas?.gap ?? 8;
        const mainArea = main.length && (areas?.main ?? union(main.map(i => i.frame)));
        const bigArea = big.length && (areas?.big ?? union(big.map(i => i.frame)));
        const all = mainArea && bigArea ? union([mainArea, bigArea]) : mainArea || bigArea;
        const m = keep(main), b = keep(big);
        if (m.length) placed.push(...arrange(m, b.length ? mainArea : all, gap));
        if (b.length) placed.push(...arrange(b, m.length ? bigArea : all, gap));
      }
      css.push(...placed.map(placeRule));
    }
    return css;
  }

  // --- Main loop ---

  function scan() {
    if (!api.runtime?.id) return shutDown(); // the extension was updated or removed
    const muted = new Set(), hidden = new Set(), seen = new Map();

    for (const tile of document.querySelectorAll(TILE)) {
      const id = tile.dataset.clientid;
      const name = nameOf(tile);
      if (settings.enabled) checkGreen(tile, id);
      const onList = listed(name);
      const want = settings.enabled ? decide(id, onList) : { mute: false, hide: false, why: '' };
      if (want.mute) { muted.add(id); silence(tile, id); }
      if (want.hide) hidden.add(id);
      seen.set(id, { id, name: onList?.shown ?? name, realName: name, kind: isScreen(id) ? 'screen' : 'person', ...want });
    }

    for (const cell of document.querySelectorAll(`${STAGE} ${CELL}`)) {
      if (!isEmbedCell(cell)) continue;
      const hide = settings.enabled && (manual[EMBED]?.hide ?? settings.embeds);
      seen.set(EMBED, { id: EMBED, name: embedName(cell), kind: 'embed', mute: hide, hide, why: settings.embeds ? 'embed' : '' });
      if (hide) {
        hidden.add(EMBED);
        muted.add(EMBED);
        silence(cell, EMBED);
        unloadFrames(cell);
      }
    }
    if (!hidden.has(EMBED) && frames.size) reloadFrames();

    unsilence(muted);
    active = seen;

    const css = [...hidden].filter(id => id !== EMBED)
      .map(id => `[data-clientid="${CSS.escape(id)}"]{display:none!important}`);
    if (settings.enabled && settings.captions) css.push('[class*="_captionOverlay_"]{display:none!important}');
    css.push(...layoutRules(hidden));
    const text = css.join('\n');
    if (style.textContent !== text) style.textContent = text;
  }

  function shutDown() {
    clearInterval(timer);
    unsilence(new Set());
    reloadFrames();
    style.remove();
  }

  // The popup sends changes here directly, because the browser's storage can be slow.
  const direct = {};

  function applySettings(values) {
    // A new level means checking everyone again.
    if ('greenLevel' in values && values.greenLevel !== settings.greenLevel) { greens.clear(); hits.clear(); }
    Object.assign(settings, values);
  }

  api.runtime.onMessage.addListener((msg, sender, reply) => {
    if (msg.type === 'set') {
      (manual[msg.id] ??= {})[msg.key] = msg.value;
      saveManual();
    } else if (msg.type === 'settings') {
      Object.assign(direct, msg.values);
      applySettings(msg.values);
    } else if (msg.type === 'reset') {
      manual = {};
      greens.clear();
      hits.clear();
      saveManual();
    }
    scan();
    reply({ active: [...active.values()], hasManual: Object.keys(manual).length > 0 });
  });

  api.storage.onChanged.addListener(changes => {
    applySettings(Object.fromEntries(Object.entries(changes)
      .map(([key, { newValue }]) => [key, newValue ?? globalThis.WB_DEFAULTS[key]])));
    scan();
  });

  const timer = setInterval(scan, CHECK_MS);
  api.storage.local.get(globalThis.WB_DEFAULTS).then(stored => {
    settings = { ...settings, ...stored, ...direct };
    scan();
  });
})();
