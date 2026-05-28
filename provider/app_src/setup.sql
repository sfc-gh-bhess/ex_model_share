-- =============================================================================
-- Native App Setup Script: Ridge Diabetes Model
-- =============================================================================
-- This script runs when the app is installed or upgraded in the consumer account.

-- Application Role
CREATE APPLICATION ROLE IF NOT EXISTS app_user;

-- Versioned schema for app objects
CREATE OR ALTER VERSIONED SCHEMA app_code;
GRANT USAGE ON SCHEMA app_code TO APPLICATION ROLE app_user;

-- =============================================================================
-- MODELS
-- Create the Ridge Diabetes model with two versions from exported artifacts.
-- =============================================================================
CREATE MODEL IF NOT EXISTS app_code.RIDGE_DIABETES WITH VERSION ALPHA_1
  FROM '/models/RIDGE_DIABETES/versions/ALPHA_1';

ALTER MODEL IF EXISTS app_code.RIDGE_DIABETES ADD VERSION IF NOT EXISTS ALPHA_10
  FROM '/models/RIDGE_DIABETES/versions/ALPHA_10';

GRANT USAGE ON MODEL app_code.RIDGE_DIABETES TO APPLICATION ROLE app_user;

-- =============================================================================
-- RAW DATA TEMPLATE
-- A view showing the expected schema of the raw input data.
-- Consumer can do: DESCRIBE VIEW <app>.app_code.RAW_DATA_TEMPLATE
-- to understand what shape their raw data table must have.
-- =============================================================================
CREATE OR REPLACE VIEW app_code.RAW_DATA_TEMPLATE AS
  SELECT
    0.0::FLOAT AS AGE,
    0.0::FLOAT AS SEX,
    0.0::FLOAT AS BMI,
    0.0::FLOAT AS BP,
    0.0::FLOAT AS S1,
    0.0::FLOAT AS S2,
    0.0::FLOAT AS S3,
    0.0::FLOAT AS S4,
    0.0::FLOAT AS S5,
    0.0::FLOAT AS S6
  WHERE 1=0;

GRANT SELECT ON VIEW app_code.RAW_DATA_TEMPLATE TO APPLICATION ROLE app_user;

-- =============================================================================
-- FEATURE TEMPLATE
-- A view showing the expected schema of the engineered features (model input).
-- Consumer can do: CREATE TABLE ... LIKE <app>.app_code.FEATURE_TEMPLATE
-- =============================================================================
CREATE OR REPLACE VIEW app_code.FEATURE_TEMPLATE AS
  SELECT
    0.0::FLOAT AS AGE,
    0.0::FLOAT AS SEX,
    0.0::FLOAT AS BMI,
    0.0::FLOAT AS BP,
    0.0::FLOAT AS S1,
    0.0::FLOAT AS S2,
    0.0::FLOAT AS S3,
    0.0::FLOAT AS S4,
    0.0::FLOAT AS S5,
    0.0::FLOAT AS S6
  WHERE 1=0;

GRANT SELECT ON VIEW app_code.FEATURE_TEMPLATE TO APPLICATION ROLE app_user;

-- =============================================================================
-- FEATURE ENGINEERING STORED PROCEDURE
-- Reads from consumer's raw data table, applies identity transform (placeholder),
-- and inserts into consumer's features table.
--
-- Before calling this procedure, the consumer must:
--   1. GRANT USAGE ON DATABASE/SCHEMA to this APPLICATION
--   2. GRANT SELECT ON the raw data table to this APPLICATION
--   3. GRANT SELECT, INSERT ON the features table to this APPLICATION
-- =============================================================================
CREATE OR REPLACE PROCEDURE app_code.TRANSFORM_FEATURES(
    raw_table VARCHAR,
    features_table VARCHAR
)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS OWNER
AS $$
BEGIN
    INSERT INTO IDENTIFIER(:features_table) (AGE, SEX, BMI, BP, S1, S2, S3, S4, S5, S6)
      SELECT AGE, SEX, BMI, BP, S1, S2, S3, S4, S5, S6
      FROM IDENTIFIER(:raw_table);
    RETURN 'Features transformed successfully. Rows inserted from ' || :raw_table || ' into ' || :features_table;
END;
$$;

GRANT USAGE ON PROCEDURE app_code.TRANSFORM_FEATURES(VARCHAR, VARCHAR)
  TO APPLICATION ROLE app_user;
