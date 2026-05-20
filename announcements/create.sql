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
--   - title:             título corto del anuncio (obligatorio)
--   - priority_id:       nivel de urgencia del anuncio (FK a priorities)
--   - article_id:        FK nullable → artículo referenciado (tipo 'article')
--   - task_id:           FK nullable → tarea referenciada (tipo 'task')
--   - announcement_type: tipo del anuncio con CHECK constraint
--   - description:       contenido detallado del anuncio (opcional)
--   - visible_until:     fecha hasta la que el anuncio es visible. NULL = siempre visible
--
-- REGLAS DE NEGOCIO:
--   - RN-16: Los anuncios son públicos — visibles para todos los usuarios activos.
--   - RN-17: Para tipo 'task', task_id debe ser NOT NULL.
--            Para tipo 'article', article_id debe ser NOT NULL.
--            Para tipo 'text', ambas FK deben ser NULL.
--            Esta validación vive en el backend (service layer).
--   - RN-18: La prioridad indica la urgencia del anuncio.
--            Se reutiliza el catálogo de priorities (1=low, 2=medium, 3=high, 4=critical).
--
-- RELACIONES:
--   ← priorities.priority_id
--   ← articles.article_id  (nullable)
--   ← tasks.task_id        (nullable)
-- ============================================================

CREATE TABLE announcements (
    announcement_id    BIGSERIAL,
    priority_id        INT           NOT NULL,
    article_id         INT,
    task_id            INT,
    title              VARCHAR(150)  NOT NULL,
    announcement_type  VARCHAR(100)  NOT NULL
                           CHECK (announcement_type IN ('task', 'article', 'text')),
    description        TEXT,
    visible_until      TIMESTAMP,
    updated_at         TIMESTAMP,
    created_at         TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (announcement_id),
    FOREIGN KEY (priority_id) REFERENCES priorities(priority_id),
    FOREIGN KEY (article_id)  REFERENCES articles(article_id),
    FOREIGN KEY (task_id)     REFERENCES tasks(task_id)
);
