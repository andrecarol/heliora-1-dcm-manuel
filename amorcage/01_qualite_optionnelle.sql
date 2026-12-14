-- =====================================================================
-- amorcage/01_qualite_optionnelle.sql  (FACULTATIF)
-- ---------------------------------------------------------------------
-- Uniquement sur un compte ÉDITION ENTERPRISE, si tu passes
-- activer_qualite: true dans manifest.yml. Les comptes d'essai (trial)
-- ne permettent pas les Data Metric Functions.
-- =====================================================================
USE ROLE ACCOUNTADMIN;

GRANT EXECUTE DATA METRIC FUNCTION ON ACCOUNT TO ROLE HELIORA_DCM_DEV_OWNER;
GRANT EXECUTE DATA METRIC FUNCTION ON ACCOUNT TO ROLE HELIORA_DCM_STAGE_OWNER;
GRANT EXECUTE DATA METRIC FUNCTION ON ACCOUNT TO ROLE HELIORA_DCM_PROD_OWNER;

GRANT DATABASE ROLE SNOWFLAKE.DATA_METRIC_USER TO ROLE HELIORA_DCM_DEV_OWNER;
GRANT DATABASE ROLE SNOWFLAKE.DATA_METRIC_USER TO ROLE HELIORA_DCM_STAGE_OWNER;
GRANT DATABASE ROLE SNOWFLAKE.DATA_METRIC_USER TO ROLE HELIORA_DCM_PROD_OWNER;

-- Consulter ensuite les résultats :
-- SELECT * FROM SNOWFLAKE.LOCAL.DATA_QUALITY_MONITORING_RESULTS ORDER BY MEASUREMENT_TIME DESC;
