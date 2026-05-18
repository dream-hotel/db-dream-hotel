-- ============================================================
-- TABLA: roles  [CATÁLOGO — datos fijos del sistema]
-- MÓDULO: Gestión de Usuarios
-- ============================================================
--
-- DESCRIPCIÓN:
--   Catálogo de roles globales del sistema. Controlan el nivel de
--   acceso de cada usuario al backend. No se crean ni modifican
--   desde la app — son valores fijos definidos en el sistema.
--
-- VALORES FIJOS (data.sql):
--   1 = root          — Superadmin interno (solo para seed y mantenimiento)
--   2 = admin         — Gerente / Supervisor de Recepción (acceso total)
--   3 = receptionist  — Personal operativo (acceso restringido por rol)
--
-- REGLAS DE NEGOCIO:
--   - RN-01: La visibilidad de tareas, artículos confidenciales y logs
--            está segmentada por rol. Esta lógica vive en el backend,
--            no en el frontend.
--   - RN-02: El rol 'root' (id=1) no debe asignarse a usuarios del hotel.
--            Se reserva para administración interna del sistema.
--
-- BACKEND (RolesEnum en src/shared/enums/roles.enum.ts):
--   ROOT = 1 | ADMIN = 2 | RECEPTIONIST = 3
--
-- RELACIONES:
--   → users.role_id  (un rol tiene muchos usuarios)
-- ============================================================

CREATE TABLE roles (
    role_id  SERIAL,
    name     VARCHAR(50) NOT NULL UNIQUE,
    PRIMARY KEY (role_id)
);
