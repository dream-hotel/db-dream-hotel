-- ==========================================================
-- SCRIPT COMPLETO GENERADO AUTOMÁTICAMENTE (SEGÚN init.sql PRINCIPAL)
-- ==========================================================

-- ============================================================
-- Dream by Stannum Hotel — db-dream-hotel
-- Script de inicialización completo
-- Uso: psql -U postgres -d db_dream_hotel -f init.sql
-- ============================================================
-- Drop all tables en cascada
DO $$ DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT tablename FROM pg_tables WHERE schemaname = 'public') LOOP
        EXECUTE 'DROP TABLE IF EXISTS public.' || quote_ident(r.tablename) || ' CASCADE';
    END LOOP;
END $$;
-- ── Nivel 0: sin dependencias externas ───────────────────────
-- ── Nivel 1: depende del nivel 0 ─────────────────────────────
-- ── Nivel 2: depende del nivel 1 ─────────────────────────────
-- ── Nivel 3: depende del nivel 2 ─────────────────────────────

-- INICIO DEL BLOQUE DE CARPETA: roles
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
INSERT INTO roles (role_id, name) VALUES
    (1, 'root'),
    (2, 'admin'),
    (3, 'receptionist');
-- FIN DEL BLOQUE DE CARPETA: roles


-- INICIO DEL BLOQUE DE CARPETA: log-types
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
INSERT INTO log_types (log_type_id, name) VALUES
    (1, 'auth'),
    (2, 'users'),
    (3, 'tasks'),
    (4, 'wiki'),
    (5, 'system'),
    (6, 'error');
-- FIN DEL BLOQUE DE CARPETA: log-types


-- INICIO DEL BLOQUE DE CARPETA: task-statuses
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
INSERT INTO task_statuses (status_id, name) VALUES
    (1, 'pending'),
    (2, 'in_progress'),
    (3, 'completed'),
    (4, 'archived');
-- FIN DEL BLOQUE DE CARPETA: task-statuses


-- INICIO DEL BLOQUE DE CARPETA: priorities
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
INSERT INTO priorities (priority_id, name) VALUES
    (1, 'low'),
    (2, 'medium'),
    (3, 'high'),
    (4, 'critical');
-- FIN DEL BLOQUE DE CARPETA: priorities


-- INICIO DEL BLOQUE DE CARPETA: weekly-schedules
-- ============================================================
-- TABLA: weekly_schedules
-- MÓDULO: Gestión de Horarios
-- ============================================================
--
-- DESCRIPCIÓN:
--   Plantillas de horario semanal. Puede ser un horario fijo
--   compartido por varios empleados o un horario personalizado
--   por empleado.
--
-- CAMPOS:
--   - name:            nombre descriptivo del horario (ej: "Turno Mañana")
--   - is_personalized: FALSE = horario fijo compartido (mismos bloques para
--                      todos los usuarios asignados a este schedule)
--                      TRUE  = horario a medida con días distintos
--
-- FLUJO:
--   1. Admin crea una plantilla weekly_schedule
--   2. Admin crea los bloques diarios en daily_schedules apuntando a esta plantilla
--   3. Admin asigna la plantilla a uno o más usuarios (users.schedule_id)
--   4. Cambiar los daily_schedules de una plantilla afecta a todos los usuarios asignados
--
-- RELACIONES:
--   → users.schedule_id          (un horario puede asignarse a varios usuarios)
--   → daily_schedules.schedule_id
--   → tasks.schedule_origin_id   (turno de origen de la tarea)
-- ============================================================
CREATE TABLE weekly_schedules (
    schedule_id      SERIAL,
    name             VARCHAR(100)  NOT NULL,
    is_personalized  BOOLEAN       NOT NULL DEFAULT FALSE,
    deleted_at       TIMESTAMP,
    updated_at       TIMESTAMP,
    created_at       TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (schedule_id)
);
-- Sin datos iniciales. Los horarios los crea el administrador desde la UI.
-- FIN DEL BLOQUE DE CARPETA: weekly-schedules


-- INICIO DEL BLOQUE DE CARPETA: article-categories
-- ============================================================
-- TABLA: article_categories
-- MÓDULO: Gestión de Artículos (Wiki)
-- ============================================================
--
-- DESCRIPCIÓN:
--   Árbol jerárquico de categorías para organizar los artículos
--   de la Wiki. Funciona como un explorador de carpetas: cada
--   categoría puede tener subcategorías de cualquier profundidad.
--
-- ESTRUCTURA DE ÁRBOL:
--   - parent_id NULL   → categoría raíz (nivel superior)
--   - parent_id = X    → subcategoría de la categoría X
--
-- EJEMPLO:
--   Manuals (parent_id=NULL)
--     ├── Housekeeping (parent_id=Manuals.category_id)
--     ├── F&B          (parent_id=Manuals.category_id)
--     └── Front Desk   (parent_id=Manuals.category_id)
--
-- CAMPOS:
--   - name:       nombre de la carpeta/categoría (máx 100 chars)
--   - parent_id:  FK auto-referencial. NULL = raíz del árbol
--   - deleted_at: soft delete. Los artículos dentro no se eliminan
--                 automáticamente al borrar la categoría.
--
-- RELACIONES:
--   ← article_categories.parent_id  (auto-referencial)
--   → articles.category_id
-- ============================================================
CREATE TABLE article_categories (
    category_id  SERIAL,
    parent_id    INT,
    name         VARCHAR(100)  NOT NULL,
    deleted_at   TIMESTAMP,
    updated_at   TIMESTAMP,
    created_at   TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (category_id),
    FOREIGN KEY (parent_id) REFERENCES article_categories(category_id)
);
-- Sin datos iniciales. Las categorías las crea el administrador desde la UI.
-- FIN DEL BLOQUE DE CARPETA: article-categories


-- INICIO DEL BLOQUE DE CARPETA: users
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
--   - full_name:       nombre(s) del usuario (máx 100 chars)
--   - last_name:       apellido(s) del usuario (máx 100 chars)
--   - email:           correo único, usado para login
--   - password:        hash bcrypt (nunca texto plano)
--   - refresh_token:   hash bcrypt del refresh JWT activo. NULL = sin sesión
--   - failed_attempts: contador de intentos fallidos de login consecutivos
--   - is_active:       FALSE = cuenta deshabilitada (no puede iniciar sesión)
--   - locked_until:    timestamp hasta el que la cuenta está bloqueada por
--                      intentos fallidos. NULL = cuenta no bloqueada
--   - schedule_id:     horario semanal asignado al empleado. NULL = sin horario
--   - deleted_at:      soft delete. Sus tareas y logs históricos se conservan.
--
-- REGLAS DE NEGOCIO:
--   - RN-03: Soft delete obligatorio. Los registros históricos se conservan.
--   - RN-04: Contraseña mínimo 8 chars, al menos 1 número y 1 especial.
--   - RN-05: El refresh_token se invalida en logout y rota en cada refresh.
--   - RN-07: Tras N intentos fallidos consecutivos la cuenta se bloquea
--            hasta locked_until. El evento se registra en system_logs (auth).
--
-- RELACIONES:
--   ← roles.role_id
--   ← weekly_schedules.schedule_id  (nullable)
-- ============================================================
CREATE TABLE users (
    user_id          SERIAL,
    role_id          SMALLINT      NOT NULL,
    schedule_id      INT,
    full_name        VARCHAR(100)  NOT NULL,
    last_name        VARCHAR(100)  NOT NULL,
    email            VARCHAR(150)  NOT NULL,
    password         VARCHAR(255)  NOT NULL,
    refresh_token    VARCHAR(500),
    failed_attempts  SMALLINT      NOT NULL DEFAULT 0,
    is_active        BOOLEAN       NOT NULL DEFAULT TRUE,
    locked_until     TIMESTAMP,
    deleted_at       TIMESTAMP,
    updated_at       TIMESTAMP,
    created_at       TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id),
    FOREIGN KEY (role_id)     REFERENCES roles(role_id),
    FOREIGN KEY (schedule_id) REFERENCES weekly_schedules(schedule_id)
);
-- Sin datos iniciales.
-- El usuario root se crea vía seed script:
--   npm run seed  →  src/database/seeds/seed.ts
--
-- Credenciales configuradas en .env:
--   SEED_ROOT_EMAIL    (default: root@gmail.com)
--   SEED_ROOT_PASSWORD (default: root1234)
-- FIN DEL BLOQUE DE CARPETA: users


-- INICIO DEL BLOQUE DE CARPETA: daily-schedules
-- ============================================================
-- TABLA: daily_schedules
-- MÓDULO: Gestión de Horarios
-- ============================================================
--
-- DESCRIPCIÓN:
--   Bloques horarios diarios que componen una plantilla semanal.
--   Cada registro define el horario de un día específico dentro
--   de un weekly_schedule.
--
-- CAMPOS:
--   - schedule_id: plantilla semanal a la que pertenece este bloque
--   - day:         día de la semana (0=Domingo, 1=Lunes, ..., 6=Sábado)
--   - start_time:  hora de inicio del turno
--   - end_time:    hora de fin del turno
--
-- EJEMPLO:
--   "Turno Mañana" (schedule_id=1, is_personalized=false):
--     → día 1 (Lunes)    08:00 - 16:00
--     → día 2 (Martes)   08:00 - 16:00
--     → ...
--
--   "Horario de Ana" (schedule_id=2, is_personalized=true):
--     → día 1 (Lunes)    08:00 - 14:00
--     → día 3 (Miércoles) 14:00 - 22:00
--
-- RELACIONES:
--   ← weekly_schedules.schedule_id
-- ============================================================
CREATE TABLE daily_schedules (
    daily_schedule_id  SERIAL,
    schedule_id        INT       NOT NULL,
    day                SMALLINT  NOT NULL CHECK (day BETWEEN 0 AND 6),
    start_time         TIME      NOT NULL,
    end_time           TIME      NOT NULL,
    deleted_at         TIMESTAMP,
    updated_at         TIMESTAMP,
    created_at         TIMESTAMP NOT NULL DEFAULT NOW(),
    PRIMARY KEY (daily_schedule_id),
    FOREIGN KEY (schedule_id) REFERENCES weekly_schedules(schedule_id)
);
-- Sin datos iniciales. Los bloques los crea el administrador desde la UI de horarios.
-- FIN DEL BLOQUE DE CARPETA: daily-schedules


-- INICIO DEL BLOQUE DE CARPETA: system-logs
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
-- Sin datos iniciales. Los logs se generan automáticamente por el sistema.
-- FIN DEL BLOQUE DE CARPETA: system-logs


-- INICIO DEL BLOQUE DE CARPETA: tasks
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
-- Sin datos iniciales. Las tareas las crean los usuarios desde la UI.
-- FIN DEL BLOQUE DE CARPETA: tasks


-- INICIO DEL BLOQUE DE CARPETA: articles
-- ============================================================
-- TABLA: articles
-- MÓDULO: Gestión de Artículos (Wiki)
-- ============================================================
--
-- DESCRIPCIÓN:
--   Artículos de conocimiento operativo del hotel. Forman la Wiki
--   institucional: protocolos, manuales, procedimientos y guías.
--   Organizados jerárquicamente mediante article_categories.
--
-- CAMPOS:
--   - user_id:     usuario que creó el artículo
--   - category_id: carpeta/categoría en el árbol de la Wiki
--   - title:       título del artículo
--   - content:     contenido en texto enriquecido (HTML o JSON según editor)
--   - status:      'draft' = borrador (no visible para recepcionistas)
--                  'published' = publicado y visible según is_public
--   - is_public:   TRUE = visible para todos los roles
--                  FALSE = confidencial, solo visible para administradores
--
-- REGLAS DE NEGOCIO:
--   - RN-12: Los artículos con is_public=FALSE no aparecen en listados
--            ni búsquedas para usuarios con rol receptionist.
--   - RN-13: Un artículo en status='draft' no es visible para recepcionistas
--            independientemente de is_public.
--   - RN-14: Solo el administrador puede publicar artículos (status → published).
--   - RN-15: La búsqueda full-text opera sobre title y content. Se implementa
--            con índice GIN en PostgreSQL.
--
-- RELACIONES:
--   ← users.user_id
--   ← article_categories.category_id  (nullable)
--   → announcements.article_id         (anuncios sobre este artículo)
-- ============================================================
CREATE TABLE articles (
    article_id   SERIAL,
    user_id      INT           NOT NULL,
    category_id  INT,
    title        VARCHAR(150)  NOT NULL,
    content      TEXT,
    status       VARCHAR(20)   NOT NULL DEFAULT 'draft'
                     CHECK (status IN ('draft', 'published')),
    is_public    BOOLEAN       NOT NULL DEFAULT TRUE,
    deleted_at   TIMESTAMP,
    updated_at   TIMESTAMP,
    created_at   TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (article_id),
    FOREIGN KEY (user_id)     REFERENCES users(user_id),
    FOREIGN KEY (category_id) REFERENCES article_categories(category_id)
);
-- Sin datos iniciales. Los artículos los crea el administrador desde la UI.
-- FIN DEL BLOQUE DE CARPETA: articles


-- INICIO DEL BLOQUE DE CARPETA: announcements
-- ============================================================
-- TABLA: announcements
-- MÓDULO: Gestión de Tareas / Comunicaciones
-- ============================================================
--
-- DESCRIPCIÓN:
--   Anuncios públicos del sistema visibles para todos los usuarios.
--   Existen tres tipos de anuncio según announcement_type:
--     'task'    → notifica sobre una tarea específica (task_id NOT NULL)
--     'article' → notifica sobre un artículo nuevo (article_id NOT NULL)
--     'text'    → comunicado de texto libre (ambas FK en NULL)
--
-- CAMPOS:
--   - article_id:        FK nullable → artículo referenciado (tipo 'article')
--   - task_id:           FK nullable → tarea referenciada (tipo 'task')
--   - announcement_type: tipo del anuncio con CHECK constraint
--   - description:       contenido del anuncio
--   - visible_until:     fecha hasta la que el anuncio es visible. NULL = siempre visible
--
-- REGLAS DE NEGOCIO:
--   - RN-16: Los anuncios son públicos — visibles para todos los usuarios activos.
--   - RN-17: Para tipo 'task', task_id debe ser NOT NULL.
--            Para tipo 'article', article_id debe ser NOT NULL.
--            Para tipo 'text', ambas FK deben ser NULL.
--            Esta validación vive en el backend (service layer).
--
-- RELACIONES:
--   ← articles.article_id  (nullable)
--   ← tasks.task_id        (nullable)
-- ============================================================
CREATE TABLE announcements (
    announcement_id    BIGSERIAL,
    article_id         INT,
    task_id            INT,
    announcement_type  VARCHAR(100)  NOT NULL
                           CHECK (announcement_type IN ('task', 'article', 'text')),
    description        TEXT,
    visible_until      TIMESTAMP,
    updated_at         TIMESTAMP,
    created_at         TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (announcement_id),
    FOREIGN KEY (article_id) REFERENCES articles(article_id),
    FOREIGN KEY (task_id)    REFERENCES tasks(task_id)
);
-- Sin datos iniciales. Los anuncios los crea el administrador desde la UI.
-- FIN DEL BLOQUE DE CARPETA: announcements


-- INICIO DEL BLOQUE DE CARPETA: task-assignments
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
-- Sin datos iniciales. Las asignaciones se crean junto con las tareas.
-- FIN DEL BLOQUE DE CARPETA: task-assignments


-- INICIO DEL BLOQUE DE CARPETA: files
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
-- Sin datos iniciales. Los archivos se suben junto con las tareas.
-- FIN DEL BLOQUE DE CARPETA: files

-- FIN DEL SCRIPT
