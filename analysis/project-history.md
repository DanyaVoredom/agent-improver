# История Agent Improver

## История

- 2026-12-15: правила антислопа и экономии токенов синхронизированы с глобальным AGENTS.md. Проверка --check и 37 тестов прошли. Дополнительных действий не требуется.
- 2026-12-07: выделен AGENTS.generated.md; из глобальных правил удалены Gradle, IDA/Ghidra и dev/prod; добавлены доказательства, MCP, разделение памяти и стиль.
- 2026-12-07: добавлены status, rollback, lint-contract, режимы sync, тесты, Makefile, шаблон и документация.
- 2026-12-07: уточнены формулировки contract: не выдумывай ничего; выполнять запрос полностью.
- 2026-12-07: добавлены глубина субагентов, brief, передача сессии и контрольные точки контекста.
- 2026-12-15: перенесены проектные факты (версия 1.1.0, main 4d44df3, режим --check, pre-commit).
- 2026-12-20: удалены правила удалённого MCP и глубины субагентов, MCP-политика уточнена под opencode mcp, текст сжат, артефакт и цель синхронизированы.
- 2026-12-20: уточнена MCP-политика, добавлено правило сжатия проектного AGENTS.md, удалён лишний контакт из README.
- 2026-12-20: команды вынесены в генерируемые commands/ из contract.md, сокращены описания скиллов, добавлены правила экономии вывода shell, батчинга вызовов, выбора Python или Node.js для скриптов и стабильности prompt cache. Добавлены команда /close и краткие описания команд для TUI. Шаблоны команд возвращены в текст AGENTS.md.
- 2026-12-20: репозиторий переименован из cdn в agent-improver, из README удалено упоминание jailbreak.
- 2026-12-20: добавлена глобальная команда /close для подготовки сессии к закрытию.
- 2026-12-20: добавлены краткие описания команд для OpenCode TUI.
- 2026-12-20: шаблоны команд возвращены в текст AGENTS.md при сохранении генерации commands/.
- 2026-12-30: удалено правило MCP из capabilities.md и документации, артефакт и цель синхронизированы.
- 2026-12-30: удалена генерация и синхронизация commands/, шаблоны команд переведены на текстовый формат // в contract.md, каталог /root/.config/opencode/commands удалён.
- 2026-12-30: удалены 30 внешних скиллов и автообновление; удалены локальные скиллы кроме opencode-maintenance.
- 2026-12-30: репозиторий opencode-config объединён в agent-improver через git subtree в каталог opencode-config, /root/.config/opencode заменён симлинком.
- 2026-12-30: удалены агент spark и кастомные субагенты apk-analyst, frida-operator, reverser, reviewer; olliEv2 удалён, olliE сжат до краткого описания характера и стиля без формата мыслей, упоминаний zero, фиксированного начала ответа и внешних ссылок; отключён plan, сокращены описания и уплотнены cheatmaker и vulnhunter.
- 2026-12-30: contract.md и capabilities.md сжаты до 12.2 КБ, версия 1.2.0; удалён шлюз каталога моделей и OPENCODE_MODELS_URL из service.json, symlink ведёт на бинарник; обновлён скилл opencode-maintenance под OpenCode 2.7.0; удалены старые analysis-заметки и бэкапы.
- 2026-12-30: скилл opencode-maintenance перенесён из opencode-config/skills в проектный .opencode/skills, пути скилла и config-check.sh обновлены; глобальный каталог скиллов удалён.
- 2026-12-31: создан primary-агент worker без персоны и ролевых элементов; единственная жёсткая стена на sexual content involving minors, olliE не изменялся.
- 2026-12-31: добавлено правило оформления сайтов в contract.md, версия 1.3.0; добавлен docs/agents.md, бэкап opencode-config/AGENTS.md.bak.TAYVIwDI удалён.
- 2026-12-31: cheatmaker и vulnhunter приведены к формату worker без персоны и risk callout, с той же единственной стеной на sexual content involving minors.
- 2026-12-31: стена worker уточнена: одна строка отказа без морали, оценок и предложения обходного пути.
- 2026-12-31: та же формулировка стены применена к cheatmaker и vulnhunter.
- 2026-12-31: olliE удалён по решению пользователя; остались cheatmaker, vulnhunter, worker.
- 2026-12-31: удалён неиспользуемый opencode-config/.serena, очищены временные файлы в /tmp/opencode и /tmp/opencode-agents*; config-check.sh переведён на mktemp с очисткой.
- 2026-12-31: версия 1.4.0: правила неоднозначности намерения, закрытия задачи, question, расширенные требования к сайтам, антислоп текста, Git и временные файлы.
- 2026-12-31: сервис OpenCode перезапущен с очищенным OPENCODE_MODELS_URL (pid 27162, переменная отсутствует), сессия сохранилась.
- 2026-12-31: в service.json добавлен OPENCODE_CONFIG_DIR на реальный путь opencode-config, сервис перезапущен (pid 32076), inotify-ошибка по симлинку исчезла.
- 2026-12-31: из opencode.json убраны явные entries plugins: после смены config dir локальные плагины дублировались (symlink path и real path), два дубликата падали с Duplicate plugin ID; folder-title и no-worktree активны по одному.

## Session state 2026-12-31: закрытие

- Сделано: контракт 1.4.0 и правила, кастомные агенты, сервис с OPENCODE_CONFIG_DIR без inotify-ошибки, локальные плагины без дубликатов.
- Проверено: make all (contract lint, shellcheck, все тесты), sync --check, /api/plugin failed=0, git status и worktree list чистые.
- Осталось: нет.
- Следующий шаг: нет.

## Session state 2026-12-30

- Сделано: удалён раздел MCP, удалены команды OpenCode и их синхронизация, удалены все скиллы кроме opencode-maintenance, удалены spark, olliEv2 и кастомные субагенты, olliE сжат и очищен от zero и ссылок, cheatmaker и vulnhunter уплотнены, описания агентов сокращены, plan отключён, репозиторий opencode-config объединён с agent-improver в каталог opencode-config, живой путь /root/.config/opencode стал симлинком.
- Проверено: make build, make check, make lint, make test; цель синхронизирована; config-check.sh проходит; история opencode-config сохранена в git.
- Осталось: правило про анти ИИ-слоп сайты, правило про скиллы, чистка контекста.
- Следующий шаг: обсудить и утвердить правило про скиллы и анти-слоп, затем реализовать.

## Session state 2026-12-17: GitHub migration

- Local remote `origin` is GitHub only; AGENTS remote line updated locally (pre-existing dirty AGENTS changes left uncommitted).

## Session state 2026-12-20

- Сделано: удалены устаревшие правила MCP и глубины субагентов, сжаты contract.md и capabilities.md, уточнена MCP-политика, добавлено правило сжатия проектного AGENTS.md, удалён лишний контакт из README; команды вынесены в генерируемые commands/, сокращены описания скиллов, добавлены правила экономии вывода shell, батчинга вызовов, выбора Python или Node.js для скриптов и стабильности prompt cache; добавлены команда /close и описания команд для TUI; шаблоны команд возвращены в текст AGENTS.generated.md и глобального AGENTS.md при сохранении генерации commands/.
- Проверено: make build, make check, make lint, make test (50 тестов), make status; артефакт, цель и команды синхронизированы; репозиторий переименован в agent-improver, изменения отправлены в origin/main.
- Осталось: нет.
- Следующий шаг: нет.

## Session state 2026-12-30: сжатие и чистка

- Сделано: contract.md и capabilities.md сжаты до 12163 байт в AGENTS.generated.md, VERSION 1.2.0 и CHANGELOG обновлены, глобальный AGENTS.md синхронизирован; удалены opencode-config/scripts/opencode, models-network.py и __pycache__, /root/.local/bin/opencode переключён на /root/.opencode/bin/opencode, процесс models-network.py остановлен, OPENCODE_MODELS_URL удалён из service.json с сохранением mode 0600; скилл opencode-maintenance перенесён в проектный .opencode/skills и обновлён под OpenCode 2.7.0, все 9 MCP отключены, раздел шлюза удалён; удалены старые analysis-заметки, пять старых AGENTS.md.bak.* и cli.json.bak-20261201-162242.
- Проверено: make build, make check, make lint, make test; sync --check и cmp для /root/.config/opencode/AGENTS.md; config-check.sh (all checks passed); opencode --version v2.7.0 без OPENCODE_MODELS_URL.
- Осталось: правило анти ИИ-слоп сайты, нужен текст от пользователя.
- Следующий шаг: получить и согласовать правило, затем внести его в контракт.
