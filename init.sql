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
\i roles/init.sql
\i log-types/init.sql
\i task-statuses/init.sql
\i priorities/init.sql
\i weekly-schedules/init.sql
\i article-categories/init.sql

-- ── Nivel 1: depende del nivel 0 ─────────────────────────────
\i users/init.sql
\i daily-schedules/init.sql

-- ── Nivel 2: depende del nivel 1 ─────────────────────────────
\i system-logs/init.sql
\i tasks/init.sql
\i articles/init.sql

-- ── Nivel 3: depende del nivel 2 ─────────────────────────────
\i announcements/init.sql
\i task-assignments/init.sql
\i files/init.sql

\i article-contents/init.sql
\i article-roles/init.sql

\i task-activity-logs/init.sql
