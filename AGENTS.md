# Agent Improver

Проектная память. Глобальные правила: ~/.config/opencode/AGENTS.md. Здесь только факты проекта и протокол памяти; история и прошлые session state в analysis/project-history.md.

Репозиторий хранит контракт агента, инструменты сборки и конфигурацию OpenCode. Деплоя нет. Remote: https://github.com/DanyaVoredom/agent-improver, ветка main. Версия контракта: 1.1.0 (VERSION).

## Файлы

- contract.md: правила, принципы, форматы, приоритеты, шаблоны //команд.
- capabilities.md: основные правила, стиль, Git, контекст и экономия токенов.
- AGENTS.generated.md: собранный артефакт contract.md + capabilities.md; в git, вручную не редактировать.
- AGENTS.md: эта проектная память; в глобальный файл не синхронизируется.
- VERSION и CHANGELOG.md: версия и история контракта.
- Makefile, docs/, templates/, tests/: сборка, документация, шаблон и тесты.
- opencode-config/: конфигурация OpenCode, скилл opencode-maintenance, кастомные агенты cheatmaker, olliE, vulnhunter, плагины и analysis; plan отключён; /root/.config/opencode это симлинк на этот каталог.
- analysis/project-history.md: история изменений и прошлые session state.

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

Цели sync обязательны: аргументы или AGENTS_TARGETS. Режимы --check и --dry-run; запись атомарная, сохраняет режим и симлинки, хранит до пяти bak и сверяет cmp. AGENTS.md в opencode-config игнорируется вложенным .gitignore. Pre-commit hook `.git/hooks/pre-commit` запускает `make lint`.

## Память

- Факты, решения и планы храни здесь и в analysis/; подробности и историю переноси в analysis/project-history.md.
- Секреты, временные результаты и догадки не записывай.

## Состояние

- Сделано: контракт и конфиг почищены, opencode-config объединён симлинком, внешние и лишние скиллы и агенты удалены, olliE сжат, plan отключён.
- Проверено: make check, make lint, make test, config-check.sh.
- Открыто: правило анти ИИ-слоп сайты.
