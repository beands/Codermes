# Tests

Regression fixtures and validators for HermesCoder.

## Структура

```text
tests/
├── fixtures/
│   ├── simple-bug.json       # Plan C, low risk, coder+explorer
│   ├── auth-feature.json     # Plan D, high risk, complex_coder+strong_reviewer
│   └── multi-agent.json      # Plan B, medium risk, multi-capability
├── run-scenarios.py          # regression runner
└── README.md
```

## Запуск

```bash
python3 scripts/validate-templates.py   # schemas, YAML, cross-refs
python3 tests/run-scenarios.py          # fixtures vs capability-mapping + schema
bash verify.sh                          # full repo validation (includes the above)
```

## Что проверяет run-scenarios

Каждый fixture (`tests/fixtures/*.json`) описывает класс задачи и ожидаемый
результат routing:

- `expected_plan` — A/B/C/D (см. references/04-plan-mode.md);
- `expected_capabilities` — роли, которые должны быть назначены;
- `expected_escalation` — должна ли сработать эскалация к strong_reviewer;
- `risk`, `expected_verification_level`.

Runner проверяет:
1. fixture валиден по структуре;
2. все `expected_capabilities` существуют в `capability-mapping.yaml`;
3. `expected_plan` и `risk` — допустимые значения;
4. `escalation_reasons` (если есть) входят в `escalate_when` mapping-файла;
5. sample `agent-assignment` на основе fixture проходит JSON-schema.

## Добавление нового сценария

1. Создай `tests/fixtures/<name>.json` с обязательными ключами (см. любой fixture).
2. Запусти `python3 tests/run-scenarios.py`.
3. Если capability новая — добавь её в `capability-mapping.yaml` → `capabilities`.
