# Плагины OpenCode: обзор на 2026-12-15

Состояние хоста: OpenCode v2.5.1, Node.js 26.15.0, провайдеры agentrouter-anthropic, agentrouter-org, danyai, kodikrouter, manulai, yukino; в `plugins` подключены только локальные `no-worktree` и `folder-title`.

## Oh My OpenCode / OmO

- Репозиторий `code-yeongyu/oh-my-opencode` переименован в `code-yeongyu/oh-my-openagent`. Около 71.5k звёзд, лицензия SUL-1.0, версия 5.1.120 на 2026-12-15.
- OmO 5.x это уже не плагин OpenCode, а отдельный CLI `omo` на движке senpi (форк pi). Установка: `curl -fsSL https://get.omo.dev/install.sh | bash` или `npm i -g omo-ai`; нужен Node 24+.
- `omo setup` переносит из OpenCode ключи провайдеров, кастомные провайдеры, MCP, глобальные скиллы и выбор моделей в `~/.omo/`, не меняя файлы OpenCode. Старый плагин OpenCode это издание 4.19.x или 5.x beta; оба можно держать рядом.
- Ограничения переноса: MCP с `{file:...}` отклоняется, у текущего context7 как раз `{file:/root/.config/opencode/context7.key}`; локальные скиллы под инструменты OpenCode могут не работать в senpi без адаптации.
- В OmO есть ultrawork/mass ulw, графовая оркестрация, Kibitzer память в git-репозитории markdown, микширование моделей и подписок, свои скиллы и конфиг `~/.omo/omo.jsonc`.

## oh-my-opencode-slim

- `alvinunreal/oh-my-opencode-slim`: MIT, около 10.5k звёзд, актуальный плагин именно для OpenCode.
- Требует OpenCode 2.4.3+, текущий 2.5.1 подходит. Установка: `npx oh-my-opencode-slim@latest install --dry-run`, без dry-run ставит в `opencode.json` и создаёт `oh-my-opencode-slim.json`.
- Оркестратор плюс специалисты Explorer, Oracle, Council, Designer, Fixer, опциональный Observer; фоновые задачи, marketplace агентов, встроенные скиллы. Умеет подменять нативных `general`/`explore` через `replaceBuiltinSubagents`.
- Пресеты по умолчанию OpenAI и OpenCode Go; под текущие кастомные провайдеры нужна ручная настройка моделей. Тяжёлая многoагентная нагрузка и расход токенов.

## Другие заметные плагины

- `@tarquinen/opencode-dcp`: около 4.6k звёзд, dynamic context pruning для OpenCode V2, установка `opencode plugin add @tarquinen/opencode-dcp@latest`. Сжатие контекста, дедупликация, очистка ошибок. Разработка замедлилась, автор рекомендует `sleev` как локальный прокси-преемник.
- `NoeFabris/opencode-antigravity-auth`: около 11.2k звёзд, неофициальный OAuth к Google Antigravity, OpenCode 2.1.2+, Node 20+. В README прямое предупреждение, что Google может ограничивать аккаунты сторонних клиентов; учётные данные хранятся в `antigravity-accounts.json`.
- `tickernelz/opencode-mem`: около 1.9k звёзд, локальная векторная память на Turso/libSQL, OpenCode V2 через `plugins: ["opencode-mem@3"]`. Локальные эмбеддинги занимают 0.5-2 ГБ RAM и кэш модели 1-2 ГБ, для телефона тяжело.
- `supermemoryai/opencode-supermemory`: около 1.7k звёзд, облачная память Supermemory, OpenCode 2 через `plugins: ["opencode-supermemory"]`; нужен аккаунт и API key или OAuth, данные уходят в облако.
- `slkiser/opencode-quota`: около 1.2k звёзд, v6 для OpenCode 2.x, Node 22.13+, показывает лимиты и расход по провайдерам, поддерживает кастомные провайдеры через локальные оценки.
- `mohak34/opencode-notifier`: около 871 звезды, уведомления и звуки; в OpenCode 2 уже есть встроенный notification plugin, нужно отключать `-opencode.notifications` в `cli.json`; на headless-телефоне звук и попапы малополезны.
- `shekohex/opencode-pty`: около 618 звёзд, интерактивные PTY-сессии, для V2 грузится через `opencode-pty/v2`.
- `ZaxbyHub/opencode-swarm`: около 560 звёзд, многoагентный architect/swarm для OpenCode 1.x и 2.x, Node 22.13+ или Bun 1.3.13+, тяжёлая оркестрация.
- `prevalentWare/opencode-goal-plugin`: около 534 звёзд, но в OpenCode 2.2.1+ уже есть нативный `/goal`, плагин нужен только ради дополнительных бюджетов и истории.
- `numman-ali/opencode-openai-codex-auth`: около 2.2k звёзд, но последний релиз v4.4.0 от января 2026 и открытый issue #132 о том, что v1-плагин не загружается в OpenCode 2; для 2.5.1 не подходит.
- `kdcokenny/opencode-worktree` (719) и `kdcokenny/opencode-workspace` (585) помечены как retired, только OpenCode V1, порт на V2 не планируется.
- `different-ai/opencode-browser` (623) использует V1-ключ `plugin` и CDP; для текущего V2 совместимость не заявлена, а браузерные задачи уже закрываются Playwright и browser MCP.
- `different-ai/opencode-scheduler` (523) опирается на launchd/systemd; в proot без systemd не подходит.
- `marco-jardim/opencode-model-router` (176) поддерживает V2, но добавляет 3.2-6.4 тыс. символов в системный промпт каждого сообщения и жёстко навязывает протокол делегирования.

## Установленное состояние на 2026-12-15

- Установлен oh-my-opencode-slim 3.0.9 через `npm exec ... oh-my-opencode-slim install --no-tui`.
- Дополнительно установлен `@tarquinen/opencode-dcp@latest` (3.2.2) через `opencode plugin add @tarquinen/opencode-dcp@latest`; добавлен в `plugins`, при первом запуске создан `~/.config/opencode/dcp.jsonc` со схемой.
- В `opencode.json` в `plugins` добавлен `oh-my-opencode-slim`; создан `~/.config/opencode/oh-my-opencode-slim.json`.
- Активный пресет `opencode-go` настроен по выбору пользователя: orchestrator `openai/gpt-6.3-astra#low`, oracle `openai/gpt-6.3-astra#high`, explorer `opencode-go/deepseek-v4.1-flash#high`, designer `opencode-go/gpt-6-luna`, fixer `openai/gpt-6.3-astra#medium`. Observer удалён из пресета и отключён, Council не настраивался.
- Проверки: `opencode plugin list` показывает oh-my-opencode-slim 3.0.9 и opencode-dcp 3.2.2; `oh-my-opencode-slim doctor` подтверждает активный пресет; `config-check.sh` вернул `all checks passed`; пять агентов orchestrator, oracle, explorer, designer, fixer ответили OK на тестовый запрос. Модели `openai/gpt-6.3-astra#low`, `#high`, `#medium` и `opencode-go/gpt-6-luna`, `opencode-go/deepseek-v4.1-flash#high` проверены отдельно. Плагин добавил 11 встроенных скиллов, они не лежат в каталоге skills.
- Backup исходных `opencode.json` и `cli.json`: `/tmp/opencode/backup-oh-my-opencode-slim-20261215-083952/`; установщик также оставил `opencode.json.bak` в конфиге.
- Ранее модели `openai/*` упирались в лимит ChatGPT subscription sharing, `agentrouter-org/gpt-6.1-sol` вернул ошибку авторизации, `agentrouter-anthropic/claude-opus-5` ушёл в retry/timeout; на момент финальной проверки `openai/gpt-6.3-astra` работает.

## Вывод для хоста

- Ставить OmO Native или тяжёлые мультиагентные плагины на телефон с 8 ГБ RAM и текущей нагрузкой нежелательно: много фоновых агентов, памяти и токенов.
- Начать безопаснее с одного небольшого плагина после backup `/root/.config/opencode`, с закреплённой версией и проверкой `opencode plugin list` и логов.
- Неофициальные OAuth-плагины несут риск ограничения аккаунтов и хранят токены; облачную память не использовать для чувствительных репозиториев.
