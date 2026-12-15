# Состояние сессии на 2026-12-15

## Сделано

- Аудит OpenCode: пункты 3, 4, 8. Добавлены 8 references, созданы 7 проектных AGENTS.md, обновлены 2 существующих, из memory MCP удалены 16 проектных наблюдений. Остальные предложения аудита отклонены пользователем и не переделывались.
- GITHUB_TOKEN сохранён в `/root/.config/opencode/service.json` в `env.GITHUB_TOKEN`, режим 0600, файл в .gitignore. После перезапуска проверено: процесс `opencode serve --service` и его MCP/pty-процессы содержат GITHUB_TOKEN, значение совпадает с service.json. В окружении shell-инструмента OpenCode и дочернего агентского shell GITHUB_TOKEN не пробрасывается, поэтому repo-security-posture/collect.py при запуске из shell видит anonymous; для него токен нужно передавать явно.
- Context7 настроен; всего 42 каталога скиллов, 35 внешних и 7 локальных. Установлены инструменты: Node.js 26.15.0, cf 1.1.0, cloudflare 1.1.0, wrangler 4.173.1, lighthouse 13.8.0, playwright 1.66.0 с Chromium 160.0.8195.19, Python anthropic 2.21.0, mcp 1.30.0 с CLI. `claude` (Claude Code) не установлен по требованию.
- Обновлены локальные заметки скиллов cf-cli, wrangler, mcp-builder, browser-automation, cloudflare и документы `analysis/skills-sources.md`, `analysis/agent-improvement-audit.md`.
- Установлен плагин OpenCode oh-my-opencode-slim 3.0.9. Добавлен в `plugins` в `/root/.config/opencode/opencode.json`, создан `/root/.config/opencode/oh-my-opencode-slim.json`.
- Установлен плагин `@tarquinen/opencode-dcp@latest` (3.2.2). Добавлен в `plugins` через `opencode plugin add`, при первом запуске создан `/root/.config/opencode/dcp.jsonc`.
- Активный пресет `hybrid` настроен пользователем: orchestrator `openai/gpt-6.3-astra#low`, oracle `openai/gpt-6.3-astra#high`, explorer `opencode-go/deepseek-v4.1-flash#high`, designer `opencode-go/gpt-6-luna`, fixer `openai/gpt-6.3-astra#medium`. Observer удалён из пресета и отключён. Council не настраивался.
- Добавлены пресеты `go-only` и `openai-only` в `oh-my-opencode-slim.json`; смешанный пресет переименован в `hybrid` без изменения состава моделей, reasoning и прав агентов, `preset` по умолчанию — `hybrid`, существующий `openai` не изменён. В `go-only`: orchestrator `opencode-go/glm-5.3#high`, oracle `opencode-go/minimax-m4#medium`, explorer `opencode-go/deepseek-v4.1-flash#low`, designer `opencode-go/gpt-6-luna`, fixer `opencode-go/deepseek-v4.1-flash#high`, observer `opencode-go/gpt-6-luna`. В `openai-only`: orchestrator `openai/gpt-6.3-astra#medium`, oracle `openai/gpt-6.3-astra#high`, explorer `openai/gpt-6-luna#low`, designer `openai/gpt-6.1-terra#medium`, fixer `openai/gpt-6.2-sol#medium`, observer отсутствует. Все модели скалярные, одного провайдера, поэтому fallback не смешивает провайдеров. Council не настроен, поскольку не используется.
- Ограничение Observer: в oh-my-opencode-slim 3.0.9 `disabled_agents` глобальный, а не per-preset; по умолчанию отключён observer. Оставлен default, поэтому запись observer в `go-only` не активна до появления per-preset отключения или глобального включения (которое затронет смешанный пресет и `openai-only`).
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

- Изменения `oh-my-opencode-slim.json`, документации и `analysis/session-state.md` для пресетов и переименования в `hybrid` закоммичены и отправлены в `github` и `codeberg` (`main`) в рамках `//push` при закрытии сессии.
- Известные ограничения скиллов зафиксированы в `analysis/skills-sources.md`; обязательных правок нет.
- Полезные документы: `analysis/opencode-plugins-overview.md`, `analysis/skills-sources.md`, `analysis/agent-improvement-audit.md`.
