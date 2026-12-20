# Восстановление AGENTS.md

Перед заменой цели sync создаёт резервную копию target.bak.*. Для каждой цели хранятся пять последних копий.

## Список копий

    bash scripts/rollback-agents.sh --list /root/.config/opencode/AGENTS.md

## Откат

    bash scripts/rollback-agents.sh /root/.config/opencode/AGENTS.md

Скрипт выбирает самую свежую копию, создаёт страховочную копию текущего файла, восстанавливает выбранную версию атомарно и проверяет результат через cmp.

## Проверка после отката

    bash scripts/status.sh /root/.config/opencode/AGENTS.md
    bash scripts/sync-agents.sh --check /root/.config/opencode/AGENTS.md

Если цель должна совпадать с текущим артефактом, после отката запусти обычный sync.

## Ручное восстановление

Если скрипт недоступен, найди нужный файл:

    ls -1t /root/.config/opencode/AGENTS.md.bak.*

Скопируй его в цель и проверь:

    cp -p /root/.config/opencode/AGENTS.md.bak.XXXXXXXX /root/.config/opencode/AGENTS.md
    cmp /root/projects/agent-improver/AGENTS.generated.md /root/.config/opencode/AGENTS.md

## Если глобальный файл устарел

Пересобери артефакт и обнови цель:

    make build
    make check
    make sync TARGETS="/root/.config/opencode/AGENTS.md"

Если после sync глобальный файл не совпадает с артефактом, проверь права, симлинк и свободное место в каталоге цели.
