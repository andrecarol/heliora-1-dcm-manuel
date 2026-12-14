-- =====================================================================
-- 30_acces / acces_projet_dbt.sql
-- ---------------------------------------------------------------------
-- Rôle : autoriser le rôle de transformation à déployer l'objet natif
-- DBT PROJECT (commande "snow dbt deploy" ou déploiement depuis le
-- workspace) dans le schéma DBT_PROJETS.
--
-- Leçon retenue : sans ce schéma et ces droits, le déploiement échoue
-- avec "Schema ... does not exist or not authorized". Ils sont donc
-- présents dès l'étape 1, dans les TROIS environnements.
-- =====================================================================

GRANT USAGE ON SCHEMA {{ schema('DBT_PROJETS') }} TO ROLE HELIORA_TRANSFORMATION;
GRANT CREATE DBT PROJECT ON SCHEMA {{ schema('DBT_PROJETS') }} TO ROLE HELIORA_TRANSFORMATION;
