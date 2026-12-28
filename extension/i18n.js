// Texts of the controls. Both languages must have the same keys.
globalThis.WB_TEXT = {
  en: {
    title: 'Room Mute & Hide',
    on: 'On',
    inRoom: 'In the room',
    reset: 'Undo my choices',
    auto: 'Remove automatically',
    screens: 'Shared screens',
    embeds: 'YouTube and other embedded apps',
    captions: 'Live captions',
    green: 'Green screens',
    mute: 'Mute',
    hide: 'Hide',
    greenMute: 'Mute',
    greenHide: 'Hide',
    greenLevel: 'Minimum share of green:',
    names: 'Always remove these people',
    namesHint: 'One per line: Name or Name = nickname',
    closeGaps: 'Fill the space left by hidden windows',
    language: 'Language',
    languageAuto: 'Same as the browser',
    close: 'Close',
    noRoom: 'Open a Whereby room. If it is already open, reload the page.',
    empty: 'No one else is in the room yet.',
    noName: '(no name)',
    kindScreen: 'Shared screen',
    kindEmbed: 'Embedded app',
    whyName: 'On your list',
    whyGreen: 'Green screen',
  },
  ru: {
    title: 'Заглушить и скрыть',
    on: 'Включено',
    inRoom: 'В комнате',
    reset: 'Отменить мой выбор',
    auto: 'Убирать автоматически',
    screens: 'Демонстрации экрана',
    embeds: 'YouTube и другие встроенные приложения',
    captions: 'Субтитры',
    green: 'Зелёный экран',
    mute: 'Заглушить',
    hide: 'Скрыть',
    greenMute: 'Отключать звук',
    greenHide: 'Скрывать окно',
    greenLevel: 'Минимальная доля зелёного:',
    names: 'Всегда убирать этих людей',
    namesHint: 'По одному в строке: Имя или Имя = прозвище',
    closeGaps: 'Заполнять место скрытых окон',
    language: 'Язык',
    languageAuto: 'Как в браузере',
    close: 'Закрыть',
    noRoom: 'Откройте комнату Whereby. Если она уже открыта, обновите страницу.',
    empty: 'Кроме вас, в комнате пока никого нет.',
    noName: '(без имени)',
    kindScreen: 'Демонстрация экрана',
    kindEmbed: 'Встроенное приложение',
    whyName: 'Из вашего списка',
    whyGreen: 'Зелёный экран',
  },
};

// Returns the texts for a language setting: 'auto', 'en' or 'ru'.
globalThis.wbTexts = setting => {
  const lang = setting === 'auto' ? navigator.language.slice(0, 2).toLowerCase() : setting;
  return { lang: globalThis.WB_TEXT[lang] ? lang : 'en', ...(globalThis.WB_TEXT[lang] ?? globalThis.WB_TEXT.en) };
};

// Fills every element marked with data-t (text), data-t-hint (placeholder) or data-t-label (screen readers).
globalThis.wbTranslate = (root, texts) => {
  for (const el of root.querySelectorAll('[data-t]')) el.textContent = texts[el.dataset.t];
  for (const el of root.querySelectorAll('[data-t-hint]')) el.placeholder = texts[el.dataset.tHint];
  for (const el of root.querySelectorAll('[data-t-label]')) el.setAttribute('aria-label', texts[el.dataset.tLabel]);
  (root.documentElement ?? root.querySelector('.panel')).lang = texts.lang;
};
