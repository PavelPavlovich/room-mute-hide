# Поддержка браузеров и варианты установки

Сборки формируются из общего исходного кода `extension/`, но получают отдельный манифест и отдельное имя.

| Браузер | Файл | Статус |
|---|---|---|
| Chrome | `room-mute-hide-chrome.zip` | Chromium package |
| Edge | `room-mute-hide-edge.zip` | Chromium package |
| Brave | `room-mute-hide-brave.zip` | Chromium package |
| Opera | `room-mute-hide-opera.zip` | Chromium package |
| Vivaldi | `room-mute-hide-vivaldi.zip` | Chromium package |
| Яндекс Браузер | `room-mute-hide-yandex.zip` | Chromium package |
| Firefox | `room-mute-hide-firefox.xpi` | Gecko metadata; unsigned |
| Safari | `room-mute-hide-safari-source.zip` | Source package for Apple's Safari web-extension packager; not a signed installable app |

Дополнительно:
- `room-mute-hide-universal-installer.zip` — необязательная статическая страница выбора браузера.
- `SHA256SUMS.txt` — контрольные суммы.
- `release-info.json` — описание состава релиза.

Отдельные Chromium ZIP пока различаются именами и метаданными манифеста, но используют общий код. Это не означает, что каждый браузер уже прошёл отдельное функциональное тестирование.

## Установка
- Chromium: распаковать ZIP и установить через страницу управления расширениями в режиме разработчика либо через магазин браузера.
- Firefox: для обычной постоянной установки нужен пакет, подписанный Mozilla. CI создаёт XPI без подписи.
- Safari: ZIP подготовлен для передачи в Apple App Store Connect Web Extension Packager или для упаковки на Mac с помощью Xcode. Подпись и распространение приложения этим workflow не выполняются.

## Универсальная страница
`installer/` определяет браузер, получает файлы последнего GitHub Release и предлагает соответствующий пакет. Она не устанавливает расширение скрытно и не обходит подтверждения браузера.

Для GitHub Pages включите Settings → Pages → Deploy from a branch → main → /(root).
