# Локальная конфигурация HermesCoder для проекта.
# Создаётся `hermes init`. Можно редактировать вручную.

# Активный approval channel (см. глобальный config/approval.yaml → approval_channel.supported).
# Варианты: agent-chat | telegram | ide-prompt | file-signal
approval_channel: agent-chat

# Минимальный уровень workstation для реализации (0-4).
workstation_level_min: 2

# Записывать ли ход задачи в journal (.hermes/history/).
journal_enabled: true

# Режим выполнения по умолчанию: plan_only | step_by_step | auto_execute_selected_plan
default_execution_mode: auto_execute_selected_plan
