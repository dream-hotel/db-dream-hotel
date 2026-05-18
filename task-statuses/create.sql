-- ============================================================
-- TABLA: task_statuses  [CATÁLOGO — datos fijos del sistema]
-- MÓDULO: Gestión de Tareas
-- ============================================================
--
-- DESCRIPCIÓN:
--   Catálogo de estados posibles de una tarea. Define el flujo
--   de vida de una tarea dentro del sistema.
--
-- FLUJO DE ESTADOS:
--   pending → in_progress → completed → archived
--
-- VALORES FIJOS (data.sql):
--   1 = pending     — Tarea creada, aún no iniciada
--   2 = in_progress — Tarea en ejecución
--   3 = completed   — Tarea finalizada exitosamente
--   4 = archived    — Tarea archivada (solo lectura, no modificable)
--
-- REGLAS DE NEGOCIO:
--   - El cambio de estado sigue el flujo unidireccional definido arriba.
--   - Solo el administrador puede archivar tareas completadas.
--   - Las tareas archivadas no aparecen en la vista principal de tareas.
--
-- RELACIONES:
--   → tasks.status_id
-- ============================================================

CREATE TABLE task_statuses (
    status_id   INT,
    name        VARCHAR(50)  NOT NULL UNIQUE,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
    updated_at  TIMESTAMP,
    created_at  TIMESTAMP    NOT NULL DEFAULT NOW(),
    PRIMARY KEY (status_id)
);
