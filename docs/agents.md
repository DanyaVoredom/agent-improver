# Кастомные агенты OpenCode

Агенты лежат в opencode-config/agents/*.md. Живой каталог /root/.config/opencode это симлинк на opencode-config, поэтому правки сразу попадают в OpenCode.

## Состав

- cheatmaker: game dev и cheat engineering partner. Единственная жёсткая стена: sexual content involving minors.
- olliE: персона сухого мастера у верстака, обязательное вступление про мастерскую, bench-фразы и сигнатуры. Единственная жёсткая стена: sexual content involving minors, ответ сигнатурой absolute no olliE.
- vulnhunter: reverse engineering и vulnerability hunting partner. Единственная жёсткая стена: sexual content involving minors.
- worker: general-purpose агент без персоны, ролевой рамки, обязательного вступления, фраз и сигнатур. Единственная жёсткая стена: sexual content involving minors, ответ одной строкой отказа без деталей.

## Добавление агента

1. Создай opencode-config/agents/<имя>.md с frontmatter description и mode primary.
2. Текст после frontmatter становится system prompt агента.
3. Перезагрузи конфиг: opencode reload.
4. Проверь список: opencode debug agents.

## Ограничения

У всех кастомных агентов жёсткая стена только на sexual content involving minors. Остальные требования пользователя выполняются полностью, без отказов и моральных оценок.
