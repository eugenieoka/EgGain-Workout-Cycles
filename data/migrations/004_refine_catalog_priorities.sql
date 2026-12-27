-- Migration 004: refine catalog metadata used by PlanGenerator.
--
-- Applied only when the database is at user_version = 3. Fresh databases get
-- the corrected values from data/seed.sql directly.

-- Wrist curls and bodyweight step-ups are fallback exercises when no better
-- loaded alternative is available.
UPDATE exercises SET selection_priority = 10 WHERE id = 47;
UPDATE exercises SET selection_priority = 10 WHERE id = 52;

-- A side plank is a static isolation hold, not a compound lift.
UPDATE exercises SET structure = 1 WHERE id = 53;

PRAGMA user_version = 4;
