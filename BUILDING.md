# Сборка расширения через GitHub Actions

В репозитории есть workflow `.github/workflows/build-extension.yml`.

## Что делает текущая версия

- Проверяет `manifest.json` и обязательные поля.
- Упаковывает содержимое указанной папки расширения в ZIP и XPI.
- Создаёт `build-report.json`.
- Публикует три файла как GitHub Actions Artifact на 30 дней.

Workflow не запускает npm, shell-скрипты или другие команды из загружаемого репозитория. Это намеренное ограничение безопасности первой версии.

## Первый запуск

1. Открой вкладку **Actions** этого репозитория.
2. Если GitHub показывает предупреждение о выключенных Actions для форка, нажми **I understand my workflows, go ahead and enable them**.
3. Выбери **Build browser extension**.
4. Нажми **Run workflow**.
5. Для текущего проекта оставь значения:
   - Repository: `PavelPavlovich/room-mute-hide`
   - Ref: `main`
   - Extension path: `extension`
6. После завершения открой запуск и скачай Artifact из раздела **Artifacts**.

## Сборка другого публичного проекта

В форме **Run workflow** укажи:
- Repository: `owner/repository`
- Ref: ветка, тег или commit SHA
- Extension path: папка, где лежит `manifest.json` (например, `extension`, `dist` или `.`)

Для проекта, который уже содержит готовое расширение, это режим упаковки. Автоматический запуск сторонних build-скриптов пока намеренно не включён: перед добавлением такого режима нужно отдельно проверять команды и зависимости проекта.

## ZIP и XPI

Оба файла содержат один и тот же пакет расширения. XPI здесь не подписывается Mozilla; для постоянной установки Firefox может потребоваться подпись Mozilla.
