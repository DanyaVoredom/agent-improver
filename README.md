# CDN and Jailbreak

Репозиторий с контрактом, описанием возможностей агента и скриптами для сборки AGENTS.md.

## Файлы

- contract.md: контракт и команды.
- capabilities.md: возможности, ограничения и правила работы.
- AGENTS.generated.md: собранный артефакт contract.md + capabilities.md. Отслеживается в git.
- AGENTS.md: проектная память этого репозитория. В глобальный AGENTS.md не синхронизируется.

## Скрипты

- scripts/merge-agents.sh: пересобирает AGENTS.generated.md из contract.md и capabilities.md.
- scripts/check-agents.sh: проверяет, что AGENTS.generated.md соответствует результату merge-agents.sh.
- scripts/sync-agents.sh: выполняет merge-agents.sh и копирует AGENTS.generated.md в целевые AGENTS.md.
  - цели обязательны: аргументы или AGENTS_TARGETS (пути через двоеточие);
  - без целей скрипт завершается с ошибкой;
  - перед заменой создаёт уникальную резервную копию target.bak.*;
  - сохраняет последние пять резервных копий для каждого target;
  - пишет через временный файл и проверяет результат через cmp;
  - завершится с ошибкой, если ни один путь не обновлён.
- scripts/install-hooks.sh: устанавливает pre-commit hook, который запускает check-agents.sh.

## Проверка

```sh
bash scripts/check-agents.sh
```

## Контакты

- [t.me/jailbreaksai](https://t.me/jailbreaksai)
- [t.me/DanyaVoredom](https://t.me/DanyaVoredom)
