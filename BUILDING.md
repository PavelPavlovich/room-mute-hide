# Сборка расширения для браузеров

Workflow: `.github/workflows/build-extension.yml`.

## Что собирается
- Chrome, Edge, Brave, Opera, Vivaldi и Яндекс Браузер — отдельные ZIP с Chromium-манифестом.
- Firefox — XPI с Gecko metadata и без Chromium-only поля `minimum_chrome_version`.
- Safari пока не собирается в Linux CI: нужны macOS, Apple's Safari Web Extension Converter, Xcode и подпись.

## Запуск
Откройте Actions → **Build browser extensions** → **Run workflow**. Скачайте artifact `room-mute-hide-browser-packages`.

## GitHub Releases
При push тега вида `v1.2.1` workflow собирает пакеты и прикрепляет их к GitHub Release. Версия тега должна совпадать с версией в `extension/manifest.json`.

Пример после обновления версии в манифесте:
```bash
git tag v1.2.2
git push origin v1.2.2
```

## Универсальная страница
Каталог `installer/` — статический выборщик пакета. Для GitHub Pages включите Settings → Pages → Deploy from a branch → main → /(root).

Установщик определяет браузер и предлагает подходящий пакет. Он не обходит подтверждения браузера или требования подписи.

## Ограничения
Раздельные Chromium ZIP пока являются вариантами упаковки и манифеста, а не результатом отдельных функциональных тестов. Firefox XPI не подписан Mozilla в CI.
