-- ============================================================
-- TABLA: articles
-- MÓDULO: Gestión de Artículos (Wiki)
-- ============================================================
--
-- DESCRIPCIÓN:
--   Artículos de conocimiento operativo del hotel. Forman la Wiki
--   institucional: protocolos, manuales, procedimientos y guías.
--   Organizados jerárquicamente mediante article_categories.
--   El contenido del artículo vive en article_contents (separación
--   de metadatos y cuerpo). El control de acceso por rol se define
--   en article_roles.
--
-- CAMPOS:
--   - user_id:     usuario que creó el artículo
--   - category_id: carpeta/categoría en el árbol de la Wiki (nullable)
--   - title:       título del artículo
--   - status:      'draft' = borrador, solo visible para admins
--                  'published' = publicado, visible según article_roles
--
-- REGLAS DE NEGOCIO:
--   - RN-12: La visibilidad por rol se define en article_roles.
--            Un artículo sin registros en article_roles no es visible
--            para nadie excepto el admin.
--   - RN-13: status='draft' implica no visible para recepcionistas.
--   - RN-14: Solo el administrador puede publicar artículos.
--   - RN-15: Búsqueda full-text sobre title y article_contents.content_markdown.
--
-- RELACIONES:
--   ← users.user_id
--   ← article_categories.category_id  (nullable)
--   → article_contents.article_id     (contenido del artículo)
--   → article_roles.article_id        (roles que pueden verlo)
--   → announcements.article_id        (anuncios sobre este artículo)
-- ============================================================

CREATE TABLE articles (
    article_id   SERIAL,
    user_id      INT           NOT NULL,
    category_id  INT,
    title        VARCHAR(150)  NOT NULL,
    status       VARCHAR(20)   NOT NULL DEFAULT 'draft'
                     CHECK (status IN ('draft', 'published')),
    deleted_at   TIMESTAMP,
    updated_at   TIMESTAMP,
    created_at   TIMESTAMP     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (article_id),
    FOREIGN KEY (user_id)     REFERENCES users(user_id),
    FOREIGN KEY (category_id) REFERENCES article_categories(category_id)
);
