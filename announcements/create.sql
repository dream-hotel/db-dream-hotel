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
