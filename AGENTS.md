# Agent Improver

Проектная память. Глобальные правила: ~/.config/opencode/AGENTS.md. Здесь только факты проекта и протокол памяти; история и прошлые session state в analysis/project-history.md.

Репозиторий хранит контракт агента, инструменты сборки и конфигурацию OpenCode. Деплоя нет. Remote: https://github.com/DanyaVoredom/agent-improver, ветка main. Версия контракта: 1.3.0 (VERSION).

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

- Сделано: контракт и конфиг почищены, версия 1.3.0; contract.md и capabilities.md сжаты до 12.7 КБ; opencode-config объединён симлинком; внешние и лишние скиллы и агенты удалены, olliE удалён, plan отключён; шлюз каталога моделей удалён, /root/.local/bin/opencode ведёт на /root/.opencode/bin/opencode, OPENCODE_MODELS_URL убран из service.json; скилл opencode-maintenance перенесён в проектный .opencode/skills и обновлён под OpenCode 2.7.0 и отключённые MCP; создан агент worker без персоны; cheatmaker и vulnhunter приведены к формату worker; у worker, cheatmaker и vulnhunter единственная стена на sexual content involving minors уточнена до одной строки отказа без морали и обходных путей; добавлено правило оформления сайтов и docs/agents.md; удалены opencode-config/.serena и старые временные файлы тестов и config-check, config-check использует mktemp с очисткой; старые заметки и бэкапы удалены.
- Проверено: make build, make check, make lint, make test, sync --check, cmp, config-check, opencode 2.7.0.
- Особенность: текущий сервис OpenCode сохраняет старый OPENCODE_MODELS_URL до перезапуска; прокси остановлен, сервис не перезапускался, чтобы не прервать сессию.
