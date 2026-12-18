# Внешние скиллы

Состояние на 2026-12-15, OpenCode 2.5.1.

## Источник и установка

- Каталог и рейтинги: https://skills.sh, страницы `/`, `/trending`, `/hot`.
- API `https://skills.sh/api/v1/*` требует Vercel OIDC token и без него возвращает 401. Рейтинги извлечены из встроенных данных публичных HTML-страниц.
- CLI: `npx -y skills` версии 1.11.0. Установка выполнялась с `--copy --no-lockfile --no-telemetry --no-config` и выбором конкретных скиллов через `--skill`.
- CLI определил OpenCode, но записал скиллы в `/root/.agents/skills`. Каталоги перенесены в `/root/.config/opencode/skills`, пустой `/root/.agents` удалён. OpenCode загружает глобальные скиллы из `/root/.config/opencode/skills`, лог подтвердил 42 скилла.

## Установленные наборы

| Репозиторий              | Commit       | Скиллы                                                                                                                                                                                                                                                                                                                                                |
| ------------------------ | ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| obra/superpowers         | 522986dabe61 | brainstorming, diagnosing-superpowers, dispatching-parallel-agents, executing-plans, finishing-a-development-branch, receiving-code-review, requesting-code-review, subagent-driven-development, systematic-debugging, test-driven-development, using-git-worktrees, using-superpowers, verification-before-completion, writing-plans, writing-skills |
| mattpocock/skills        | 665a2d04a818 | code-review, codebase-design, domain-modeling, handoff, research                                                                                                                                                                                                                                                                                      |
| anthropics/skills        | c82f95bc9d46 | frontend-design, mcp-builder, skill-creator                                                                                                                                                                                                                                                                                                           |
| superagent-ai/skills     | 0da315b873ed | authz-security, repo-security-posture, skill-security, supply-chain-security, vulnerability-triage                                                                                                                                                                                                                                                    |
| vercel-labs/agent-skills | 18e8440f8e9e | web-design-guidelines, writing-guidelines                                                                                                                                                                                                                                                                                                             |

Всего 30 внешних скиллов и 6 локальных: android-apk-re, browser-automation, frida-dynamic, ghidra-static, java-re, opencode-maintenance. 2026-12-17 удалены все cloudflare-скиллы: cf-cli, cloudflare, cloudflare-ops, web-perf, workers-best-practices, wrangler.

## Инструменты хоста

- Node.js 26.15.0 LTS установлен из официального linux-arm64 tarball в `/root/.local/node-v26.15.0`; node, npm и npx в `/root/.local/bin` переключены на него, старые обёртки сохранены как `npm.node20` и `npx.node20`.
- Глобально через npm установлены: cf 1.1.0, cloudflare 1.1.0, wrangler 4.173.1, lighthouse 13.8.0, playwright 1.66.0.
- Playwright: Chromium for Testing 160.0.8195.19 и headless shell в `/root/.cache/ms-playwright`.
- Python 3.13: anthropic 2.21.0, mcp 1.30.0 и mcp[cli] с typer установлены в системное окружение через uv. mcp 2.x не используется: в нём FastMCP переименован в MCPServer, а guide и helper-скрипты mcp-builder написаны под 1.x.
- `claude` (Claude Code) не установлен: он нужен только опциональному циклу оптимизации описания в skill-creator через `claude -p`.
- 2026-12-15 установлен плагин `oh-my-opencode-slim` 3.0.9; он регистрирует 11 встроенных скиллов в процессе OpenCode, поэтому в каталоге skills на диске по-прежнему 42 каталога. Активный пресет `hybrid`, все пять агентов проверены коротким запросом.

## Локальные правки после установки

- `using-superpowers`: добавлен `references/opencode-tools.md` с сопоставлением действий и инструментов OpenCode, добавлена ссылка на него, описание сужено до координации скиллов и отображения инструментов.
- `writing-skills`: путь глобальных скиллов исправлен на `/root/.config/opencode/skills`, убрана ссылка на отсутствующий файл Gemini.
- `writing-skills/references/anthropic-best-practices.md`: отмечено, что относительные ссылки ведут в upstream-репозиторий Anthropic.
- `code-review`: убрана ссылка на отсутствующую команду `/setup-matt-pocock-skills`, добавлено чтение AGENTS.md и репозиторных документов.
- `handoff`: имя инструмента уточнено как `skill`.
- `skill-creator`: отмечено отсутствие CLI `claude` и недоступность цикла оптимизации описания через `claude -p`.
- `mcp-builder`: зависимости `scripts/requirements.txt` установлены глобально; `connections.py` поддерживает имена `streamable_http_client` (2.x) и `streamablehttp_client` (1.x). Системный пакет закреплён на mcp 1.30.0, потому что guide использует FastMCP из 1.x; stdio-подключение проверено запросом ping/pong.
- `cf-cli` и `wrangler`: локальные заметки обновлены под установленные версии 1.1.0 и 4.173.1.
- `browser-automation`: добавлены Playwright 1.66.0 и bundled Chromium 160.0.8195.19.
- `cloudflare`: перечислены установленные Cloudflare-скиллы, добавлены версии cf и wrangler, убраны относительные ссылки на неустановленные скиллы.
- `opencode-maintenance`: добавлен раздел про `skills` CLI, путь `~/.agents/skills` и проверку перекрёстных ссылок.

## Обновление

- С 2026-12-17 автообновление внешних скиллов выполняет `scripts/update-skills.py`. Манифест `scripts/skills-sources.json` хранит 5 репозиториев, 30 скиллов и путь каждого скилла в upstream. Состояние коммитов: `/root/.local/state/opencode/skills-upstream.json`, лог: `/root/.local/state/opencode/skills-update.log`.
- `scripts/opencode` раз в сутки запускает обновление в фоне через `setsid`; отметка времени в `/root/.local/state/opencode/skills-update.stamp`. Скрипт блокирует параллельный запуск через `flock`.
- Обновление сохраняет локальные правки: файлы, не изменённые upstream, не трогаются; при изменении только upstream файл заменяется; при изменении с обеих сторон выполняется `git merge-file` с базой предыдущего upstream. Конфликт оставляет локальную версию, пишется в лог, коммит репозитория в состоянии не сдвигается до разрешения.
- Локальные скиллы (`android-apk-re`, `browser-automation`, `frida-dynamic`, `ghidra-static`, `java-re`, `opencode-maintenance`) идут без upstream и не обновляются автоматически.
- `skills update -g` по-прежнему не используется: установка была с `--no-lockfile`, CLI считает скиллы `untracked`, а его обновление перезаписывает локальные правки.
- Первый запуск 2026-12-17: `mattpocock/skills` 665a2d04a818 -> 61703f8f71d6 и `superagent-ai/skills` 0da315b873ed -> cec5c9d99a86, изменений среди установленных скиллов нет. Остальные три репозитория уже на актуальных коммитах.

## Проверки

- `scripts/config-check.sh`: 42 скилла, JSON конфигурации, MCP, агенты и сервис, итог `all checks passed`.
- `skill-creator/scripts/quick_validate.py`: `Skill is valid!`.
- `skill-security/scripts/scan.py`: сканирует каталог скиллов без внешних зависимостей; срабатывания на собственные сигнатуры и правила ожидаемы.
- Синтаксис shell-скриптов проверен через `bash -n`, Python-скрипты через `py_compile`.
- `opencode mcp list`: context7, deepwiki, memory и serena подключены; остальные отключены.
- 2026-12-15 после установки инструментов: `cf cli search`, `wrangler whoami`, `lighthouse` на локальной странице (performance 0.97), `playwright screenshot`, `mcp version` и `evaluation.py --help` завершились успешно; stdio-сервер mcp-builder вернул инструмент ping и ответ pong; `config-check.sh` снова вернул `all checks passed`.

## Проблемные скиллы (проверка 2026-12-15)

- `skill-creator`: цикл оптимизации описания (`run_loop.py`, `run_eval.py`) вызывает отсутствующий `claude -p`. Валидация и упаковка работают; скрипты с `from scripts...` запускаются из корня скилла как `python3 -m scripts.<name>`.
- `mcp-builder`: `evaluation.py` требует `ANTHROPIC_API_KEY`; helper-скрипты рассчитаны на mcp 1.x (FastMCP), установлен 1.30.0. `connections.py` пропатчен, stdio ping/pong проверен.
- `repo-security-posture`: полный сбор требует `GITHUB_TOKEN`. Токен есть в `service.json`, но текущий фоновый сервис подхватит его только после перезапуска; без токена лимит 60 запросов в час. `collect.py` не имеет execute-бита (запускается через `python3`). Защита веток приватного репозитория на текущем плане GitHub отдаёт 403.
- `cloudflare-ops`: зависит от remote MCP `cloudflare`, который отключён по умолчанию и требует OAuth в `/mcps`. Без входа инструменты скилла недоступны.
- `web-perf`: инструкции опираются на инструменты chrome-devtools MCP (`navigate_page`, `performance_start_trace` и др.), сервер отключён по умолчанию. Доступны только lighthouse и playwright CLI, пока MCP не включён.
- `frida-dynamic`: MCP `frida` отключён, сейчас нет подключённого adb-устройства и frida-server на устройстве; скилл неприменим до подключения устройства.
- `ghidra-static`: MCP `ghidra` отключён по умолчанию; headless-режим работает через абсолютный путь `/opt/ghidra_12.2_PUBLIC/support/analyzeHeadless`, которого нет в PATH.
- Семейство superpowers (`brainstorming`, `executing-plans`, `writing-plans`, `subagent-driven-development`, `systematic-debugging`, `using-superpowers`, `writing-skills`, `requesting-code-review`, `test-driven-development` и references): используют ID вида `superpowers:<name>` и шаблон `general-purpose`, тогда как OpenCode использует ID каталога без префикса и агента `general`. Маппинг есть только в `using-superpowers/references/opencode-tools.md`. `subagent-driven-development` также требует явно задавать модель субагенту, что противоречит правилу OpenCode не задавать модель без запроса пользователя.
- `code-review`: в шаге 2 осталась ссылка на отсутствующий tracker doc; в каталоге только `SKILL.md` и `agents/openai.yaml`.
- `workers-best-practices` и `cloudflare`: ссылаются на неустановленные sibling-скиллы (`durable-objects`, `agents-sdk`, `frameworks-on-cloudflare`, `cloudflare-one` и др.). В `cloudflare` есть оговорка про установленные скиллы, в `workers-best-practices` её нет.
- `diagnosing-superpowers`: не содержит путей к хранилищу сессий OpenCode и требует искать источник сессии вручную.
- `handoff`, `web-design-guidelines`, `writing-guidelines`: поля frontmatter `argument-hint` OpenCode не интерпретирует; `disable-model-invocation: true` в `handoff` скрывает скилл от модели, что задумано.
- Без проблем по зависимостям: `skill-security` использует fallback YARA без пакета `yara`; `android-apk-re`, `java-re`, `ghidra-static`, `browser-automation`, `cf-cli`, `wrangler`, `authz-security`, `supply-chain-security`, `vulnerability-triage`, остальные superpowers-скиллы работают с установленными инструментами. Для `cf` и `wrangler` нужна авторизация аккаунта.

## Ограничения

- `cf` и `wrangler` установлены, но не авторизованы. Для операций нужен `cf auth login --no-browser` или `CLOUDFLARE_API_TOKEN`; `wrangler` использует свой OAuth или API token.
- `evaluation.py` из mcp-builder требует `ANTHROPIC_API_KEY`; сам пакет anthropic установлен.
- `claude` не установлен по требованию. Остальные скиллы его не требуют; только опциональный цикл `claude -p` в skill-creator остаётся недоступным.
- `gh` установлен и авторизован под аккаунтом DanyaVoredom. `GITHUB_TOKEN` сохранён в `/root/.config/opencode/service.json`; текущий фоновый сервис подхватит его после перезапуска.
- Изменения конфигурации и скиллов не закоммичены. Следующий шаг: проверить дифф и при необходимости выполнить `//push`.

## 2026-12-17

- Удалены все Cloudflare-скиллы: cf-cli, cloudflare, cloudflare-ops, web-perf, workers-best-practices, wrangler. Осталось 36 скиллов. Убраны плагины oh-my-opencode-slim и opencode-dcp, MCP gh_grep и cloudflare.
