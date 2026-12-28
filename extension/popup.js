const api = globalThis.wbApi;
const root = globalThis.wbRoot ?? document; // the userscript shows this in a panel on the page
const $ = id => root.getElementById(id);
const WHY = { name: 'whyName', green: 'whyGreen' };
const KIND = { screen: 'kindScreen', embed: 'kindEmbed' };
let texts = globalThis.wbTexts('auto');
let tabId;
let misses = 0; // unanswered requests in a row
let shown = '';

// Null when the tab has no room, or doesn't answer in time.
const ask = (id, msg) => Promise.race([
  api.tabs.sendMessage(id, msg).catch(() => null),
  new Promise(done => setTimeout(done, 1000, null)),
]);

// The room is normally the tab in front. On phones, or if it is another tab, look for it.
async function findRoom() {
  const [front] = await api.tabs.query({ active: true, currentWindow: true });
  if (front && await ask(front.id, { type: 'state' })) return front.id;
  const others = await api.tabs.query({});
  const answers = await Promise.all(others.map(tab => ask(tab.id, { type: 'state' })));
  return others.find((tab, i) => answers[i])?.id;
}

async function send(msg) {
  tabId ??= await findRoom();
  const state = tabId === undefined ? null : await ask(tabId, msg);
  misses = state ? 0 : misses + 1;
  if (!state && tabId !== undefined && misses < 4) return; // a busy page: keep the list and ask again
  if (!state) tabId = undefined;
  render(state ?? null);
}

function toggle(item, key) {
  const b = document.createElement('button');
  b.type = 'button';
  b.textContent = texts[key];
  b.setAttribute('aria-pressed', String(item[key]));
  b.setAttribute('aria-label', `${texts[key]}: ${item.name}`);
  b.dataset.focus = `${item.id} ${key}`;
  b.onclick = () => send({ type: 'set', id: item.id, key, value: !item[key] });
  return b;
}

function render(state) {
  const text = JSON.stringify(state);
  if (text === shown) return; // nothing changed, keep focus and scroll position
  shown = text;
  const focus = root.activeElement?.dataset.focus;
  const items = (state?.active ?? [])
    .map(item => ({ ...item, name: item.name || texts[KIND[item.kind]] || texts.noName }))
    .sort((a, b) => a.name.localeCompare(b.name) || a.id.localeCompare(b.id));

  $('count').textContent = items.length ? `(${items.length})` : '';
  $('reset').hidden = !state?.hasManual;
  $('status').textContent = !state
    ? texts.noRoom
    : items.length ? '' : texts.empty;

  $('list').replaceChildren(...items.map(item => {
    const li = document.createElement('li');
    const who = document.createElement('div');
    who.className = 'who';
    const name = document.createElement('div');
    name.className = 'name';
    name.textContent = item.name;
    name.title = item.name;
    const id = document.createElement('div');
    id.className = 'id';
    id.textContent = [item.realName !== item.name && item.realName, texts[KIND[item.kind]], (item.mute || item.hide) && texts[WHY[item.why]], item.kind !== 'embed' && `ID ${item.id}`]
      .filter((v, i, all) => v && all.findIndex(o => o && o.toLowerCase() === v.toLowerCase()) === i).join(' · ');
    id.title = item.id;
    who.append(name, id);
    li.append(who);
    // Embedded players can only be removed as a whole.
    if (item.kind !== 'embed') li.append(toggle(item, 'mute'));
    li.append(toggle(item, 'hide'));
    return li;
  }));
  if (focus) root.querySelector(`[data-focus="${CSS.escape(focus)}"]`)?.focus();
}

// Saves settings, and tells the room at once in case saving is slow.
function save(values) {
  api.storage.local.set(values);
  send({ type: 'settings', values });
}

async function start() {
  // Show the room right away. The settings follow when the browser has loaded them.
  const controls = root.querySelectorAll('[data-setting], #names, #language');
  for (const el of controls) el.disabled = true;
  globalThis.wbTranslate(root, texts);
  send({ type: 'state' });
  setInterval(() => { if (!globalThis.wbPaused) send({ type: 'state' }); }, 700);

  const settings = await api.storage.local.get(globalThis.WB_DEFAULTS);
  for (const el of controls) el.disabled = false;
  const setLanguage = value => {
    texts = globalThis.wbTexts(value);
    globalThis.wbTranslate(root, texts);
    shown = ''; // draw the list again in the new language
  };
  setLanguage(settings.language);
  $('language').value = settings.language;
  $('language').onchange = () => {
    setLanguage($('language').value);
    save({ language: $('language').value });
  };
  const showLevel = v => { $('level').textContent = `${v}%`; };
  for (const el of root.querySelectorAll('[data-setting]')) {
    const key = el.dataset.setting;
    if (el.type === 'checkbox') {
      el.checked = settings[key];
      el.onchange = () => save({ [key]: el.checked });
    } else {
      el.value = settings[key];
      showLevel(el.value);
      el.oninput = () => showLevel(el.value);
      el.onchange = () => save({ [key]: Number(el.value) });
    }
  }
  $('names').value = settings.names.join('\n');
  $('names').oninput = () => save({
    names: $('names').value.split('\n').map(n => n.trim()).filter(Boolean),
  });
  $('reset').onclick = () => send({ type: 'reset' });
}
start();
