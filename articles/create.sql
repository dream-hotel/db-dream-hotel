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
