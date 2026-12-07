# CDN and Jailbreak

Репозиторий с контрактом, описанием возможностей агента и инструментами сборки AGENTS.md.

## Файлы

- contract.md: правила, принципы, форматы, приоритеты и команды.
- capabilities.md: основные правила, стиль, Git, контекст, MCP и память.
- AGENTS.generated.md: собранный артефакт, отслеживается в git.
- AGENTS.md: проектная память репозитория, в глобальный файл не синхронизируется.
- VERSION: версия контракта.
- CHANGELOG.md: история изменений.
- Makefile: build, check, test, lint, status, sync, rollback.

## Скрипты

- scripts/merge-agents.sh: пересобирает AGENTS.generated.md.
- scripts/check-agents.sh: проверяет соответствие артефакта источникам.
- scripts/sync-agents.sh: пересобирает артефакт и обновляет целевые AGENTS.md.
  - цели обязательны: аргументы или AGENTS_TARGETS;
  - --check сравнивает цели с артефактом без записи;
  - --dry-run показывает будущие изменения без записи;
  - перед заменой создаёт target.bak.* и хранит пять последних копий;
  - пишет атомарно, сохраняет режим и симлинки, проверяет результат через cmp.
- scripts/rollback-agents.sh: показывает и восстанавливает резервные копии.
- scripts/status.sh: показывает версию, состояние артефакта, целей, git-реп, hook, MCP и памяти.
- scripts/lint-contract.sh: проверяет дубли, типографику, проектные правила и секреты.
- scripts/install-hooks.sh: устанавливает pre-commit hook.
- scripts/new-project-memory.sh: создаёт AGENTS.md проекта из шаблона.

## Документация

- docs/sync.md: цикл изменений, цели, режимы и резервные копии.
- docs/recovery.md: список копий, откат и ручное восстановление.
- templates/project-AGENTS.md: шаблон проектной памяти.

## Быстрый старт

```sh
make build
make check
make test
make lint
make status TARGETS="/root/.config/opencode/AGENTS.md"
make sync TARGETS="/root/.config/opencode/AGENTS.md"
make sync TARGETS="/root/.config/opencode/AGENTS.md" DRY_RUN=1
make rollback TARGETS="/root/.config/opencode/AGENTS.md"
```

## Проверка

```sh
bash scripts/check-agents.sh
bash tests/run.sh
```

## Контакты

- [t.me/jailbreaksai](https://t.me/jailbreaksai)
- [t.me/DanyaVoredom](https://t.me/DanyaVoredom)
