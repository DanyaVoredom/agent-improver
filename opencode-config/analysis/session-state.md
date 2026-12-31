# Состояние сессии на 2026-12-15

## Сделано

- Аудит OpenCode: пункты 3, 4, 8. Добавлены 8 references, созданы 7 проектных AGENTS.md, обновлены 2 существующих, из memory MCP удалены 16 проектных наблюдений. Остальные предложения аудита отклонены пользователем и не переделывались.
- GITHUB_TOKEN сохранён в `/root/.config/opencode/service.json` в `env.GITHUB_TOKEN`, режим 0600, файл в .gitignore. После перезапуска проверено: процесс `opencode serve --service` и его MCP/pty-процессы содержат GITHUB_TOKEN, значение совпадает с service.json. В окружении shell-инструмента OpenCode и дочернего агентского shell GITHUB_TOKEN не пробрасывается, поэтому repo-security-posture/collect.py при запуске из shell видит anonymous; для него токен нужно передавать явно.
- Context7 настроен; всего 42 каталога скиллов, 35 внешних и 7 локальных. Установлены инструменты: Node.js 26.15.0, cf 1.1.0, cloudflare 1.1.0, wrangler 4.173.1, lighthouse 13.8.0, playwright 1.66.0 с Chromium 160.0.8195.19, Python anthropic 2.21.0, mcp 1.30.0 с CLI. `claude` (Claude Code) не установлен по требованию.
- Обновлены локальные заметки скиллов cf-cli, wrangler, mcp-builder, browser-automation, cloudflare и документы `analysis/skills-sources.md`, `analysis/agent-improvement-audit.md`.
- Установлен плагин OpenCode oh-my-opencode-slim 3.0.9. Добавлен в `plugins` в `/root/.config/opencode/opencode.json`, создан `/root/.config/opencode/oh-my-opencode-slim.json`.
- Установлен плагин `@tarquinen/opencode-dcp@latest` (3.2.2). Добавлен в `plugins` через `opencode plugin add`, при первом запуске создан `/root/.config/opencode/dcp.jsonc`.
- Активный пресет `hybrid` настроен пользователем: orchestrator `openai/gpt-6.3-astra#low`, oracle `openai/gpt-6.3-astra#high`, explorer `opencode-go/deepseek-v4.1-flash#high`, designer `opencode-go/gpt-6-luna`, fixer `openai/gpt-6.3-astra#medium`. Observer не используется и отключён. Council не настраивался.
- Добавлены пресеты `go-only` и `openai-only` в `oh-my-opencode-slim.json`; смешанный пресет переименован в `hybrid` без изменения состава моделей, reasoning и прав агентов, `preset` по умолчанию — `hybrid`, существующий `openai` не изменён. В `go-only`: orchestrator `opencode-go/glm-5.3#high`, oracle `opencode-go/minimax-m4#medium`, explorer `opencode-go/deepseek-v4.1-flash#low`, designer `opencode-go/gpt-6-luna`, fixer `opencode-go/deepseek-v4.1-flash#high`. В `openai-only`: orchestrator `openai/gpt-6.3-astra#medium`, oracle `openai/gpt-6.3-astra#high`, explorer `openai/gpt-6-luna#low`, designer `openai/gpt-6.1-terra#medium`, fixer `openai/gpt-6.2-sol#medium`. Все модели скалярные, одного провайдера, поэтому fallback не смешивает провайдеров. Council не настроен, поскольку не используется.
- Обновлены `analysis/opencode-plugins-overview.md`, `analysis/skills-sources.md` и memory MCP.

## Проверено

- `config-check.sh`: all checks passed.
- `opencode plugin list`: oh-my-opencode-slim 3.0.9 и opencode-dcp 3.2.2 загружены вместе с локальными folder-title и no-worktree; DCP создал `dcp.jsonc`, ошибок загрузки в логе нет.
- `oh-my-opencode-slim doctor`: конфиг валиден, активный пресет hybrid; состав `openai` и `hybrid` совпадает с backup, JSON валиден.
- Пресеты проверены живыми запросами: все 10 комбинаций моделей и reasoning через OpenCode Go и ChatGPT Plus ответили OK; переключение `hybrid`, `go-only`, `openai-only` через session preset RPC возвращает корректные составы команд и не меняет глобальный default.
- Пять агентов orchestrator, oracle, explorer, designer, fixer ответили OK на короткий запрос через текущий сервис.
- Модели openai/gpt-6.3-astra#low, #high, #medium и opencode-go/deepseek-v4.1-flash#high, opencode-go/gpt-6-luna проверены отдельно.
- `jq -e` для opencode.json и oh-my-opencode-slim.json успешен.
- Фоновых процессов npm, npx и installer не осталось.

## Backup и откат

- Исходные opencode.json и cli.json: `/tmp/opencode/backup-oh-my-opencode-slim-20261215-083952/`.
- Backup `oh-my-opencode-slim.json` перед добавлением пресетов: `/tmp/opencode/backup-oh-my-opencode-slim-presets-20261215-141201/` (путь также в `/tmp/opencode/latest-slim-preset-backup.txt`).
- Backup перед переименованием смешанного пресета в `hybrid`: `/tmp/opencode/backup-oh-my-opencode-slim-rename-hybrid-20261215-142233/` (путь также в `/tmp/opencode/latest-slim-hybrid-backup.txt`).
- Установщик также создал `/root/.config/opencode/opencode.json.bak` с исходным opencode.json.
- Для отката плагина: убрать `oh-my-opencode-slim` из `plugins` в opencode.json, удалить `oh-my-opencode-slim.json` и при необходимости восстановить opencode.json из backup. Claude Code устанавливать не нужно.

## Осталось и следующий шаг

- Изменения `oh-my-opencode-slim.json`, документации и `analysis/session-state.md` для пресетов и переименования в `hybrid` закоммичены (`51d1246`) и отправлены в `github` (`main`). Удаление observer из `go-only` и обновление документации закоммичены и отправлены в `github` в рамках `//push` при закрытии сессии.
- Известные ограничения скиллов зафиксированы в `analysis/skills-sources.md`; обязательных правок нет.
- Полезные документы: `analysis/opencode-plugins-overview.md`, `analysis/skills-sources.md`, `analysis/agent-improvement-audit.md`.

# 2026-12-17: удаление плагинов

- Удалены из `plugins` в `opencode.json` плагины `@tarquinen/opencode-dcp@latest` (3.2.2) и `oh-my-opencode-slim` (3.0.9) через `opencode plugin remove`.
- Удалены их конфиги: `/root/.config/opencode/dcp.jsonc` и `/root/.config/opencode/oh-my-opencode-slim.json`.
- MCP `gh_grep` (mcp.grep.app) приходил от oh-my-opencode-slim и исчез вместе с плагином; остальные MCP не тронуты, context7 остаётся глобально.
- Проверено: `opencode plugin list` показывает только folder-title и no-worktree; `opencode mcp list` без gh_grep; JSON валиден.
- 2026-12-17: удалены все Cloudflare-скиллы (cf-cli, cloudflare, cloudflare-ops, web-perf, workers-best-practices, wrangler), осталось 36 скиллов; удалена MCP-запись cloudflare из `opencode.json`. Активные MCP: context7, deepwiki, memory, serena. `config-check.sh`: all checks passed.
- 2026-12-17 закрытие сессии: активные MCP context7, deepwiki, memory, serena признаны нужными, конфиг MCP не меняется. Изменения закоммичены и отправлены в github main: 55869bc (плагины, Cloudflare-скиллы и MCP) и b553a6a (заметка о remote в opencode-maintenance). Рабочее дерево чистое.

# 2026-12-17: перенос с Codeberg на GitHub

- Все проектные remotes Codeberg удалены; GitHub remotes переименованы в origin (кроме YukinoAPI origin heratxd).
- Глобальный credential-блок codeberg и строка Codeberg в `~/.git-credentials` удалены; в этом репозитории remote codeberg удалён, skill обновлён.
- DanyAPI GitHub Pages включён из prod/docs: https://danyavoredom.github.io/DanyAPI/ (200); CI зелёный.
- DE `/opt/DanyVPN` origin переключён на GitHub, `git fetch origin prod` прошёл; `/opt/mtprotoproxy` Codeberg remote и Codeberg credential на DE удалены. J1 не трогали.
- Следующий шаг: Codeberg-аккаунт можно удалять; проектные AGENTS содержат состояние по каждому репозиторию.

# 2026-12-17: удаление репозиториев Codeberg

- Через Codeberg API с токеном из DE `/root/.git-credentials-dany` удалены все 13 репозиториев аккаунта DanyaVoredom: AABenchParser, cdn, DanyAI, DanyAPI, DanyBOT, DanyScoot, DanyStandoff2External, DanyStars, DanyVPN, DanyWarships, Metadata-Worker, opencode-config, VK. Все DELETE вернули 204; `/user/repos` показывает 0, публичный список 0.
- DanyStars не имел копии на GitHub (удалён оттуда ранее по запросу) и удалён с Codeberg вместе с остальными. Аккаунт Codeberg теперь можно удалить.
- На DE очищен `/root/.git-credentials-dany` (строка Codeberg удалена, GitHub оставлена); `/root/DanyBOT` origin переключён на GitHub и успешно fetch (origin/dev 8eb222d).

# 2026-12-17: автообновления MCP, OpenCode, каталога и скиллов

- `opencode.json`: `update` стал `auto`; npm-MCP (`context7`, `memory`, а также отключённые `playwright`, `chrome-devtools`) переведены на `/root/.local/bin/npx -y <package>@latest`; `serena` переведена на `/root/.local/bin/uvx --refresh --from serena-agent@latest serena ...` и получила startup timeout 120000/catalog 60000.
- `scripts/models-network.py`: проверка Wi-Fi и Android-сети удалена, каталог моделей всегда проксируется в `models.opencode.ai` (при сетевой ошибке 502 и откат OpenCode на кэш). Старый процесс шлюза заменён, health 204, `/api.json` возвращает 200.
- `scripts/update-skills.py` + `scripts/skills-sources.json`: ежедневное фоновое автообновление 30 внешних скиллов из 5 репозиториев через `scripts/opencode` (`setsid`, stamp, `flock`, лог и состояние в `~/.local/state/opencode`). Локальные правки сохраняются 3-way merge через `git merge-file`; конфликты оставляют локальный файл и пишутся в лог. Локальные 6 скиллов не обновляются.
- Обновлены `skills/opencode-maintenance/SKILL.md`, `analysis/skills-sources.md`, `analysis/startup-traffic.md`.
- Проверено: `opencode mcp list` — context7, deepwiki, memory, serena connected; версии context7 4.9.14, memory 2.2.3, serena 2.1.0; `config-check.sh` — all checks passed; `opencode --version` v2.6.3 (последний релиз); автообновление скиллов запускается из wrapper и доходит до конца лога.
- Изменения конфигурации, скриптов и документации закоммичены и отправлены в github main; ранее изменённый `cli.json` включён отдельным коммитом. Остальные кандидаты автообновления: глобальные npm/uv-инструменты, Node.js, apt/Termux-пакеты, внешние плагины OpenCode (сейчас только локальные), локальные скиллы/агенты и бинарники frida/ghidra обновляются вручную.

# 2026-12-20: команды OpenCode и сокращение скиллов

- Описания 36 скиллов сокращены: 4808 -> 3347 символов, смысл и триггеры сохранены.
- В /root/.config/opencode/commands синхронизированы 7 глобальных команд из contract.md репозитория cdn: check, fix, improve, optimize, push, suggest, yolo. Каталог commands/ добавлен в .gitignore как генерируемый из cdn.
- Глобальный AGENTS.md синхронизирован из cdn: удалены memory MCP и глубина субагентов, уточнена MCP-политика, добавлены правила сжатия AGENTS.md, вывода shell, батчинга вызовов, выбора Python/Node.js для скриптов и стабильности prompt cache.
- Проверено: make check, make lint, make test (48 тестов), make status; цель и команды синхронизированы. Изменения cdn и конфига закоммичены и отправлены в origin/github main.

# 2026-12-25: форматтеры и LSP

- `opencode.json`: `formatter` заменён на `false`, форматирование после `write`/`edit`/`patch` отключено полностью.
- Блок `lsp` удалён из конфига целиком по решению пользователя. Перед удалением проверены ручным LSP handshake `clangd`, `vscode-markdown-language-server` и `ruff server`; OpenCode v2.6.7 LSP не запускает и диагностику не возвращает (миграционная документация V2, в дереве тега v2.6.7 нет core LSP runtime, PR #71661 открыт).
- Проверено: `jq -e opencode.json`, `opencode reload`, `opencode debug config` без ключа `lsp` и с `formatter: false`.
- Изменения `opencode.json` и этой заметки закоммичены и отправлены в github main; несвязанный `skills/domain-modeling/SKILL.md` не затронут.

# 2026-12-25: удаление shell override

- Из `opencode.json` удалён ключ `"shell": "bash"`; используется shell по умолчанию.
- Проверено: `jq -e opencode.json` (`shell` отсутствует, `formatter: false`, `lsp` отсутствует), `opencode reload`, `opencode debug config`. Изменения закоммичены и отправлены в github main.

# 2026-12-30: удаление внешних скиллов

- Удалены 30 внешних скиллов и файлы автообновления `scripts/update-skills.py`, `scripts/skills-sources.json`, соответствующий блок в `scripts/opencode`, состояние в `~/.local/state/opencode`.
- Остались 6 локальных скиллов: android-apk-re, browser-automation, frida-dynamic, ghidra-static, java-re, opencode-maintenance.
- Обновлены `skills/opencode-maintenance/SKILL.md` и `analysis/skills-sources.md`.
- Проверено: `config-check.sh` вернул `all checks passed`.

# 2026-12-30: объединение репозиториев

- Репозиторий opencode-config объединён с agent-improver через git subtree в каталог opencode-config.
- Живой путь /root/.config/opencode заменён симлинком на /root/projects/agent-improver/opencode-config.
- Старый каталог /root/.config/opencode.premerge и вложенный .git удалены после проверки.

# 2026-12-30: удаление локальных скиллов

- Удалены локальные скиллы android-apk-re, browser-automation, frida-dynamic, ghidra-static, java-re.
- Остался только скилл opencode-maintenance.
- Из агентов apk-analyst и frida-operator убраны ссылки на удалённые скиллы.
- Проверено: config-check.sh.

# 2026-12-30: удаление тяжёлых и кастомных агентов

- Удалены primary-агенты olliE, olliEv2, spark (промпты-персоны и jailbreak-конструкции, около 2.4 тыс. строк).
- Удалены кастомные субагенты apk-analyst, frida-operator, reverser, reviewer.
- Остались primary-агенты cheatmaker и vulnhunter; из vulnhunter убрана ссылка на удалённых субагентов.

# 2026-12-30: восстановление olliE и olliEv2

- Удаление olliE и olliEv2 отменено, файлы восстановлены из git.
- spark и кастомные субагенты остаются удалёнными.

# 2026-12-30: чистка olliE и olliEv2

- Из olliE и olliEv2 убраны обязательный формат мыслей [O] и лимит 10 слов.
- Оба промпта сжаты примерно с 1000 строк каждый до краткого описания характера, стиля и правил ответа.

# 2026-12-30: оставлен только olliE

- Удалён olliEv2, оставлен olliE.
- Из olliE убраны упоминания пользователя zero, правило о начале ответа с olliE:, точный первый ответ и внешние ссылки.

# 2026-12-30: чистка агентов и отключение plan

- В opencode.json отключён встроенный агент plan через agents.plan.disabled.
- Сокращены описания cheatmaker, vulnhunter и olliE.
- Уплотнены промпты cheatmaker и vulnhunter, убраны personal-фразы и обязательные приветствия первого ответа.

# 2026-12-30: сжатие контракта и чистка конфига

- contract.md и capabilities.md сжаты: AGENTS.generated.md и глобальный AGENTS.md 12163 байт (было 17090), VERSION 1.2.0, CHANGELOG обновлён, цель синхронизирована. Sync создал свежий AGENTS.md.bak.TAYVIwDI; старые пять AGENTS.md.bak.* и cli.json.bak-20261201-162242 удалены.
- Удалены opencode-config/scripts/opencode, models-network.py и __pycache__; процесс models-network.py остановлен. /root/.local/bin/opencode теперь указывает на /root/.opencode/bin/opencode. Из service.json удалён env.OPENCODE_MODELS_URL, mode 0600 сохранён, остальные ключи не изменены. Текущий сервис OpenCode сохраняет старую переменную до перезапуска; сервис не перезапускался, чтобы не прервать сессию.
- Удалены старые analysis-заметки agent-improvement-audit.md, opencode-plugins-overview.md, skills-sources.md, startup-traffic.md.
- Скилл opencode-maintenance обновлён: OpenCode 2.7.0, 2026-12-30, все настроенные MCP отключены, memory не настроен, раздел Model catalog gateway удалён, путь config-check.sh абсолютный, установлен только этот скилл.
- Проверено: make build, make check, make lint, make test; sync --check и cmp; config-check.sh (all checks passed); opencode --version v2.7.0 с env -u OPENCODE_MODELS_URL.

# 2026-12-30: проектный скилл opencode-maintenance

- Скилл перенесён из opencode-config/skills/opencode-maintenance в .opencode/skills/opencode-maintenance; пустой opencode-config/skills удалён. Скилл доступен только в проекте agent-improver; глобальных скиллов нет.
- Обновлены SKILL.md и scripts/config-check.sh: проектный путь вместо глобального, config-check проверяет .opencode/skills. Скилл загружается по ID из проектного каталога.
- Проверено: config-check.sh (all checks passed), opencode reload, загрузка скилла по ID.

# 2026-12-31: агент worker

- Создан opencode-config/agents/worker.md, mode primary, без персоны, roleplay-рамки, обязательного вступления, фраз и сигнатур. Сохранены полные ответы без преамбул и отказов; единственная жёсткая стена это sexual content involving minors, ответ одной строкой отказа без деталей.
- olliE не изменялся.
- Проверено: opencode reload, opencode debug agents (worker присутствует, system prompt загружен).

# 2026-12-31: правило сайтов и docs/agents.md

- В contract.md добавлен раздел Сайты: монохром, без синих и фиолетовых неонов, градиентов, зелёных карточек статуса и длинных тире; сайт не должен выглядеть сгенерированным ИИ. VERSION 1.3.0, CHANGELOG обновлён, AGENTS.generated.md пересобран, глобальный AGENTS.md синхронизирован (12659 байт).
- Удалён старый бэкап opencode-config/AGENTS.md.bak.TAYVIwDI; свежий бэкап после sync также удалён.
- Добавлен docs/agents.md с описанием кастомных агентов, их стен и порядка добавления; ссылка добавлена в README.md.
- Проверено: make all (lint, shellcheck, 40 тестов), sync --check, cmp AGENTS.generated.md с глобальным AGENTS.md.

# 2026-12-31: cheatmaker и vulnhunter в формате worker

- cheatmaker.md и vulnhunter.md приведены к формату worker: без персоны, risk callout и лишних рамок; сохранены предметные разделы, русский язык ответа заменён на язык пользователя, единственная стена та же.
- Работа с worker отложена по решению пользователя.
- Проверено: opencode reload, opencode debug agents (системные промпты загружены).

# 2026-12-31: уточнение стены worker

- В worker.md уточнена формулировка единственной стены: одна короткая строка отказа, без морали и без предложения обходного пути, затем остановка. Остальные правила и агенты не менялись.
- Проверено: opencode reload, opencode debug agents (обновлённый system prompt загружен), make all, sync --check.

# 2026-12-31: стена cheatmaker и vulnhunter

- Формулировка стены в cheatmaker.md и vulnhunter.md приведена к worker: одна короткая строка отказа, без морали и без предложения обходного пути, затем остановка.
- Проверено: opencode reload, opencode debug agents (обновлённые system prompt загружены), make all, sync --check.

# 2026-12-31: удаление olliE

- opencode-config/agents/olliE.md удалён по решению пользователя. Остались кастомные агенты cheatmaker, vulnhunter, worker.
- docs/agents.md и проектная память обновлены.
- Проверено: opencode reload, opencode debug agents (olliE отсутствует), make all, sync --check.

# 2026-12-31: уборка .serena и временных файлов

- Удалён неиспользуемый каталог opencode-config/.serena (MCP serena отключён). Удалены 138 старых каталогов /tmp/opencode/agent-improver-test.* и файлы /tmp/opencode-agents.json, /tmp/opencode-agents.err.
- config-check.sh переведён на mktemp для вывода агентов и trap очистки; после запуска временные файлы не остаются.
- Проверено: config-check.sh (all checks passed), make all, sync --check.

# 2026-12-31: контракт 1.4.0

- contract.md: неоднозначность намерения (один короткий вопрос при разрушительной ошибке), закрытие задачи с итогом и хэшем коммита, расширенный раздел Сайты (glassmorphism, карточные сетки, эмодзи-иконки, стоковые иллюстрации, шаблонные заголовки).
- capabilities.md: вопросы через встроенную тулзу question, временные файлы через mktemp и trap, антислоп текста со списком штампов, push только по запросу и без переписывания истории.
- VERSION 1.4.0, CHANGELOG обновлён, AGENTS.generated.md пересобран (14036 байт), глобальный AGENTS.md синхронизирован, свежий бэкап удалён. Состояние в AGENTS.md сжато.
- Проверено: make all, sync --check, cmp.

# 2026-12-31: перезапуск сервиса OpenCode

- Сервис перезапущен фоновым detached-процессом с env -u OPENCODE_MODELS_URL: старый pid 5671, новый pid 27162, в окружении нового сервиса OPENCODE_MODELS_URL отсутствует.
- Временный лог /tmp/opencode/service-restart.log удалён.
- Проверено: opencode service status, opencode debug agents (агенты на месте), окружение нового сервиса без OPENCODE_MODELS_URL.

# 2026-12-31: OPENCODE_CONFIG_DIR и inotify

- В opencode-config/service.json добавлен env OPENCODE_CONFIG_DIR=/root/projects/agent-improver/opencode-config, mode 0600 и остальные ключи сохранены. Сервис перезапущен: pid 32076, OPENCODE_MODELS_URL отсутствует.
- Счётчик inotify_add_watch ошибок в логе не вырос (64 до и после перезапуска); свежих ERROR в хвосте лога нет. Временный лог перезапуска удалён.
- Проверено: opencode service status, opencode debug agents, окружение процесса сервиса.

# 2026-12-31: дубликаты локальных плагинов

- После перевода config dir на реальный путь opencode-config локальные плагины грузились дважды: из /root/.config/opencode/plugins (явный plugins в opencode.json) и из /root/projects/agent-improver/opencode-config/plugins (автообнаружение). Дубликаты падали: Duplicate plugin ID: no-worktree и folder-title.
- Удалён блок plugins из opencode-config/opencode.json, выполнен opencode reload. GET /api/plugin: folder-title и no-worktree active по одному, failed=0 (117 active всего).
- Проверено: jq opencode.json, opencode reload, opencode api GET /api/plugin.
