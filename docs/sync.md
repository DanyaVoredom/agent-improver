# Синхронизация AGENTS.md

Источник правил: contract.md и capabilities.md. Артефакт: AGENTS.generated.md. Целевые файлы называются AGENTS.md и задаются явно. Шаблоны команд OpenCode извлекаются из contract.md.

## Цикл изменений

1. Измени contract.md или capabilities.md.
2. Пересобери артефакт: make build.
3. Проверь соответствие: make check.
4. Посмотри состояние целей: make status TARGETS="/root/.config/opencode/AGENTS.md".
5. Проверь будущие изменения: make sync TARGETS="/root/.config/opencode/AGENTS.md" DRY_RUN=1.
6. Обнови цели и команды: make sync TARGETS="/root/.config/opencode/AGENTS.md".
7. Повтори make check и make status.

## Цели

Цели обязательны. Их можно передать аргументами или через AGENTS_TARGETS:

    bash scripts/sync-agents.sh /root/.config/opencode/AGENTS.md
    AGENTS_TARGETS="/root/.config/opencode/AGENTS.md:/home/user/.config/opencode/AGENTS.md" bash scripts/sync-agents.sh

Без целей скрипт завершается с ошибкой.

## Режимы sync

- Обычный запуск пересобирает артефакт, делает резервную копию цели и обновляет её, затем синхронизирует команды.
- --check сравнивает цель и команды с ожидаемым содержимым и ничего не пишет.
- --dry-run показывает, что будет создано или обновлено, и ничего не пишет.

## Команды OpenCode

Шаблоны команд хранятся в contract.md между маркерами `<!-- commands:start -->` и `<!-- commands:end -->`; краткое описание задаётся комментарием `<!-- description: ... -->` и попадает в frontmatter команды. Шаблоны команд входят в AGENTS.generated.md и глобальный AGENTS.md как текст, без служебных комментариев. sync извлекает шаблоны через scripts/render-commands.sh в `<каталог цели>/commands/<name>.md`; для цели /root/.config/opencode/AGENTS.md это /root/.config/opencode/commands. status показывает состояние команд рядом с целью.

## Резервные копии

Перед заменой создаётся target.bak.*, для команд также создаются резервные копии. Хранятся пять последних копий. Запись атомарная: временный файл в каталоге цели, затем mv и проверка cmp. Симлинки сохраняются, режим целевого файла сохраняется.

## Конфигурация OpenCode

Глобальный AGENTS.md в /root/.config/opencode не отслеживается git-репой конфига и добавлен в её .gitignore. Источник правил остаётся в репозитории agent-improver.

## MCP

Проверяй весь список MCP через `opencode mcp list`. Не включай и не отключай серверы самостоятельно: если для задачи нужен отключённый сервер или мешает включённый, попроси пользователя включить или отключить конкретный MCP. Проектные факты остаются в AGENTS.md проекта и analysis/.
