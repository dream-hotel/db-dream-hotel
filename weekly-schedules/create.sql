-- ============================================================
-- TABLA: weekly_schedules
-- MÓDULO: Gestión de Horarios
-- ============================================================
--
-- DESCRIPCIÓN:
--   Plantillas de horario semanal. Puede ser un horario fijo
--   compartido por varios empleados o un horario personalizado
--   por empleado.
--
-- CAMPOS:
--   - name:            nombre descriptivo del horario (ej: "Turno Mañana")
--   - is_personalized: FALSE = horario fijo compartido (mismos bloques para
--                      todos los usuarios asignados a este schedule)
--                      TRUE  = horario a medida con días distintos
--
-- FLUJO:
--   1. Admin crea una plantilla weekly_schedule
--   2. Admin crea los bloques diarios en daily_schedules apuntando a esta plantilla
--   3. Admin asigna la plantilla a uno o más usuarios (users.schedule_id)
--   4. Cambiar los daily_schedules de una plantilla afecta a todos los usuarios asignados
--
-- RELACIONES:
--   → users.schedule_id          (un horario puede asignarse a varios usuarios)
--   → daily_schedules.schedule_id
--   → tasks.schedule_origin_id   (turno de origen de la tarea)
-- ============================================================

CREATE TABLE weekly_schedules (
    schedule_id      SERIAL,
    name             VARCHAR(100)  NOT NULL,
    is_personalized  BOOLEAN       NOT NULL DEFAULT FALSE,
    deleted_at       TIMESTAMP,
    updated_at       TIMESTAMP,
    created_at       TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (schedule_id)
);
