(() => {
  "use strict";
  const api = globalThis.browser ?? globalThis.chrome;
  const REPOSITORY = "PavelPavlovich/room-mute-hide";
  const RELEASE_API = `https://api.github.com/repos/${REPOSITORY}/releases/latest`;
  const RELEASES_PAGE = `https://github.com/${REPOSITORY}/releases/latest`;
  const ALARM = "room-mute-hide-daily-update-check";
  const CURRENT_VERSION = api.runtime.getManifest().version;
  const ICONS = {16:{on:"icons/on16.png",off:"icons/off16.png"},48:{on:"icons/on48.png",off:"icons/off48.png"},128:{on:"icons/on128.png",off:"icons/off128.png"}};
  async function syncActionIcon(enabled) {
    try { await api.action.setIcon({path:Object.fromEntries(Object.entries(ICONS).map(([size,paths])=>[size,paths[enabled?"on":"off"]]))}); }
    catch (error) { console.warn("АнтиРыжий: action icon update failed", error); }
  }
  api.storage.local.get(["enabled"]).then(value=>syncActionIcon(value.enabled !== false));
  api.storage.onChanged.addListener((changes, area)=>{if(area==="local" && changes.enabled) syncActionIcon(changes.enabled.newValue !== false);});
  // The toolbar icon itself is the master enable/disable switch.
  api.action.onClicked.addListener(async () => {
    const stored = await api.storage.local.get(["enabled"]);
    await api.storage.local.set({ enabled: stored.enabled === false });
  });

  // Open the full settings page from the toolbar icon's context menu.
  api.runtime.onInstalled.addListener(() => {
    const menu = {
      id: "room-mute-hide-open-settings",
      title: "Открыть настройки АнтиРыжего",
      contexts: ["action"]
    };
    if (globalThis.browser) {
      api.contextMenus.removeAll()
        .then(() => api.contextMenus.create(menu))
        .catch(error => console.warn("АнтиРыжий: context menu setup failed", error));
    } else {
      api.contextMenus.removeAll(() => api.contextMenus.create(menu));
    }
  });
  api.contextMenus.onClicked.addListener(info => {
    if (info.menuItemId === "room-mute-hide-open-settings") {
      api.tabs.create({ url: api.runtime.getURL("popup.html") });
    }
  });
  const UPDATE_PAGE = "update.html";

  function versionParts(value) {
    return String(value || "").replace(/^v/i, "").split(/[.+-]/).slice(0, 3).map(part => {
      const n = Number.parseInt(part, 10);
      return Number.isFinite(n) ? n : 0;
    });
  }
  function isNewer(remote, local) {
    const a = versionParts(remote), b = versionParts(local);
    for (let i = 0; i < 3; i++) {
      if ((a[i] || 0) > (b[i] || 0)) return true;
      if ((a[i] || 0) < (b[i] || 0)) return false;
    }
    return false;
  }
  async function notify(id, title, message, state) {
    await api.storage.local.set({ pendingUpdateNotice: state });
    await api.notifications.create(id, {
      type: "basic",
      iconUrl: api.runtime.getURL("icon128.png"),
      title,
      message
    });
  }
  async function checkForUpdate() {
    try {
      const response = await fetch(RELEASE_API, {
        headers: { "Accept": "application/vnd.github+json" },
        cache: "no-store"
      });
      if (!response.ok) return;
      const release = await response.json();
      const remoteVersion = String(release.tag_name || "").replace(/^v/i, "");
      if (!remoteVersion || !isNewer(remoteVersion, CURRENT_VERSION)) return;
      const stored = await api.storage.local.get(["lastNotifiedVersion"]);
      if (stored.lastNotifiedVersion === remoteVersion) return;
      await api.storage.local.set({ lastNotifiedVersion: remoteVersion });
      await notify(
        "room-mute-hide-update-available",
        "Доступно обновление Room Mute & Hide",
        `Новая версия ${remoteVersion}. Нажмите, чтобы открыть страницу обновления.`,
        { type: "available", version: remoteVersion, url: release.html_url || RELEASES_PAGE }
      );
    } catch (error) {
      console.warn("Room Mute & Hide: update check failed", error);
    }
  }
  async function openUpdatePage(state) {
    const query = new URLSearchParams(state || {}).toString();
    await api.tabs.create({ url: api.runtime.getURL(UPDATE_PAGE) + (query ? "?" + query : "") });
  }
  api.notifications.onClicked.addListener(async notificationId => {
    if (!notificationId.startsWith("room-mute-hide-")) return;
    const stored = await api.storage.local.get(["pendingUpdateNotice"]);
    await openUpdatePage(stored.pendingUpdateNotice || { type: "available" });
    await api.notifications.clear(notificationId);
  });
  api.alarms.onAlarm.addListener(alarm => {
    if (alarm.name === ALARM) checkForUpdate();
  });
  api.runtime.onInstalled.addListener(details => {
    api.alarms.create(ALARM, { periodInMinutes: 1440 });
    if (details.reason === "update" || details.reason === "install") {
      const firstInstall = details.reason === "install";
      notify(
        firstInstall ? "room-mute-hide-installed" : "room-mute-hide-updated",
        firstInstall ? "АнтиРыжий установлен" : "АнтиРыжий обновлён",
        firstInstall
          ? "Чтобы расширение заработало в открытых комнатах, перезагрузите вкладки Whereby."
          : "Чтобы изменения заработали в Whereby, перезагрузите открытые вкладки с комнатами.",
        { type: "installed", reason: details.reason }
      ).catch(error => console.warn("Room Mute & Hide: installation notification failed", error));
    } else {
      checkForUpdate();
    }
  });
  api.runtime.onStartup.addListener(checkForUpdate);
  api.runtime.onMessage.addListener((message, sender, sendResponse) => {
    if (message?.type !== "reload-whereby-tabs") return;
    api.tabs.query({ url: ["https://whereby.com/*", "https://*.whereby.com/*"] })
      .then(tabs => Promise.all(tabs.map(tab => api.tabs.reload(tab.id))))
      .then(() => sendResponse({ ok: true }))
      .catch(error => sendResponse({ ok: false, error: String(error) }));
    return true;
  });
})();
