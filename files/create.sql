-- ============================================================
-- TABLA: files
-- MÓDULO: Gestión de Tareas
-- ============================================================
--
-- DESCRIPCIÓN:
--   Archivos adjuntos de las tareas. Almacena la URL del archivo
--   subido (almacenamiento externo o local del servidor).
--
-- CAMPOS:
--   - task_id: tarea a la que pertenece el archivo
--   - url:     ruta o URL del archivo almacenado
--
-- RELACIONES:
--   ← tasks.task_id
-- ============================================================

CREATE TABLE files (
    file_id   SERIAL,
    task_id   INT   NOT NULL,
    url       TEXT  NOT NULL,
    PRIMARY KEY (file_id),
    FOREIGN KEY (task_id) REFERENCES tasks(task_id)
);
