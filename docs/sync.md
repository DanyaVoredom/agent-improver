# Синхронизация AGENTS.md

Источник правил: contract.md и capabilities.md. Артефакт: AGENTS.generated.md. Целевые файлы называются AGENTS.md и задаются явно.

## Цикл изменений

1. Измени contract.md или capabilities.md.
2. Пересобери артефакт: make build.
3. Проверь соответствие: make check.
4. Посмотри состояние целей: make status TARGETS="/root/.config/opencode/AGENTS.md".
5. Проверь будущие изменения: make sync TARGETS="/root/.config/opencode/AGENTS.md" DRY_RUN=1.
6. Обнови цели: make sync TARGETS="/root/.config/opencode/AGENTS.md".
7. Повтори make check и make status.

## Цели

Цели обязательны. Их можно передать аргументами или через AGENTS_TARGETS:

    bash scripts/sync-agents.sh /root/.config/opencode/AGENTS.md
    AGENTS_TARGETS="/root/.config/opencode/AGENTS.md:/home/user/.config/opencode/AGENTS.md" bash scripts/sync-agents.sh

Без целей скрипт завершается с ошибкой.

## Режимы sync

- Обычный запуск пересобирает артефакт, делает резервную копию цели и обновляет её.
- --check сравнивает цель с артефактом и ничего не пишет.
- --dry-run показывает, что будет создано или обновлено, и ничего не пишет.

## Резервные копии

Перед заменой создаётся target.bak.*. Для каждой цели хранятся пять последних копий. Запись атомарная: временный файл в каталоге цели, затем mv и проверка cmp. Симлинки сохраняются, режим целевого файла сохраняется.

## Конфигурация OpenCode

Глобальный AGENTS.md в /root/.config/opencode не отслеживается git-репой конфига и добавлен в её .gitignore. Источник правил остаётся в репозитории cdn.

## MCP

Проверяй серверы через `opencode mcp list`, управляй через `opencode mcp` (`--help`: list, add, auth, logout) и `/mcps`. Включение и отключение задаётся полем `disabled` в `mcp.servers` конфигурации OpenCode или подключением и отключением в `/mcps`; после задачи возвращай исходное состояние. Проектные факты остаются в AGENTS.md проекта и analysis/.
