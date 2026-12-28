const api = globalThis.wbApi;
const root = globalThis.wbRoot ?? document;
const $ = id => root.getElementById(id);
const WHY = { name: 'whyName', screen: 'whyScreen', profiles: 'whyProfiles', masks: 'whyMasks' };
const KIND = { screen: 'kindScreen', embed: 'kindEmbed' };
let texts = globalThis.wbTexts('auto');
let tabId, misses = 0, shown = '', currentSettings = null, roomItems = [], latestState = null, participantView = 'blocked', participantViewInitialized = false;
const THEME_ORDER = ['auto','light','dark'];
function applyTheme(theme) {
  const value = THEME_ORDER.includes(theme) ? theme : 'auto';
  document.documentElement.dataset.theme = value === 'auto' ? '' : value;
  const key = value === 'light' ? 'themeLight' : value === 'dark' ? 'themeDark' : 'themeAuto';
  const title = value === 'light' ? 'themeLightTitle' : value === 'dark' ? 'themeDarkTitle' : 'themeAutoTitle';
  const button = $('themeToggle');
  button.textContent = value === 'light' ? '☀' : value === 'dark' ? '☾' : '◐';
  button.title = texts[title]; button.setAttribute('aria-label', texts[title]);
}
function updateGingerToggle() {
  const enabled = currentSettings?.enabled !== false;
  const button = $('gingerToggle'), face = $('gingerFace');
  if (!button || !face) return;
  face.src = 'assets/ginger-on.webp';
  face.classList.toggle('is-disabled', !enabled);
  button.setAttribute('aria-pressed', String(enabled));
  button.setAttribute('aria-label', enabled ? texts.gingerEnabledLabel : texts.gingerDisabledLabel);
  $('gingerState').textContent = enabled ? texts.gingerEnabled : texts.gingerDisabled;
  $('gingerHint').textContent = enabled ? texts.gingerClickToDisable : texts.gingerClickToEnable;
  face.alt = enabled ? texts.gingerEnabledLabel : texts.gingerDisabledLabel;
}
function cycleTheme() {
  const current = currentSettings.theme || 'auto';
  const next = THEME_ORDER[(THEME_ORDER.indexOf(current) + 1) % THEME_ORDER.length];
  currentSettings.theme = next; applyTheme(next); api.storage.local.set({theme:next});
}
const ask = (id, msg) => Promise.race([
  api.tabs.sendMessage(id, msg).catch(() => null),
  new Promise(done => setTimeout(done, 3000, null)),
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
  const actionKey = key === 'mute' ? (item.mute ? 'unmuteAction' : 'muteAction') : (item.hide ? 'showAction' : 'hideAction');
  b.type = 'button';
  b.className = `participant-action participant-action-${key}`;
  b.textContent = texts[actionKey];
  b.title = `${texts[actionKey]} — ${item.name}`;
  b.setAttribute('aria-pressed', String(item[key]));
  b.setAttribute('aria-label', `${texts[actionKey]}: ${item.name}`);
  b.dataset.focus = `${item.id} ${key}`;
  b.onclick = () => send({ type: 'set', id: item.id, key, value: !item[key] });
  return b;
}
function render(state) {
  latestState = state;
  const text = JSON.stringify(state);
  if (text === shown) return;
  shown = text;
  const focus = root.activeElement?.dataset.focus;
  const items = (state?.active ?? []).map(item => ({ ...item, name: item.name || texts[KIND[item.kind]] || texts.noName }))
    .sort((a,b) => a.name.localeCompare(b.name) || a.id.localeCompare(b.id));
  roomItems = items;
  const blockedItems = items.filter(item => item.mute || item.hide);
  const clearItems = items.filter(item => !item.mute && !item.hide);
  if (!participantViewInitialized && state && items.length) { if (blockedItems.length === 0 && clearItems.length > 0) participantView = 'clear'; participantViewInitialized = true; }
  $('blockedCount').textContent = blockedItems.length;
  $('clearCount').textContent = clearItems.length;
  $('blockedTab').setAttribute('aria-selected', String(participantView === 'blocked'));
  $('clearTab').setAttribute('aria-selected', String(participantView === 'clear'));
  $('blockedTab').tabIndex = participantView === 'blocked' ? 0 : -1;
  $('clearTab').tabIndex = participantView === 'clear' ? 0 : -1;
  const visibleItems = participantView === 'blocked' ? blockedItems : clearItems;
  const target = $('maskTarget'), previousTarget = target.value;
  const maskable = items.filter(item => item.kind !== 'embed');
  target.replaceChildren(new Option(texts.maskChoose, ''), ...maskable.map(item => new Option(item.name, item.id)));
  target.value = maskable.some(item => item.id === previousTarget) ? previousTarget : '';
  $('createMask').disabled = !target.value;
  $('count').textContent = items.length ? `(${items.length})` : '';
  $('reset').hidden = !state?.hasManual;
  $('status').textContent = !state ? texts.noRoom : !items.length ? texts.empty : visibleItems.length ? '' : participantView === 'blocked' ? texts.noBlocked : texts.noClear;
  $('list').replaceChildren(...visibleItems.map(item => {
    const li = document.createElement('li'), who = document.createElement('div');
    li.className = (item.mute || item.hide ? 'participant-blocked' : 'participant-clear') + (item.kind === 'embed' ? ' participant-embed' : '');
    who.className = 'who';
    const name = document.createElement('div'); name.className = 'name'; name.textContent = item.name; name.title = item.name;
    const id = document.createElement('div'); id.className = 'id';
    id.textContent = [item.realName !== item.name && item.realName, texts[KIND[item.kind]],
      item.why && texts[WHY[item.why]], item.kind !== 'embed' && `ID ${item.id}`]
      .filter(Boolean).join(' · ');
    id.title = item.id; who.append(name,id); li.append(who);
    if (item.kind !== 'embed') li.append(toggle(item,'mute'));
    li.append(toggle(item,'hide'));
    return li;
  }));
  if (focus) root.querySelector(`[data-focus="${CSS.escape(focus)}"]`)?.focus();
}
async function makeMask(item,button) {
  button.disabled=true;const old=button.textContent;button.textContent='…';
  tabId ??= await findRoom();
  const result=tabId===undefined?null:await ask(tabId,{type:'createMask',id:item.id,name:item.realName||item.name});
  if(result?.ok){currentSettings.masks=(await api.storage.local.get(globalThis.WB_DEFAULTS)).masks||[];renderMasks();$('maskStatus').textContent=texts.maskCreated;}
  else $('maskStatus').textContent=result?.error==='no-frame'?texts.maskNoFrame:texts.maskSaveError;
  button.disabled=false;button.textContent=old;
}
function renderMasks(){
  const host=$('masks');
  host.replaceChildren(...(currentSettings.masks||[]).map((mask,index)=>{
    const card=document.createElement('article');card.className='mask-card';
    const top=document.createElement('div');top.className='profile-top';
    const name=document.createElement('input');name.type='text';name.maxLength=40;name.value=mask.name||texts.masks;
    const enabled=document.createElement('label');enabled.className='inline';const active=document.createElement('input');active.type='checkbox';active.checked=mask.enabled!==false;
    enabled.append(active,document.createTextNode(texts.profileEnabled));
    const remove=document.createElement('button');remove.type='button';remove.className='link danger';remove.textContent=texts.remove;
    const state=document.createElement('span');state.className='hint';state.textContent=(!mask.mute&&!mask.hide)?texts.maskObserve:'';
    top.append(name,enabled,state,remove);
    const actions=document.createElement('div');actions.className='mask-actions';
    for(const key of ['mute','hide']){const label=document.createElement('label');label.className='inline';const input=document.createElement('input');input.type='checkbox';input.checked=!!mask[key];input.onchange=()=>update(key,input.checked);label.append(input,document.createTextNode(texts[key==='mute'?'maskMute':'maskHide']));actions.append(label);}
    const range=document.createElement('label');range.className='profile-range';const caption=document.createElement('span');caption.textContent=texts.maskThreshold+': '+Math.round((mask.threshold||.84)*100)+'%';const slider=document.createElement('input');slider.type='range';slider.min=65;slider.max=98;slider.value=Math.round((mask.threshold||.84)*100);slider.oninput=()=>caption.textContent=texts.maskThreshold+': '+slider.value+'%';slider.onchange=()=>update('threshold',Number(slider.value)/100);range.append(caption,slider);
    const update=(key,value)=>{const all=[...(currentSettings.masks||[])];all[index]={...all[index],[key]:value};currentSettings.masks=all;save({masks:all});state.textContent=(!all[index].mute&&!all[index].hide)?texts.maskObserve:'';};
    name.onchange=()=>update('name',name.value.trim()||texts.masks);active.onchange=()=>update('enabled',active.checked);
    remove.onclick=()=>{const all=currentSettings.masks.filter((_,i)=>i!==index);currentSettings.masks=all;save({masks:all});renderMasks();};
    card.append(top,actions,range);return card;
  }));
}
function save(values) {
  api.storage.local.set(values);
  send({ type: 'settings', values });
  if ('profiles' in values) currentSettings.profiles = values.profiles;
  if ('masks' in values) currentSettings.masks = values.masks;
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
    const colorWrap=document.createElement('label');colorWrap.className='profile-color-control';
    const color = document.createElement('input'); color.type='color'; color.value=p.color; color.setAttribute('aria-label',texts.profileColor);color.title=texts.profileColor;
    const colorHex=document.createElement('span');colorHex.textContent=p.color.toUpperCase();colorWrap.append(color,colorHex);
    const name = document.createElement('input'); name.type='text'; name.value=p.name; name.maxLength=32; name.placeholder=texts.profileName;
    const enabled = document.createElement('label'); enabled.className='inline';
    const check = document.createElement('input'); check.type='checkbox'; check.checked=p.enabled;
    enabled.append(check,document.createTextNode(texts.profileEnabled));
    const remove = document.createElement('button'); remove.type='button'; remove.className='link danger'; remove.textContent=texts.remove;
    top.append(colorWrap,name,enabled,remove);
    const controls = document.createElement('div'); controls.className='profile-controls';
    const makeRange=(key,label,min,max,step=1)=>{const wrap=document.createElement('label');wrap.className='profile-range';
      const title=document.createElement('span');title.textContent=`${label}: ${p[key]}${key==='tolerance'?'°':'%'}`;
      const input=document.createElement('input');input.type='range';input.min=min;input.max=max;input.step=step;input.value=p[key];
      input.oninput=()=>{title.textContent=`${label}: ${input.value}${key==='tolerance'?'°':'%'}`;};
      input.onchange=()=>update(key,Number(input.value));wrap.append(title,input);controls.append(wrap);};
    const update=(key,value)=>{const all=currentSettings.profiles.map(normalizeProfile);all[index]={...all[index],[key]:value};save({profiles:all});};
    color.oninput=()=>{colorHex.textContent=color.value.toUpperCase();};color.onchange=()=>update('color',color.value); name.onchange=()=>update('name',name.value.trim()||texts.newProfile);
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

function showHelp(topic) {
  const key=topic==='names'?'helpNames':'helpMasks';
  const dialog=$('helpDialog'),title=$('helpTitle'),content=$('helpContent');
  title.textContent=texts[key+'Title'];
  content.replaceChildren(...texts[key+'Body'].split('\n\n').map(line=>{const p=document.createElement('p');p.textContent=line;return p;}));
  if(!dialog.open)dialog.showModal();
}

async function start() {
  const controls=root.querySelectorAll('[data-setting], #names, #language, #addProfile');
  for(const el of controls)el.disabled=true;
  globalThis.wbTranslate(root,texts); send({type:'state'});
  setInterval(()=>{if(!globalThis.wbPaused)send({type:'state'});},700);
  currentSettings=await api.storage.local.get(globalThis.WB_DEFAULTS);
  currentSettings.profiles=(currentSettings.profiles||[]).map(normalizeProfile);
  currentSettings.masks=currentSettings.masks||[];
  for(const el of controls)el.disabled=false;
  const setParticipantView = view => { participantView = view; shown = ''; render(latestState); };
  $('blockedTab').onclick = () => setParticipantView('blocked');
  $('clearTab').onclick = () => setParticipantView('clear');
  $('blockedTab').onkeydown = event => { if (event.key === 'ArrowRight') { setParticipantView('clear'); $('clearTab').focus(); } };
  $('clearTab').onkeydown = event => { if (event.key === 'ArrowLeft') { setParticipantView('blocked'); $('blockedTab').focus(); } };
  const setLanguage=value=>{texts=globalThis.wbTexts(value);globalThis.wbTranslate(root,texts);shown='';if(currentSettings)applyTheme(currentSettings.theme);const first=$('maskTarget')?.options[0];if(first)first.textContent=texts.maskChoose;};
  setLanguage(currentSettings.language);$('language').value=currentSettings.language;
  const installedVersion = api.runtime.getManifest().version;
  $('extensionVersion').textContent = `${texts.installed} · ${texts.version} ${installedVersion}`;
  $('language').onchange=()=>{setLanguage($('language').value);save({language:$('language').value});};
  applyTheme(currentSettings.theme || 'auto'); $('themeToggle').onclick=cycleTheme;
  updateGingerToggle();
  $('gingerToggle').onclick=()=>{currentSettings.enabled=currentSettings.enabled===false;save({enabled:currentSettings.enabled});updateGingerToggle();};
  for(const button of root.querySelectorAll('[data-help]'))button.onclick=event=>{event.stopPropagation();showHelp(button.dataset.help);};
  $('helpClose').onclick=()=> $('helpDialog').close();
  $('helpDialog').addEventListener('click',event=>{if(event.target===$('helpDialog'))$('helpDialog').close();});
  for(const el of root.querySelectorAll('[data-setting]')){
    const key=el.dataset.setting;
    if(el.type==='checkbox'){el.checked=currentSettings[key];el.onchange=()=>save({[key]:el.checked});}
  }
  $('names').value=currentSettings.names.join('\n');
  $('names').oninput=()=>save({names:$('names').value.split('\n').map(n=>n.trim()).filter(Boolean)});
  $('maskTarget').onchange=()=>{$('createMask').disabled=!$('maskTarget').value;};
  $('createMask').onclick=()=>{const item=roomItems.find(entry=>entry.id===$('maskTarget').value);if(item)makeMask(item,$('createMask'));};
  $('reset').onclick=()=>send({type:'reset'});
  $('addProfile').onclick=()=>{const all=[...currentSettings.profiles,normalizeProfile({name:texts.newProfile,color:'#ef4444'})];save({profiles:all});renderProfiles();};
  renderProfiles();renderMasks();
}
start();