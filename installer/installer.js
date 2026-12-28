(() => {
"use strict";
const API = "https://api.github.com/repos/PavelPavlovich/room-mute-hide/releases/latest";
const $ = id => document.getElementById(id);
let assets = new Map();

function detect() {
  const ua = navigator.userAgent || "";
  if (/YaBrowser/i.test(ua)) return "yandex";
  if (/Edg\//i.test(ua)) return "edge";
  if (/OPR\//i.test(ua) || /Opera/i.test(ua)) return "opera";
  if (/Vivaldi/i.test(ua)) return "vivaldi";
  if (/Firefox\//i.test(ua)) return "firefox";
  if (/Safari\//i.test(ua) && !/Chrome|Chromium|Edg|OPR/i.test(ua)) return "safari";
  if (/Chrome\//i.test(ua)) return "chrome";
  return "unknown";
}
async function brave() {
  try { return !!(navigator.brave && await navigator.brave.isBrave()); }
  catch (_) { return false; }
}
const names = {chrome:"Google Chrome",edge:"Microsoft Edge",brave:"Brave",opera:"Opera",vivaldi:"Vivaldi",yandex:"Яндекс Браузер",firefox:"Firefox",safari:"Safari",unknown:"Неизвестный браузер"};
function show(target) {
  $("detected").textContent = names[target] || names.unknown;
  const link = $("primary"), notice = $("notice");
  link.hidden = true; notice.textContent = "";
  if (target === "safari") {
    notice.textContent = "Сборка Safari пока не опубликована: нужна отдельная упаковка и подпись через инструменты Apple.";
    return;
  }
  const file = target === "firefox" ? "room-mute-hide-firefox.xpi" : "room-mute-hide-" + target + ".zip";
  const asset = assets.get(file);
  if (!asset) {
    notice.textContent = "В последнем релизе нет готового пакета для этого браузера.";
    return;
  }
  link.href = asset.browser_download_url;
  link.textContent = "Скачать для " + (names[target] || target);
  link.hidden = false;
  notice.textContent = target === "firefox"
    ? "XPI не подписан Mozilla в CI. Для обычной постоянной установки потребуется подписанный пакет."
    : "Если браузер не предлагает установку из ZIP, распакуйте архив и установите через страницу управления расширениями.";
}
async function start() {
  let target = detect();
  if (target === "chrome" && await brave()) target = "brave";
  $("detected").textContent = names[target] || names.unknown;
  try {
    const response = await fetch(API, {headers: {"Accept":"application/vnd.github+json"}});
    if (!response.ok) throw new Error("GitHub API HTTP " + response.status);
    const release = await response.json();
    (release.assets || []).forEach(asset => assets.set(asset.name, asset));
    $("status").textContent = "Последний релиз: " + (release.tag_name || release.name || "без тега") + ".";
    show(target);
  } catch (error) {
    $("status").textContent = "Не удалось получить список пакетов. Откройте страницу релизов GitHub.";
    $("notice").textContent = String(error.message || error);
  }
}
$("choices").addEventListener("click", event => {
  const button = event.target.closest("button[data-target]");
  if (button) show(button.dataset.target);
});
start();
})();
