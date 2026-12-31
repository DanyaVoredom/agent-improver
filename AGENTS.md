# Agent Improver

Проектная память. Глобальные правила: ~/.config/opencode/AGENTS.md. Здесь только факты проекта и протокол памяти; история и прошлые session state в analysis/project-history.md.

Репозиторий хранит контракт агента, инструменты сборки и конфигурацию OpenCode. Деплоя нет. Remote: https://github.com/DanyaVoredom/agent-improver, ветка main. Версия контракта: 1.4.0 (VERSION).

## Файлы

- contract.md: правила, принципы, форматы, приоритеты, шаблоны //команд.
- capabilities.md: основные правила, стиль, Git, контекст и экономия токенов.
- AGENTS.generated.md: собранный артефакт contract.md + capabilities.md; в git, вручную не редактировать.
- AGENTS.md: эта проектная память; в глобальный файл не синхронизируется.
- VERSION и CHANGELOG.md: версия и история контракта.
- Makefile, docs/, templates/, tests/: сборка, документация, шаблон и тесты.
- docs/agents.md: кастомные агенты OpenCode, их стены и добавление новых.
- opencode-config/: конфигурация OpenCode, кастомные агенты cheatmaker, vulnhunter, worker, плагины и analysis; plan отключён; /root/.config/opencode это симлинк на этот каталог.
- opencode-config/agents/worker.md: primary-агент без персоны и ролевых элементов; единственная жёсткая стена это sexual content involving minors.
- .opencode/skills/opencode-maintenance/: проектный скилл обслуживания OpenCode; доступен только в этом проекте.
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

- Сделано: контракт версии 1.4.0, AGENTS.generated.md 14.0 КБ; opencode-config на симлинке; OpenCode 2.7.0, plan отключён, все 9 MCP отключены, шлюз и OPENCODE_MODELS_URL убраны; скилл opencode-maintenance проектный; агенты cheatmaker, vulnhunter, worker с единой стеной на sexual content involving minors; правило сайтов, docs/agents.md; .serena и временные файлы удалены, config-check использует mktemp с очисткой.
- Проверено: make build, make check, make lint, make test, sync --check, cmp, config-check, opencode 2.7.0.
- Сервис OpenCode перезапущен 2026-12-31: pid 32076, OPENCODE_CONFIG_DIR=/root/projects/agent-improver/opencode-config, OPENCODE_MODELS_URL отсутствует; inotify-ошибка по симлинку больше не появляется.
- 2026-12-31: из opencode.json убраны явные пути plugins, локальные folder-title и no-worktree находятся автоматически; дубликаты plugin ID и статус failed устранены.
- Осталось: нет.
- Следующий шаг: нет.
