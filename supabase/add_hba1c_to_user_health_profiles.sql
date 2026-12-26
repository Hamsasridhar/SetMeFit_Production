-- ============================================================================
-- SetMeFit: Add separate HbA1c column to setmefit.user_health_profiles
-- Safe & idempotent for existing user records (nullable, separate from sugar_*)
-- ============================================================================

ALTER TABLE setmefit.user_health_profiles
  ADD COLUMN IF NOT EXISTS hba1c DOUBLE PRECISION;
