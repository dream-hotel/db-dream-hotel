-- ============================================================
-- TABLA: system_logs  [INMUTABLE — solo INSERT, nunca UPDATE/DELETE]
-- MÓDULO: Auditoría y Seguridad
-- ============================================================
--
-- DESCRIPCIÓN:
--   Registro central de todos los eventos importantes del sistema.
--   Es la columna vertebral de la trazabilidad. Todo evento significativo
--   genera un registro aquí. Inmutable por diseño.
--
-- CAMPOS:
--   - log_type_id: tipo de evento (FK a log_types)
--   - user_id:     usuario que ejecutó la acción. NULL = evento del sistema
--   - message:     descripción legible del evento para mostrar en la UI
--
-- EVENTOS QUE GENERAN LOG:
--   auth:   login exitoso, logout, intento fallido, bloqueo de cuenta
--   users:  creación, desactivación, cambio de rol
--   tasks:  creación, cambio de estado, archivado, asignación
--   wiki:   creación, publicación, edición de artículos
--   system: errores de conexión a BD, backups automáticos
--   error:  errores técnicos (además se escriben en archivo en el servidor)
--
-- REGLAS DE NEGOCIO:
--   - RN-08: Inmutable. Ningún registro puede modificarse ni eliminarse.
--   - RN-09: Los logs de tipo 'error' se escriben también en archivo
--            de texto en el servidor como respaldo ante fallo de BD.
--   - user_id puede ser NULL para eventos automáticos del sistema.
--
-- RELACIONES:
--   ← log_types.log_type_id
--   ← users.user_id  (nullable)
-- ============================================================

CREATE TABLE system_logs (
    log_id       BIGSERIAL,
    log_type_id  INT        NOT NULL,
    user_id      INT,
    message      TEXT       NOT NULL,
    created_at   TIMESTAMP  NOT NULL DEFAULT NOW(),
    PRIMARY KEY (log_id),
    FOREIGN KEY (log_type_id) REFERENCES log_types(log_type_id),
    FOREIGN KEY (user_id)     REFERENCES users(user_id)
);
