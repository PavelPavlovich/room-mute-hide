// Shared by the content script and the popup.
globalThis.wbApi = globalThis.browser ?? globalThis.chrome;

globalThis.WB_DEFAULTS = {
  enabled: true,
  language: 'auto',  // 'auto' (same as the browser), 'en' or 'ru'
  greenMute: true,   // mute people whose video is mostly green
  greenHide: true,   // hide them too
  greenLevel: 60,    // how much of the picture must be green, in %
  screens: false,    // remove every screen other people share
  embeds: false,     // remove YouTube and other embedded apps
  captions: false,   // remove live captions
  closeGaps: true,   // let the remaining windows fill the space
  names: [], // always mute and hide these people: 'Name' or 'Name = nickname'
};
