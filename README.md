# CDN and Jailbreak

Репозиторий с контрактом, описанием возможностей агента и скриптами для сборки AGENTS.md.

## Файлы

- contract.md: контракт и команды.
- capabilities.md: возможности, ограничения и правила работы.
- AGENTS.md: собранный файл инструкций (contract.md + capabilities.md).

## Скрипты

- scripts/merge-agents.sh: пересобирает AGENTS.md из contract.md и capabilities.md.
- scripts/check-agents.sh: проверяет, что AGENTS.md соответствует результату merge-agents.sh.
- scripts/sync-agents.sh: выполняет merge-agents.sh и копирует AGENTS.md в целевые пути.
  - пути можно передать аргументами;
  - или через AGENTS_TARGETS (пути через двоеточие);
  - по умолчанию: /root/.config/opencode/AGENTS.md и /home/danypc/.config/opencode/AGENTS.md;
  - перед заменой создаёт уникальную резервную копию target.bak.*;
  - завершится с ошибкой, если ни один путь не обновлён.

## Контакты

- [t.me/jailbreaksai](https://t.me/jailbreaksai)
- [t.me/DanyaVoredom](https://t.me/DanyaVoredom)
