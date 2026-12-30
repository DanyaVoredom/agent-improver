# Аудит улучшения AI-агента

Исходный срез на 2026-12-15 до изменений, OpenCode v2.5.1. Зафиксированы находки и следующий шаг; статус выполнения пунктов 3, 4, 8 ниже.

## Приоритет 1

- Модели не закреплены. В `opencode.json` нет корневого `model`, `default_agent` и моделей у агентов. Сессия и агенты используют модель по умолчанию из каталога, выбор живёт только в сессии. Задать корневой `model` и отдельные модели для `explore`, `reviewer`, `title`, `summary`, `compaction` под скорость и стоимость.
- Нет глобальных команд. Каталог `/root/.config/opencode/commands` отсутствует, поэтому `//check`, `//fix`, `//improve`, `//optimize`, `//yolo`, `//push`, `//suggest` из `AGENTS.md` не являются slash-командами. Создать шаблоны с `$ARGUMENTS`, агентом и моделью.
- Неполные ссылки на проекты. В `references` нет `AgentEvo`, `DanyFT`, `DanyScoot`, `DanyStandoff2External`, `DanyTanksBlitzExternal`, `DanyWarships`, `alfa-abuse`, `ollietube`. У `AgentEvo`, `DanyFT`, `DanyStandoff2External`, `DanyTanksBlitzExternal` уже есть `AGENTS.md`.
- Нет проектной памяти у 7 репозиториев: `AABenchParser`, `DanyBOT`, `DanyScoot`, `DanyWarships`, `Metadata-Worker`, `alfa-abuse`, `ollietube`. Нужны проектные `AGENTS.md` с проверенными фактами.
- Memory MCP содержит 14 сущностей и 11 связей; в узлах есть проектные сведения вопреки правилу 2026-12-07. Перенести проектное в проектные `AGENTS.md`, оставить в памяти только глобальные сведения о среде и инструментах. Добавлены факты о скиллах, Context7 и отсутствующих инструментах.
- `websearch: false`. Для актуального поиска вне документации библиотек нужен ключ одного из провайдеров (`exa`, `firecrawl`, `parallel`, `tavily`, `tinyfish`) и включение `websearch` в конфиге.

## Приоритет 2

- `experimental.todo: false`: нет инструмента `todowrite` для длинных многошаговых задач. Включение даёт трекинг плана внутри сессии.
- `snapshots: false`: нет штатного `/undo` по файлам. Включение повышает безопасность правок, но увеличивает расход диска; свободно около 122 ГБ.
- `permissions` разрешает всё. Для защиты секретов и необратимых действий можно добавить точечные правила `ask`/`deny` на чтение `*.key`, `git push --force*`, удаление вне рабочих каталогов.
- `repo-security-posture` требует `GITHUB_TOKEN`; `gh` авторизован, но переменная не задана. Настроить токен через окружение или `gh auth token` без записи в репозиторий.
- Нет глобальных `cf`, `wrangler`, `lighthouse`, `playwright`, `claude`, пакетов Python `anthropic` и `mcp`. Установка нужна только под конкретные задачи; на телефоне учитывать нехватку RAM.
- Java, Kotlin, C#, Dart, XML formatter/LSP отключены, их бинарники отсутствуют. Активные форматтеры и LSP (`prettier`, `ruff`, `pyright`, `typescript`, `bash`, `json`, `css`, `html`, `yaml`) на месте.
- `opencode.db` занимает около 131 МБ и 18 МБ WAL, каталог данных около 430 МБ. При замедлении можно почистить старые сессии и `tool-output`; на диске запас есть.
- В `opencode.json` есть большой набор провайдеров и моделей, включая локальные `danyai`. Если они не используются, скрытие лишних моделей уменьшит шум в `/models`.

## Telegram/TUI

- Уведомления и звук в `cli.json` выключены. Для длинных фоновых задач можно включить `attention.notifications`, но на Android/Termux зависит от клиента.
- Плагины `folder-title` и `no-worktree` рабочие. Полезен плагин-гард для опасных shell-команд или проверки секретов перед коммитом.

## Выполнено 2026-12-15 (пункты 3, 4, 8)

- references: добавлены `agent-evo`, `danyft`, `danyscoot`, `danystandoff2`, `danytanksblitz`, `danywarships`, `alfa-abuse`, `ollietube`; всего 23 записи, JSON проверен.
- Проектная память: созданы AGENTS.md в AABenchParser, DanyBOT, DanyScoot, DanyWarships, Metadata-Worker, alfa-abuse, ollietube; факты перенесены также в DanyStandoff2External и cdn.
- Memory MCP: удалены 16 проектных наблюдений из Samsung SM-A175F, Debian proot agent environment и Android RE tooling; добавлено глобальное наблюдение о GITHUB_TOKEN. Осталось 14 сущностей и 11 связей.
- GITHUB_TOKEN: сохранён в `/root/.config/opencode/service.json` (`env.GITHUB_TOKEN`, режим 0600, файл в .gitignore), источник — авторизованный gh DanyaVoredom. `collect.py` проверен на DanyaVoredom/DanyWarships: auth=token, приватные настройки читаются; branch_protection/branch_rules вернули 403 из-за плана GitHub для приватного репозитория. Текущий фоновый сервис подхватит env после перезапуска; сервис не перезапускался, чтобы не прервать сессию.
- Инструменты: установлены Node.js 26.15.0, cf 1.1.0, wrangler 4.173.1, lighthouse 13.8.0, playwright 1.66.0 с Chromium 160.0.8195.19, Python anthropic 2.21.0 и mcp 1.30.0 с CLI. `claude` не установлен по требованию; он нужен только опциональному циклу `claude -p` в skill-creator. cf и wrangler не авторизованы.
- Проверки: `config-check.sh` — all checks passed; `jq -e opencode.json`; наличие всех 8 references и 9 AGENTS.md; memory graph без оставшихся проектных наблюдений; cf cli search, wrangler whoami, lighthouse smoke, playwright screenshot и stdio MCP ping/pong успешны.
- Не сделано: коммит и push изменений (не запрашивались).
