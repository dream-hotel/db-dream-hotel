-- ============================================================
-- TABLA: task_assignments  [JUNCTION TABLE]
-- MÓDULO: Gestión de Tareas
-- ============================================================
--
-- DESCRIPCIÓN:
--   Tabla de unión para la relación muchos-a-muchos entre tasks y users.
--   Una tarea puede tener múltiples usuarios asignados, y un usuario
--   puede tener múltiples tareas asignadas.
--
-- CLAVE PRIMARIA COMPUESTA:
--   (task_id, user_id) — evita duplicar la asignación del mismo usuario
--   a la misma tarea.
--
-- REGLAS DE NEGOCIO:
--   - RN-10: Un recepcionista solo ve las tareas donde aparece en esta tabla.
--   - RN-18: Al menos un usuario debe estar asignado a una tarea al crearla.
--
-- RELACIONES:
--   ← tasks.task_id
--   ← users.user_id
-- ============================================================

CREATE TABLE task_assignments (
    task_id     INT        NOT NULL,
    user_id     INT        NOT NULL,
    updated_at  TIMESTAMP,
    created_at  TIMESTAMP  NOT NULL DEFAULT NOW(),
    PRIMARY KEY (task_id, user_id),
    FOREIGN KEY (task_id)  REFERENCES tasks(task_id),
    FOREIGN KEY (user_id)  REFERENCES users(user_id)
);
