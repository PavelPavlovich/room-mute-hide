# Room Mute & Hide for Whereby

A browser extension that mutes and hides people and windows in Whereby rooms. It only changes what you see and hear: nobody else in the room is affected.

- **Per person:** separate Mute and Hide buttons for everyone in the room, by name and active ID
- **Shared screens, embedded apps and live captions:** remove them automatically
- **Green screens:** mute and hide people whose video is mostly green
- **Names list:** always remove certain people, with optional nicknames
- **No gaps:** the remaining windows fill the space
- English and Russian

Works in Chrome, Edge and Firefox. A userscript version, `room-mute-hide.user.js`, is meant for Safari on iPhone and Firefox on Android.
So far it has been tested on mock rooms, not on phones or in live calls.

**[Download browser packages](https://github.com/PavelPavlovich/room-mute-hide/releases/latest)** · **[Universal installer](https://pavelpavlovich.github.io/room-mute-hide/installer/)** · **[How to install](INSTALL.md)**

The extension collects no data. Settings stay in your browser. It relies on how Whereby's page is built, so a Whereby update can break it.
This project is not affiliated with Whereby.

## По-русски

Расширение для браузера, которое заглушает и скрывает участников и окна в комнатах Whereby. Меняется только то, что видите и слышите вы: на остальных в комнате это не влияет.

- **Для каждого участника:** отдельные кнопки «Заглушить» и «Скрыть»
- **Демонстрации экрана, встроенные приложения и субтитры:** можно убирать автоматически
- **Зелёный экран:** заглушает и скрывает тех, у кого видео почти полностью зелёное
- **Список имён:** всегда убирает выбранных людей, можно добавить прозвища
- **Без пустых мест:** оставшиеся окна занимают освободившееся место

**[Скачать сборки браузеров](https://github.com/PavelPavlovich/room-mute-hide/releases/latest)** · **[Универсальная установка](https://pavelpavlovich.github.io/room-mute-hide/installer/)** · **[Как установить](INSTALL.ru.md)**

Расширение не собирает данные, настройки хранятся в вашем браузере. Проект не связан с Whereby.

## Development

`extension/` is the source. After changing it, run `node build-userscript.js` to rebuild `room-mute-hide.user.js`.

## Browser packages

See [BROWSER_SUPPORT.md](BROWSER_SUPPORT.md) for the current browser package list and installation limitations. Safari is intentionally excluded from the automated browser packages for now.

## License

[MIT](LICENSE)
