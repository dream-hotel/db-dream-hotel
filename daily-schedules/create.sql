-- ============================================================
-- TABLA: daily_schedules
-- MÓDULO: Gestión de Horarios
-- ============================================================
--
-- DESCRIPCIÓN:
--   Bloques horarios diarios que componen una plantilla semanal.
--   Cada registro define el horario de un día específico dentro
--   de un weekly_schedule.
--
-- CAMPOS:
--   - schedule_id: plantilla semanal a la que pertenece este bloque
--   - day:         día de la semana (0=Domingo, 1=Lunes, ..., 6=Sábado)
--   - start_time:  hora de inicio del turno
--   - end_time:    hora de fin del turno
--
-- EJEMPLO:
--   "Turno Mañana" (schedule_id=1, is_personalized=false):
--     → día 1 (Lunes)    08:00 - 16:00
--     → día 2 (Martes)   08:00 - 16:00
--     → ...
--
--   "Horario de Ana" (schedule_id=2, is_personalized=true):
--     → día 1 (Lunes)    08:00 - 14:00
--     → día 3 (Miércoles) 14:00 - 22:00
--
-- RELACIONES:
--   ← weekly_schedules.schedule_id
-- ============================================================

CREATE TABLE daily_schedules (
    daily_schedule_id  SERIAL,
    schedule_id        INT       NOT NULL,
    day                SMALLINT  NOT NULL CHECK (day BETWEEN 0 AND 6),
    start_time         TIME      NOT NULL,
    end_time           TIME      NOT NULL,
    deleted_at         TIMESTAMP,
    updated_at         TIMESTAMP,
    created_at         TIMESTAMP NOT NULL DEFAULT NOW(),
    PRIMARY KEY (daily_schedule_id),
    FOREIGN KEY (schedule_id) REFERENCES weekly_schedules(schedule_id)
);
