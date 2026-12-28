# Установка

Выберите браузер и скачайте соответствующий файл из [последнего релиза](https://github.com/PavelPavlovich/room-mute-hide/releases/latest). Если релизов пока нет, временные сборки доступны в [GitHub Actions](https://github.com/PavelPavlovich/room-mute-hide/actions/workflows/build-extension.yml).

## Какой файл скачивать

| Браузер | Файл |
|---|---|
| Chrome | `room-mute-hide-chrome.zip` |
| Edge | `room-mute-hide-edge.zip` |
| Brave | `room-mute-hide-brave.zip` |
| Opera | `room-mute-hide-opera.zip` |
| Vivaldi | `room-mute-hide-vivaldi.zip` |
| Яндекс Браузер | `room-mute-hide-yandex.zip` |
| Firefox | `room-mute-hide-firefox.xpi` |

Не скачивайте все архивы: нужен только файл для вашего браузера. Универсальный установщик — дополнительный вариант, он не обязателен.

## Chrome, Edge, Brave, Opera, Vivaldi и Яндекс Браузер

1. Скачайте ZIP для своего браузера и распакуйте его в отдельную папку.
2. Откройте страницу расширений:
   - Chrome: `chrome://extensions`
   - Edge: `edge://extensions`
   - Brave: `brave://extensions`
   - Opera: `opera://extensions`
   - Vivaldi: `vivaldi://extensions`
   - Яндекс Браузер: `browser://extensions`
3. Включите **Режим разработчика**.
4. Нажмите **Загрузить распакованное расширение** и выберите распакованную папку.
5. Обновите уже открытые вкладки Whereby.

Если браузер не принимает ZIP напрямую, это ожидаемо: сначала архив нужно распаковать.

## Firefox

Для временной проверки:

1. Скачайте `room-mute-hide-firefox.xpi`.
2. Откройте `about:debugging#/runtime/this-firefox`.
3. Нажмите **Загрузить временное дополнение…** и выберите XPI.

Временное дополнение удаляется после закрытия Firefox. Для постоянной установки требуется подпись Mozilla. CI собирает XPI без подписи; его можно отправить на проверку через [Mozilla Add-ons Developer Hub](https://addons.mozilla.org/developers/).

## Универсальный установщик

Архив `room-mute-hide-universal-installer.zip` содержит статическую страницу выбора браузера. Распакуйте архив и откройте `index.html). Страница получает список файлов последнего GitHub Release и предлагает подходящий пакет.

Установщик не устанавливает расширение автоматически и не обходит защиту браузера. Если GitHub Release ещё не опубликован, используйте страницу [Releases](https://github.com/PavelPavlovich/room-mute-hide/releases) или [Actions](https://github.com/PavelPavlovich/room-mute-hide/actions).

## Обновление

1. Скачайте новую версию пакета.
2. Распакуйте её в папку (для Chromium-браузеров).
3. На странице расширений удалите старую версию или загрузите новую папку через **Загрузить распакованное расширение**.
4. Обновите вкладки Whereby.

## Важно

- Расширение меняет только то, что отображается и воспроизводится в вашем браузере. Оно не управляет другими участниками комнаты.
- В одном браузере не запускайте одновременно расширение и userscript.
- Safari не входит в текущие браузерные сборки.
