// Shared by the content script and the popup.
globalThis.wbApi = globalThis.browser ?? globalThis.chrome;

globalThis.WB_DEFAULTS = {
  enabled: true,
  language: 'auto',
  theme: 'auto',
  masks: [],
  profiles: [
    { id: 'green-default', name: 'Green', color: '#22c55e', tolerance: 24, saturation: 35, brightness: 30, level: 60, mute: true, hide: true, enabled: true }
  ],
  screens: false,
  embeds: false,
  captions: false,
  closeGaps: true,
  names: [],
};