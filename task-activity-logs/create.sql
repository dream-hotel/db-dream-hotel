-- ============================================================
-- TABLA: task_activity_logs  [INMUTABLE — solo INSERT]
-- MÓDULO: Gestión de Tareas
-- ============================================================
--
-- DESCRIPCIÓN:
--   Registro cronológico de todos los cambios dentro de una tarea.
--   Cada acción significativa (cambio de estado, edición de campos,
--   asignación de usuarios) genera un registro aquí. Inmutable por diseño.
--   Se muestra en el detalle de la tarea como "Registro de Actividad".
--
-- CAMPOS:
--   - task_id:      tarea a la que pertenece el evento
--   - user_id:      usuario que realizó la acción (nullable para acciones del sistema)
--   - action:       descripción legible de la acción realizada
--   - field:        campo que fue modificado (nullable si la acción no es de edición)
--   - old_value:    valor anterior del campo (nullable)
--   - new_value:    valor nuevo del campo (nullable)
--
-- REGLAS DE NEGOCIO:
--   - RN-20: Inmutable. Ningún registro puede modificarse ni eliminarse.
--   - RN-21: Se crea un registro al crear la tarea, al cambiar estado,
--            al editar campos, al agregar/quitar asignados y al agregar adjuntos.
--
-- RELACIONES:
--   ← tasks.task_id
--   ← users.user_id  (nullable)
-- ============================================================

CREATE TABLE task_activity_logs (
    log_id     BIGSERIAL,
    task_id    INT        NOT NULL,
    user_id    INT,
    action     TEXT       NOT NULL,
    field      VARCHAR(50),
    old_value  TEXT,
    new_value  TEXT,
    created_at TIMESTAMP  NOT NULL DEFAULT NOW(),
    PRIMARY KEY (log_id),
    FOREIGN KEY (task_id) REFERENCES tasks(task_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
