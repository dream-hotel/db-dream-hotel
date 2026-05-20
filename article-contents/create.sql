-- ============================================================
-- TABLA: article_contents
-- MÓDULO: Gestión de Artículos (Wiki)
-- ============================================================
--
-- DESCRIPCIÓN:
--   Almacena el cuerpo de cada artículo en formato Markdown,
--   separado de los metadatos del artículo (articles). Esta
--   separación permite cargar listas de artículos sin traer
--   el contenido completo, y facilita futura versión de contenido.
--
-- CAMPOS:
--   - content_markdown: cuerpo del artículo en formato Markdown.
--                       El frontend es responsable de renderizarlo.
--   - article_id:       artículo al que pertenece este contenido.
--                       UNIQUE garantiza relación 1-a-1 con articles.
--
-- REGLAS DE NEGOCIO:
--   - RN-16: Cada artículo tiene exactamente un registro de contenido.
--   - RN-17: El contenido se crea junto con el artículo y se actualiza
--            en cada edición. No hay historial de versiones en esta fase.
--
-- RELACIONES:
--   ← articles.article_id
-- ============================================================

CREATE TABLE article_contents (
    content_id        SERIAL,
    article_id        INT   NOT NULL UNIQUE,
    content_markdown  TEXT,
    updated_at        TIMESTAMP,
    created_at        TIMESTAMP NOT NULL DEFAULT NOW(),
    PRIMARY KEY (content_id),
    FOREIGN KEY (article_id) REFERENCES articles(article_id)
);
