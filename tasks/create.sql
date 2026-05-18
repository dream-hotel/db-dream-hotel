-- ============================================================
-- TABLA: tasks
-- MÓDULO: Gestión de Tareas
-- ============================================================
--
-- DESCRIPCIÓN:
--   Tareas operativas del hotel. Es el módulo más crítico del sistema.
--   Reemplaza la comunicación verbal entre turnos. Cada tarea tiene
--   trazabilidad completa de estado, prioridad y asignaciones.
--
-- CAMPOS:
--   - schedule_origin_id: horario activo en el momento de creación.
--                         Registra el turno de origen para la vista
--                         Shift Handover (tareas del turno anterior).
--   - status_id:          estado actual de la tarea (FK a task_statuses)
--   - creator_id:         usuario que creó la tarea
--   - priority_id:        prioridad calculada automáticamente según limit_date
--   - title:              título corto de la tarea
--   - description:        descripción detallada y contexto
--   - content:            notas adicionales o actualizaciones
--   - start_date:         fecha de inicio de la tarea
--   - limit_date:         fecha límite (determina la prioridad automática)
--
-- REGLAS DE NEGOCIO:
--   - RN-06: La prioridad se calcula según días restantes hasta limit_date:
--            0 días = critical, 1-2 = high, 2-5 = medium, >5 = low
--   - RN-10: Un administrador ve todas las tareas. Un recepcionista solo
--            ve las tareas asignadas a él/ella.
--   - RN-11: El turno de origen (schedule_origin_id) se asigna automáticamente
--            al crear la tarea según el horario activo del usuario.
--
-- RELACIONES:
--   ← weekly_schedules.schedule_id  (schedule_origin_id)
--   ← task_statuses.status_id
--   ← users.user_id                 (creator_id)
--   ← priorities.priority_id
--   → task_assignments              (usuarios asignados)
--   → files                         (archivos adjuntos)
--   → announcements.task_id         (anuncios sobre esta tarea)
-- ============================================================

CREATE TABLE tasks (
    task_id             SERIAL,
    schedule_origin_id  INT,
    status_id           INT           NOT NULL,
    creator_id          INT           NOT NULL,
    priority_id         INT           NOT NULL,
    title               VARCHAR(150)  NOT NULL,
    description         TEXT,
    content             TEXT,
    start_date          TIMESTAMP,
    limit_date          TIMESTAMP,
    deleted_at          TIMESTAMP,
    updated_at          TIMESTAMP,
    created_at          TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (task_id),
    FOREIGN KEY (schedule_origin_id) REFERENCES weekly_schedules(schedule_id),
    FOREIGN KEY (status_id)          REFERENCES task_statuses(status_id),
    FOREIGN KEY (creator_id)         REFERENCES users(user_id),
    FOREIGN KEY (priority_id)        REFERENCES priorities(priority_id)
);
