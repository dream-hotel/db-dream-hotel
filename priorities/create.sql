-- ============================================================
-- TABLA: priorities  [CATÁLOGO — datos fijos del sistema]
-- MÓDULO: Gestión de Tareas
-- ============================================================
--
-- DESCRIPCIÓN:
--   Catálogo de niveles de prioridad para las tareas. La prioridad
--   se calcula automáticamente en base a cuántos días faltan para
--   la fecha límite (limit_date) de la tarea.
--
-- VALORES FIJOS (data.sql):
--   1 = low      — Más de 5 días para el vencimiento
--   2 = medium   — Entre 2 y 5 días para el vencimiento
--   3 = high     — Entre 1 y 2 días para el vencimiento
--   4 = critical — Mismo día o vencida
--
-- REGLAS DE NEGOCIO:
--   - RN-06: La prioridad no la elige el usuario, se calcula
--            automáticamente según limit_date - NOW().
--   - El campo tasks.priority_id debe actualizarse periódicamente
--     mediante un job programado o en cada consulta.
--
-- RELACIONES:
--   → tasks.priority_id
-- ============================================================

CREATE TABLE priorities (
    priority_id  INT,
    name         VARCHAR(50)  NOT NULL UNIQUE,
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE,
    updated_at   TIMESTAMP,
    created_at   TIMESTAMP    NOT NULL DEFAULT NOW(),
    PRIMARY KEY (priority_id)
);
