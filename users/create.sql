-- ============================================================
-- TABLA: users
-- MÓDULO: Gestión de Usuarios
-- ============================================================
--
-- DESCRIPCIÓN:
--   Usuarios registrados en el sistema. Solo existen dos roles
--   operativos: admin (gerente/supervisor) y receptionist (personal).
--   El rol root (id=1) es exclusivo del seed inicial del sistema.
--
-- CAMPOS:
--   - full_name:          nombre(s) del usuario (máx 100 chars)
--   - last_name:          apellido(s) del usuario (máx 100 chars)
--   - email:              correo único, usado para login
--   - password:           hash bcrypt. NULL = usuario creado sin contraseña,
--                         pendiente de verificación por email
--   - refresh_token:      hash bcrypt del refresh JWT activo. NULL = sin sesión
--   - failed_attempts:    contador de intentos fallidos de login consecutivos
--   - is_active:          FALSE = cuenta deshabilitada (no puede iniciar sesión)
--   - locked_until:       timestamp hasta el que la cuenta está bloqueada.
--                         NULL = cuenta no bloqueada
--   - verification_token: hash bcrypt del token enviado por email para
--                         activación o recuperación de contraseña
--   - token_expires_at:   fecha de expiración del verification_token
--   - verified_at:        fecha en que el usuario verificó su cuenta por primera
--                         vez. NULL = cuenta nunca verificada (no puede loguearse)
--   - schedule_id:        horario semanal asignado al empleado. NULL = sin horario
--   - deleted_at:         soft delete. Sus tareas y logs históricos se conservan.
--
-- REGLAS DE NEGOCIO:
--   - RN-03: Soft delete obligatorio. Los registros históricos se conservan.
--   - RN-04: Contraseña mínimo 8 chars, al menos 1 número y 1 especial.
--   - RN-05: El refresh_token se invalida en logout y rota en cada refresh.
--   - RN-07: Tras N intentos fallidos la cuenta se bloquea hasta locked_until.
--   - RN-08: Un usuario con verified_at NULL no puede iniciar sesión aunque
--            tenga password. Debe completar el flujo de verificación por email.
--
-- RELACIONES:
--   ← roles.role_id
--   ← weekly_schedules.schedule_id  (nullable)
-- ============================================================

CREATE TABLE users (
    user_id             SERIAL,
    role_id             SMALLINT      NOT NULL,
    schedule_id         INT,
    full_name           VARCHAR(100)  NOT NULL,
    last_name           VARCHAR(100)  NOT NULL,
    email               VARCHAR(150)  NOT NULL,
    password            VARCHAR(255),
    refresh_token       VARCHAR(500),
    failed_attempts     SMALLINT      NOT NULL DEFAULT 0,
    is_active           BOOLEAN       NOT NULL DEFAULT TRUE,
    locked_until        TIMESTAMP,
    verification_token  VARCHAR(255),
    token_expires_at    TIMESTAMP,
    verified_at         TIMESTAMP,
    deleted_at          TIMESTAMP,
    updated_at          TIMESTAMP,
    created_at          TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id),
    FOREIGN KEY (role_id)     REFERENCES roles(role_id),
    FOREIGN KEY (schedule_id) REFERENCES weekly_schedules(schedule_id)
);
