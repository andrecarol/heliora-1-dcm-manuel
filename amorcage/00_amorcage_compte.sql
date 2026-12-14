-- =====================================================================
-- amorcage/00_amorcage_compte.sql
-- ---------------------------------------------------------------------
-- A EXÉCUTER UNE SEULE FOIS, dans une worksheet, avec ACCOUNTADMIN.
--
-- Rôle : préparer ce que DCM ne peut pas créer lui-même (objets de
-- niveau COMPTE, et objets qui doivent exister AVANT le 1er déploiement) :
--   1. la base de pilotage qui héberge les objets DCM PROJECT ;
--   2. l'entrepôt d'administration utilisé par Plan / Deploy ;
--   3. un rôle propriétaire DCM par environnement ;
--   4. les rôles fonctionnels communs aux 3 environnements ;
--   5. la hiérarchie : tous les rôles remontent à SYSADMIN ;
--   6. les privilèges de compte (CREATE DATABASE, APPLY MASKING POLICY...) ;
--   7. tes droits d'utilisateur, sans nom écrit en dur ;
--   8. les trois objets DCM PROJECT.
--
-- Leçons intégrées :
--   * rattacher les rôles à SYSADMIN : sinon ACCOUNTADMIN ne "voit" pas
--     les objets créés par ces rôles (ex : le DAG d'un DBT PROJECT
--     affiche "must have MONITOR granted on DBT PROJECT") ;
--   * supprimer puis recréer un rôle fait perdre tous ses droits : il
--     faut alors REDÉPLOYER DCM dans chaque environnement.
-- =====================================================================

USE ROLE ACCOUNTADMIN;

-- 1. Base de pilotage DCM ------------------------------------------------
CREATE DATABASE IF NOT EXISTS PILOTAGE_DCM
  COMMENT = 'Objets DCM PROJECT et historique des deploiements';
CREATE SCHEMA IF NOT EXISTS PILOTAGE_DCM.PROJETS;

-- 2. Entrepôt d'administration (existe avant le premier Deploy) ---------
CREATE WAREHOUSE IF NOT EXISTS HELIORA_WH_ADMIN
  WAREHOUSE_SIZE = 'XSMALL' AUTO_SUSPEND = 60 AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Commandes DCM (plan, deploy)';

-- 3. Rôles propriétaires DCM (un par environnement) ---------------------
CREATE ROLE IF NOT EXISTS HELIORA_DCM_DEV_OWNER   COMMENT = 'Deploie HELIORA_DEV';
CREATE ROLE IF NOT EXISTS HELIORA_DCM_STAGE_OWNER COMMENT = 'Deploie HELIORA_STAGE';
CREATE ROLE IF NOT EXISTS HELIORA_DCM_PROD_OWNER  COMMENT = 'Deploie HELIORA_PROD';

-- 4. Rôles fonctionnels -------------------------------------------------
CREATE ROLE IF NOT EXISTS HELIORA_CHARGEMENT     COMMENT = 'Charge les flux bruts en Bronze';
CREATE ROLE IF NOT EXISTS HELIORA_TRANSFORMATION COMMENT = 'Execute dbt';
CREATE ROLE IF NOT EXISTS HELIORA_LECTEUR_RH     COMMENT = 'Equipe RH : lit la Gold, salaires en clair';
CREATE ROLE IF NOT EXISTS HELIORA_LECTEUR_METIER COMMENT = 'Operations : lit la Gold, salaires masques';

-- 5. Hiérarchie : tout remonte à SYSADMIN (donc à ACCOUNTADMIN) ---------
GRANT ROLE HELIORA_DCM_DEV_OWNER   TO ROLE SYSADMIN;
GRANT ROLE HELIORA_DCM_STAGE_OWNER TO ROLE SYSADMIN;
GRANT ROLE HELIORA_DCM_PROD_OWNER  TO ROLE SYSADMIN;
GRANT ROLE HELIORA_CHARGEMENT      TO ROLE SYSADMIN;
GRANT ROLE HELIORA_TRANSFORMATION  TO ROLE SYSADMIN;
GRANT ROLE HELIORA_LECTEUR_RH      TO ROLE SYSADMIN;
GRANT ROLE HELIORA_LECTEUR_METIER  TO ROLE SYSADMIN;

-- 6. Privilèges des rôles propriétaires DCM ------------------------------
--   CREATE DATABASE / WAREHOUSE : DCM crée la base et les entrepôts
--   MANAGE GRANTS              : DCM distribue les droits
--   CREATE DCM PROJECT         : création de l'objet projet
--   USAGE sur HELIORA_WH_ADMIN : exécuter Plan et Deploy
--   Boucle écrite "à la main" : une worksheet ne connaît pas Jinja.
GRANT USAGE ON DATABASE PILOTAGE_DCM        TO ROLE HELIORA_DCM_DEV_OWNER;
GRANT USAGE ON SCHEMA PILOTAGE_DCM.PROJETS  TO ROLE HELIORA_DCM_DEV_OWNER;
GRANT CREATE DCM PROJECT ON SCHEMA PILOTAGE_DCM.PROJETS TO ROLE HELIORA_DCM_DEV_OWNER;
GRANT CREATE DATABASE, CREATE WAREHOUSE, MANAGE GRANTS ON ACCOUNT TO ROLE HELIORA_DCM_DEV_OWNER;
GRANT USAGE ON WAREHOUSE HELIORA_WH_ADMIN   TO ROLE HELIORA_DCM_DEV_OWNER;

GRANT USAGE ON DATABASE PILOTAGE_DCM        TO ROLE HELIORA_DCM_STAGE_OWNER;
GRANT USAGE ON SCHEMA PILOTAGE_DCM.PROJETS  TO ROLE HELIORA_DCM_STAGE_OWNER;
GRANT CREATE DCM PROJECT ON SCHEMA PILOTAGE_DCM.PROJETS TO ROLE HELIORA_DCM_STAGE_OWNER;
GRANT CREATE DATABASE, CREATE WAREHOUSE, MANAGE GRANTS ON ACCOUNT TO ROLE HELIORA_DCM_STAGE_OWNER;
GRANT USAGE ON WAREHOUSE HELIORA_WH_ADMIN   TO ROLE HELIORA_DCM_STAGE_OWNER;

GRANT USAGE ON DATABASE PILOTAGE_DCM        TO ROLE HELIORA_DCM_PROD_OWNER;
GRANT USAGE ON SCHEMA PILOTAGE_DCM.PROJETS  TO ROLE HELIORA_DCM_PROD_OWNER;
GRANT CREATE DCM PROJECT ON SCHEMA PILOTAGE_DCM.PROJETS TO ROLE HELIORA_DCM_PROD_OWNER;
GRANT CREATE DATABASE, CREATE WAREHOUSE, MANAGE GRANTS ON ACCOUNT TO ROLE HELIORA_DCM_PROD_OWNER;
GRANT USAGE ON WAREHOUSE HELIORA_WH_ADMIN   TO ROLE HELIORA_DCM_PROD_OWNER;

-- dbt pose la politique de masquage des salaires (post-hook) :
-- il faut le privilège de compte APPLY MASKING POLICY.
GRANT APPLY MASKING POLICY ON ACCOUNT TO ROLE HELIORA_TRANSFORMATION;

-- 7. Ton utilisateur reçoit les rôles du projet --------------------------
--    IDENTIFIER($variable) : utiliser une variable comme nom d'objet.
--    Si ta version le refuse, remplace par le résultat de SELECT CURRENT_USER();
SET MON_UTILISATEUR = CURRENT_USER();
GRANT ROLE HELIORA_DCM_DEV_OWNER   TO USER IDENTIFIER($MON_UTILISATEUR);
GRANT ROLE HELIORA_DCM_STAGE_OWNER TO USER IDENTIFIER($MON_UTILISATEUR);
GRANT ROLE HELIORA_DCM_PROD_OWNER  TO USER IDENTIFIER($MON_UTILISATEUR);
GRANT ROLE HELIORA_CHARGEMENT      TO USER IDENTIFIER($MON_UTILISATEUR);
GRANT ROLE HELIORA_TRANSFORMATION  TO USER IDENTIFIER($MON_UTILISATEUR);
GRANT ROLE HELIORA_LECTEUR_RH      TO USER IDENTIFIER($MON_UTILISATEUR);
GRANT ROLE HELIORA_LECTEUR_METIER  TO USER IDENTIFIER($MON_UTILISATEUR);

-- 8. Objets DCM PROJECT, chacun créé par son rôle propriétaire ----------
--    (celui déclaré dans project_owner du manifest).
USE DATABASE PILOTAGE_DCM;
USE SCHEMA PROJETS;

USE ROLE HELIORA_DCM_DEV_OWNER;
CREATE DCM PROJECT IF NOT EXISTS HELIORA_DEV   COMMENT = 'HELIORA - DEV';
USE ROLE HELIORA_DCM_STAGE_OWNER;
CREATE DCM PROJECT IF NOT EXISTS HELIORA_STAGE COMMENT = 'HELIORA - STAGE';
USE ROLE HELIORA_DCM_PROD_OWNER;
CREATE DCM PROJECT IF NOT EXISTS HELIORA_PROD  COMMENT = 'HELIORA - PROD';

-- Vérifications
USE ROLE ACCOUNTADMIN;
SHOW DCM PROJECTS IN SCHEMA PILOTAGE_DCM.PROJETS;
SHOW GRANTS OF ROLE HELIORA_TRANSFORMATION;   -- doit montrer SYSADMIN et ton utilisateur
