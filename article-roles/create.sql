-- ============================================================
-- TABLA: article_roles  [JUNCTION TABLE]
-- MÓDULO: Gestión de Artículos (Wiki)
-- ============================================================
--
-- DESCRIPCIÓN:
--   Define qué roles pueden ver cada artículo publicado.
--   Reemplaza el campo is_public boolean con un control de acceso
--   más granular y extensible por rol.
--
-- LÓGICA DE VISIBILIDAD:
--   Un artículo es visible para un usuario si:
--     1. El artículo tiene status = 'published'
--     2. El role_id del usuario aparece en article_roles para ese artículo
--   Los administradores (role_id <= 2) pueden ver todos los artículos
--   independientemente de article_roles (lógica en el backend).
--
-- CLAVE PRIMARIA COMPUESTA:
--   (article_id, role_id) — evita duplicar el mismo rol en el mismo artículo.
--
-- EJEMPLOS:
--   Artículo público → registros para role_id=2 (admin) y role_id=3 (receptionist)
--   Artículo confidencial → solo registro para role_id=2 (admin)
--
-- RELACIONES:
--   ← articles.article_id
--   ← roles.role_id
-- ============================================================

CREATE TABLE article_roles (
    article_id  INT       NOT NULL,
    role_id     SMALLINT  NOT NULL,
    PRIMARY KEY (article_id, role_id),
    FOREIGN KEY (article_id) REFERENCES articles(article_id),
    FOREIGN KEY (role_id)    REFERENCES roles(role_id)
);
