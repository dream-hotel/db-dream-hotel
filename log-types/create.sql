-- ============================================================
-- TABLA: log_types  [CATÁLOGO — datos fijos del sistema]
-- MÓDULO: Auditoría y Seguridad
-- ============================================================
--
-- DESCRIPCIÓN:
--   Catálogo de tipos de log del sistema. Define las categorías
--   de eventos que se registran en system_logs.
--
-- VALORES FIJOS (data.sql):
--   1 = auth    — Login, logout, intentos fallidos, bloqueo de cuenta
--   2 = users   — Creación, desactivación, cambio de rol de usuarios
--   3 = tasks   — Creación, cambio de estado, archivado, asignación de tareas
--   4 = wiki    — Creación, edición, publicación de artículos
--   5 = system  — Errores de conexión, backups, eventos técnicos del servidor
--   6 = error   — Errores de debug (también se escriben en archivo en el servidor)
--
-- RELACIONES:
--   → system_logs.log_type_id
-- ============================================================

CREATE TABLE log_types (
    log_type_id  INT,
    name         VARCHAR(50)  NOT NULL UNIQUE,
    updated_at   TIMESTAMP,
    created_at   TIMESTAMP    NOT NULL DEFAULT NOW(),
    PRIMARY KEY (log_type_id)
);
