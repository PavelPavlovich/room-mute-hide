(() => {
  "use strict";
  const api = globalThis.browser ?? globalThis.chrome;
  const REPOSITORY = "PavelPavlovich/room-mute-hide";
  const RELEASE_API = `https://api.github.com/repos/${REPOSITORY}/releases/latest`;
  const RELEASES_PAGE = `https://github.com/${REPOSITORY}/releases/latest`;
  const params = new URLSearchParams(location.search);
  const state = params.get("type") || "available";
  const $ = id => document.getElementById(id);
  function detectBrowser() {
    const ua = navigator.userAgent || "";
    if (/YaBrowser/i.test(ua)) return "yandex";
    if (/Edg\//i.test(ua)) return "edge";
    if (/OPR\//i.test(ua) || /Opera/i.test(ua)) return "opera";
    if (/Vivaldi/i.test(ua)) return "vivaldi";
    if (/Firefox\//i.test(ua)) return "firefox";
    if (/Chrome\//i.test(ua)) return "chrome";
    return "unknown";
  }
  async function getTarget() {
    let target = detectBrowser();
    if (target === "chrome" && navigator.brave?.isBrave) {
      try { if (await navigator.brave.isBrave()) target = "brave"; } catch (_) {}
    }
    return target;
  }
  async function showAvailableUpdate() {
    $("title").textContent = "Доступно обновление";
    $("message").textContent = "Проверяем последнюю версию и подбираем пакет для этого браузера…";
    $("available").hidden = false;
    try {
      const [response, target] = await Promise.all([
        fetch(RELEASE_API, { headers: { "Accept": "application/vnd.github+json" }, cache: "no-store" }),
        getTarget()
      ]);
      if (!response.ok) throw new Error("GitHub API: HTTP " + response.status);
      const release = await response.json();
      const names = {chrome:"Google Chrome",edge:"Microsoft Edge",brave:"Brave",opera:"Opera",vivaldi:"Vivaldi",yandex:"Яндекс Браузер",firefox:"Firefox"};
      const filename = target === "firefox" ? "room-mute-hide-firefox.xpi" : (target === "unknown" ? "" : "room-mute-hide-" + target + ".zip");
      const asset = (release.assets || []).find(item => item.name === filename);
      if (!asset) {
        $("message").textContent = "Не удалось подобрать пакет для браузера " + (names[target] || "неизвестного типа") + ".";
        $("release").href = release.html_url || RELEASES_PAGE;
        $("release").textContent = "Открыть страницу релиза";
        return;
      }
      $("message").textContent = "Найдена версия " + String(release.tag_name || release.name) + ". Браузер: " + names[target] + ".";
      $("release").href = asset.browser_download_url;
      $("release").textContent = "Скачать обновление для " + names[target];
      $("filename").textContent = "Файл: " + asset.name;
      $("filename").hidden = false;
      $("hint").textContent = target === "firefox"
        ? "XPI собирается без подписи Mozilla. Для постоянной установки требуется подписанная версия."
        : "Распакуйте ZIP и обновите расширение через страницу расширений браузера. Браузер не разрешает расширению заменить собственные файлы самостоятельно.";
    } catch (error) {
      $("message").textContent = "Не удалось получить пакет с GitHub: " + error.message;
      $("release").href = RELEASES_PAGE;
      $("release").textContent = "Открыть релизы GitHub";
    }
  }
  if (state === "installed") {
    const firstInstall = params.get("reason") === "install";
    $("title").textContent = firstInstall ? "Расширение установлено" : "Обновление установлено";
    $("message").textContent = (firstInstall ? "Room Mute & Hide версии " : "Room Mute & Hide обновлено до версии ") +
      api.runtime.getManifest().version + ". Перезагрузите открытые вкладки Whereby, чтобы расширение заработало.";
    $("available").hidden = true;
    $("installed").hidden = false;
  } else {
    showAvailableUpdate();
  }
  $("reload").addEventListener("click", async () => {
    $("reload").disabled = true;
    $("result").textContent = "Перезагружаем вкладки Whereby…";
    try {
      const result = await api.runtime.sendMessage({ type: "reload-whereby-tabs" });
      $("result").textContent = result?.ok ? "Готово. Вкладки Whereby перезагружены." : "Не удалось перезагрузить вкладки: " + (result?.error || "неизвестная ошибка");
    } catch (error) {
      $("result").textContent = "Не удалось выполнить действие: " + error.message;
    } finally { $("reload").disabled = false; }
  });
})();
