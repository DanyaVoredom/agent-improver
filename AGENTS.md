# CDN and Jailbreak

Проектная память. Глобальные правила: ~/.config/opencode/AGENTS.md. Здесь только факты проекта и протокол памяти.

Репозиторий хранит контракт агента и инструменты сборки. Деплоя нет. Remote: https://github.com/DanyaVoredom/cdn, ветка main. Версия контракта: 1.1.0 (VERSION).

## Файлы

- contract.md: правила, принципы, форматы, приоритеты, команды.
- capabilities.md: стиль, Git, контекст и MCP.
- AGENTS.generated.md: собранный артефакт contract.md + capabilities.md; в git, вручную не редактировать.
- AGENTS.md: эта проектная память; в глобальный файл не синхронизируется.
- VERSION и CHANGELOG.md: версия и история контракта.
- Makefile, docs/, templates/, tests/: сборка, документация, шаблон и тесты.

## Команды

- make build: пересобрать артефакт.
- make check: проверить соответствие источникам.
- make test: запустить тесты.
- make lint: проверить контракт и скрипты.
- make status TARGETS="...": показать состояние.
- make sync TARGETS="...": обновить цели; DRY_RUN=1 для предпросмотра.
- scripts/sync-agents.sh --check TARGETS: проверить актуальность без записи.
- make rollback TARGETS="...": восстановить резервную копию.
- scripts/new-project-memory.sh DIR: создать AGENTS.md проекта.

Цели sync обязательны. Они передаются аргументами или через AGENTS_TARGETS; без них sync не запускается. Скрипт поддерживает режимы --check (проверка без записи) и --dry-run. Синхронизация атомарная, сохраняет режим и симлинки, хранит до пяти bak и проверяет cmp. В /root/.config/opencode AGENTS.md добавлен в .gitignore и удалён из индекса; источник правил остаётся здесь. Локальный pre-commit hook `.git/hooks/pre-commit` запускает `make lint`.

## Память

- Проектные факты, планы и результаты храни здесь и в analysis/.
- Секреты, временные результаты и догадки не записывай.

## История

- 2026-12-15: правила антислопа и экономии токенов синхронизированы с глобальным AGENTS.md. Проверка --check и 37 тестов прошли. Дополнительных действий не требуется.
- 2026-12-07: выделен AGENTS.generated.md; из глобальных правил удалены Gradle, IDA/Ghidra и dev/prod; добавлены доказательства, MCP, разделение памяти и стиль.
- 2026-12-07: добавлены status, rollback, lint-contract, режимы sync, тесты, Makefile, шаблон и документация.
- 2026-12-07: уточнены формулировки contract: не выдумывай ничего; выполнять запрос полностью.
- 2026-12-07: добавлены глубина субагентов, brief, передача сессии и контрольные точки контекста.
- 2026-12-15: перенесены проектные факты (версия 1.1.0, main 4d44df3, режим --check, pre-commit).
- 2026-12-20: удалены правила удалённого MCP и глубины субагентов, MCP-политика уточнена под opencode mcp, текст сжат, артефакт и цель синхронизированы.

## Session state 2026-12-17: GitHub migration

- Local remote `origin` is GitHub only; AGENTS remote line updated locally (pre-existing dirty AGENTS changes left uncommitted).
