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

- Обычный запуск пересобирает артефакт, делает резервную копию цели и обновляет её, затем синхронизирует команды.
- --check сравнивает цель и команды с ожидаемым содержимым и ничего не пишет.
- --dry-run показывает, что будет создано или обновлено, и ничего не пишет.

## Текстовые команды

Шаблоны команд хранятся в contract.md как обычный текст и входят в AGENTS.generated.md и глобальный AGENTS.md. Отдельные файлы команд OpenCode не создаются.

## Резервные копии

Перед заменой создаётся target.bak.*. Хранятся пять последних копий. Запись атомарная: временный файл в каталоге цели, затем mv и проверка cmp. Симлинки сохраняются, режим целевого файла сохраняется.

## Конфигурация OpenCode

Репозиторий opencode-config объединён в agent-improver как каталог opencode-config. Живой путь /root/.config/opencode это симлинк на /root/projects/agent-improver/opencode-config. Глобальный AGENTS.md внутри opencode-config игнорируется вложенным .gitignore, источник правил остаётся в contract.md и capabilities.md.
