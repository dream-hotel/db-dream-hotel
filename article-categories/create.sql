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
