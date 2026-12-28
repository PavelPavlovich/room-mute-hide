const api = globalThis.wbApi;
const root = globalThis.wbRoot ?? document;
const $ = id => root.getElementById(id);
const WHY = { name: 'whyName', screen: 'whyScreen', profiles: 'whyProfiles' };
const KIND = { screen: 'kindScreen', embed: 'kindEmbed' };
let texts = globalThis.wbTexts('auto');
let tabId, misses = 0, shown = '', currentSettings = null;
const ask = (id, msg) => Promise.race([
  api.tabs.sendMessage(id, msg).catch(() => null),
  new Promise(done => setTimeout(done, 1000, null)),
]);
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
  if (!state && tabId !== undefined && misses < 4) return;
  if (!state) tabId = undefined;
  render(state ?? null);
}
function toggle(item, key) {
  const b = document.createElement('button');
  b.type = 'button'; b.textContent = texts[key];
  b.setAttribute('aria-pressed', String(item[key]));
  b.setAttribute('aria-label', `${texts[key]}: ${item.name}`);
  b.dataset.focus = `${item.id} ${key}`;
  b.onclick = () => send({ type: 'set', id: item.id, key, value: !item[key] });
  return b;
}
function render(state) {
  const text = JSON.stringify(state);
  if (text === shown) return;
  shown = text;
  const focus = root.activeElement?.dataset.focus;
  const items = (state?.active ?? []).map(item => ({ ...item, name: item.name || texts[KIND[item.kind]] || texts.noName }))
    .sort((a,b) => a.name.localeCompare(b.name) || a.id.localeCompare(b.id));
  $('count').textContent = items.length ? `(${items.length})` : '';
  $('reset').hidden = !state?.hasManual;
  $('status').textContent = !state ? texts.noRoom : items.length ? '' : texts.empty;
  $('list').replaceChildren(...items.map(item => {
    const li = document.createElement('li'), who = document.createElement('div');
    who.className = 'who';
    const name = document.createElement('div'); name.className = 'name'; name.textContent = item.name; name.title = item.name;
    const id = document.createElement('div'); id.className = 'id';
    id.textContent = [item.realName !== item.name && item.realName, texts[KIND[item.kind]],
      (item.mute || item.hide) && texts[WHY[item.why]], item.kind !== 'embed' && `ID ${item.id}`]
      .filter(Boolean).join(' · ');
    id.title = item.id; who.append(name,id); li.append(who);
    if (item.kind !== 'embed') li.append(toggle(item,'mute'));
    li.append(toggle(item,'hide')); return li;
  }));
  if (focus) root.querySelector(`[data-focus="${CSS.escape(focus)}"]`)?.focus();
}
function save(values) {
  api.storage.local.set(values);
  send({ type: 'settings', values });
  if ('profiles' in values) currentSettings.profiles = values.profiles;
}
function normalizeProfile(p) {
  return { id: p.id || `p-${Date.now()}-${Math.random().toString(16).slice(2,6)}`,
    name: p.name || texts.newProfile, color: /^#[0-9a-f]{6}$/i.test(p.color) ? p.color : '#22c55e',
    tolerance: Math.max(5,Math.min(60,Number(p.tolerance)||24)),
    saturation: Math.max(0,Math.min(100,Number.isFinite(Number(p.saturation)) ? Number(p.saturation) : 35)),
    brightness: Math.max(0,Math.min(100,Number.isFinite(Number(p.brightness)) ? Number(p.brightness) : 30)),
    level: Math.max(5,Math.min(100,Number(p.level)||60)),
    mute: p.mute !== false, hide: p.hide !== false, enabled: p.enabled !== false };
}
function renderProfiles() {
  const host = $('profiles');
  host.replaceChildren(...(currentSettings.profiles || []).map((raw,index) => {
    const p = normalizeProfile(raw), card = document.createElement('article'); card.className='profile';
    const top = document.createElement('div'); top.className='profile-top';
    const color = document.createElement('input'); color.type='color'; color.value=p.color; color.setAttribute('aria-label',texts.profileColor);
    const name = document.createElement('input'); name.type='text'; name.value=p.name; name.maxLength=32; name.placeholder=texts.profileName;
    const enabled = document.createElement('label'); enabled.className='inline';
    const check = document.createElement('input'); check.type='checkbox'; check.checked=p.enabled;
    enabled.append(check,document.createTextNode(texts.profileEnabled));
    const remove = document.createElement('button'); remove.type='button'; remove.className='link danger'; remove.textContent=texts.remove;
    top.append(color,name,enabled,remove);
    const controls = document.createElement('div'); controls.className='profile-controls';
    const makeRange=(key,label,min,max,step=1)=>{const wrap=document.createElement('label');wrap.className='profile-range';
      const title=document.createElement('span');title.textContent=`${label}: ${p[key]}${key==='tolerance'?'°':'%'}`;
      const input=document.createElement('input');input.type='range';input.min=min;input.max=max;input.step=step;input.value=p[key];
      input.oninput=()=>{title.textContent=`${label}: ${input.value}${key==='tolerance'?'°':'%'}`;};
      input.onchange=()=>update(key,Number(input.value));wrap.append(title,input);controls.append(wrap);};
    const update=(key,value)=>{const all=currentSettings.profiles.map(normalizeProfile);all[index]={...all[index],[key]:value};save({profiles:all});};
    color.onchange=()=>update('color',color.value); name.onchange=()=>update('name',name.value.trim()||texts.newProfile);
    check.onchange=()=>update('enabled',check.checked);
    makeRange('tolerance',texts.tolerance,5,60);makeRange('saturation',texts.minSaturation,0,100,5);
    makeRange('brightness',texts.minBrightness,0,100,5);makeRange('level',texts.colorShare,5,100,5);
    const actions=document.createElement('div');actions.className='actions';
    for(const key of ['mute','hide']){const label=document.createElement('label');label.className='inline';
      const input=document.createElement('input');input.type='checkbox';input.checked=p[key];input.onchange=()=>update(key,input.checked);
      label.append(input,document.createTextNode(texts[key]));actions.append(label);}
    remove.onclick=()=>{const all=currentSettings.profiles.filter((_,i)=>i!==index);save({profiles:all});renderProfiles();};
    card.append(top,controls,actions);return card;
  }));
}
async function start() {
  const controls=root.querySelectorAll('[data-setting], #names, #language, #addProfile');
  for(const el of controls)el.disabled=true;
  globalThis.wbTranslate(root,texts); send({type:'state'});
  setInterval(()=>{if(!globalThis.wbPaused)send({type:'state'});},700);
  currentSettings=await api.storage.local.get(globalThis.WB_DEFAULTS);
  currentSettings.profiles=(currentSettings.profiles||[]).map(normalizeProfile);
  for(const el of controls)el.disabled=false;
  const setLanguage=value=>{texts=globalThis.wbTexts(value);globalThis.wbTranslate(root,texts);shown='';};
  setLanguage(currentSettings.language);$('language').value=currentSettings.language;
  $('language').onchange=()=>{setLanguage($('language').value);save({language:$('language').value});};
  for(const el of root.querySelectorAll('[data-setting]')){
    const key=el.dataset.setting;
    if(el.type==='checkbox'){el.checked=currentSettings[key];el.onchange=()=>save({[key]:el.checked});}
  }
  $('names').value=currentSettings.names.join('\n');
  $('names').oninput=()=>save({names:$('names').value.split('\n').map(n=>n.trim()).filter(Boolean)});
  $('reset').onclick=()=>send({type:'reset'});
  $('addProfile').onclick=()=>{const all=[...currentSettings.profiles,normalizeProfile({name:texts.newProfile,color:'#ef4444'})];save({profiles:all});renderProfiles();};
  renderProfiles();
}
start();