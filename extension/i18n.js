// Texts of the controls. Both languages must have the same keys.
globalThis.WB_TEXT = {
  en: {
    title:'Room Mute & Hide',installed:'Extension running',version:'Version',on:'On',inRoom:'In the room',reset:'Undo my choices',
    themeAuto:'Theme: browser',themeLight:'Theme: light',themeDark:'Theme: dark',themeAutoTitle:'Follow browser theme',themeLightTitle:'Use light theme',themeDarkTitle:'Use dark theme',
    auto:'Remove automatically',screens:'Shared screens',embeds:'YouTube and other embedded apps',captions:'Live captions',
    profiles:'Color profiles',profilesHint:'Match a color in a participant video. Several profiles can run together.',
    masks:'Visual masks',masksHint:'Create a local pattern from a participant tile. New masks start in observe-only mode.',makeMask:'Create mask',maskCreated:'Mask saved — observe only',maskNoFrame:'No video frame yet. Try again in a moment.',maskSaveError:'Could not save mask',maskMute:'Mute on match',maskHide:'Hide on match',maskThreshold:'Match threshold',maskObserve:'Observe only',
    addProfile:'Add color profile',newProfile:'New profile',profileColor:'Profile color',profileName:'Profile name',
    profileEnabled:'Enabled',remove:'Remove',tolerance:'Hue tolerance',minSaturation:'Min saturation',
    minBrightness:'Min brightness',colorShare:'Required color share',mute:'Mute',hide:'Hide',
    names:'Always remove these people',namesHint:'One per line: Name or Name = nickname',
    closeGaps:'Fill the space left by hidden windows',language:'Language',languageAuto:'Same as the browser',
    noRoom:'Open a Whereby room. If it is already open, reload the page.',empty:'No one else is in the room yet.',
    noName:'(no name)',kindScreen:'Shared screen',kindEmbed:'Embedded app',whyName:'On your list',
    whyScreen:'Shared screen rule',whyProfiles:'Color profile',whyMasks:'Visual mask match',
  },
  ru: {
    title:'Заглушить и скрыть',installed:'Расширение запущено',version:'Версия',on:'Включено',inRoom:'В комнате',reset:'Отменить мой выбор',
    themeAuto:'Тема: браузер',themeLight:'Тема: день',themeDark:'Тема: ночь',themeAutoTitle:'Следовать теме браузера',themeLightTitle:'Включить дневную тему',themeDarkTitle:'Включить ночную тему',
    auto:'Автоматические правила',screens:'Демонстрации экрана',embeds:'YouTube и другие встроенные приложения',captions:'Субтитры',
    profiles:'Цветовые профили',profilesHint:'Распознавание выбранного цвета на видео участника. Можно включить несколько профилей.',
    masks:'Визуальные маски',masksHint:'Создайте локальный шаблон по плитке участника. Новые маски сначала только наблюдают.',makeMask:'Создать маску',maskCreated:'Маска сохранена — режим наблюдения',maskNoFrame:'Кадр видео пока недоступен. Повторите через мгновение.',maskSaveError:'Не удалось сохранить маску',maskMute:'Заглушать при совпадении',maskHide:'Скрывать при совпадении',maskThreshold:'Порог совпадения',maskObserve:'Только наблюдение',
    addProfile:'Добавить цвет',newProfile:'Новый профиль',profileColor:'Цвет профиля',profileName:'Название профиля',
    profileEnabled:'Включён',remove:'Удалить',tolerance:'Допуск оттенка',minSaturation:'Мин. насыщенность',
    minBrightness:'Мин. яркость',colorShare:'Доля цвета в кадре',mute:'Заглушить',hide:'Скрыть',
    names:'Всегда убирать этих людей',namesHint:'По одному в строке: Имя или Имя = прозвище',
    closeGaps:'Заполнять место скрытых окон',language:'Язык',languageAuto:'Как в браузере',
    noRoom:'Откройте комнату Whereby. Если она уже открыта, обновите страницу.',empty:'Кроме вас, в комнате пока никого нет.',
    noName:'(без имени)',kindScreen:'Демонстрация экрана',kindEmbed:'Встроенное приложение',whyName:'Из вашего списка',
    whyScreen:'Правило демонстрации',whyProfiles:'Цветовой профиль',whyMasks:'Совпадение визуальной маски',
  },
};
globalThis.wbTexts=setting=>{const lang=setting==='auto'?navigator.language.slice(0,2).toLowerCase():setting;return {lang:globalThis.WB_TEXT[lang]?lang:'en',...(globalThis.WB_TEXT[lang]??globalThis.WB_TEXT.en)};};
globalThis.wbTranslate=(root,texts)=>{for(const el of root.querySelectorAll('[data-t]'))el.textContent=texts[el.dataset.t];for(const el of root.querySelectorAll('[data-t-hint]'))el.placeholder=texts[el.dataset.tHint];for(const el of root.querySelectorAll('[data-t-label]'))el.setAttribute('aria-label',texts[el.dataset.tLabel]);(root.documentElement??root.querySelector('.panel')).lang=texts.lang;};