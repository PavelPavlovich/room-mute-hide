# Установка

Для каждого браузера есть отдельный HTML-установщик. Скачайте файл именно для своего браузера и откройте двойным щелчком.

| Браузер | Установщик |
|---|---|
| Chrome | [Install-Room-Mute-Hide-Chrome.html](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Chrome.html) |
| Edge | [Install-Room-Mute-Hide-Edge.html](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Edge.html) |
| Brave | [Install-Room-Mute-Hide-Brave.html](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Brave.html) |
| Opera | [Install-Room-Mute-Hide-Opera.html](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Opera.html) |
| Vivaldi | [Install-Room-Mute-Hide-Vivaldi.html](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Vivaldi.html) |
| Яндекс Браузер | [Install-Room-Mute-Hide-Yandex.html](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Yandex.html) |
| Firefox | [Install-Room-Mute-Hide-Firefox.html](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Firefox.html) |

## Как работают установщики

1. Установщик проверяет последний опубликованный GitHub Release.
2. Скачивает только пакет для своего браузера.
3. Открывает страницу управления расширениями и показывает нужные шаги.
4. После установки нужно обновить открытые вкладки Whereby.

### Chrome, Edge, Brave, Opera, Vivaldi и Яндекс Браузер

Браузеры не устанавливают ZIP простым перетаскиванием. Распакуйте скачанный архив, откройте страницу расширений, включите режим разработчика и загрузите распакованную папку.

### Firefox

Установщик открывает `about:debugging` и объясняет загрузку XPI как временного дополнения. Текущий XPI не подписан Mozilla, поэтому для постоянной установки требуется подпись через Mozilla Add-ons.

## Обновление

Расширение проверяет GitHub Releases раз в день и сообщает о новой версии. Оно не может самостоятельно заменить свои файлы из-за ограничений браузера. После установки обновления расширение предлагает перезагрузить открытые вкладки Whereby. Также можно вручную обновить страницу Whereby.

## Важно

- Расширение меняет только то, что отображается и воспроизводится в вашем браузере.
- Не запускайте одновременно расширение и userscript в одном браузере.
- Safari пока не поддерживается.
