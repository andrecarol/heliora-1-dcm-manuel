-- =====================================================================
-- controles/20_verifier_couches.sql
-- ---------------------------------------------------------------------
-- Requêtes de vérification après "dbt build", à lancer dans une
-- worksheet. Elles montrent ce que chaque couche contient et illustrent
-- les points clés du projet (JSON aplati, SCD2, masquage, turnover).
-- =====================================================================
SET SUFFIXE = '_DEV';
USE ROLE HELIORA_TRANSFORMATION;
USE WAREHOUSE IDENTIFIER('HELIORA_WH_DBT' || $SUFFIXE);
USE DATABASE IDENTIFIER('HELIORA' || $SUFFIXE);

-- 1. Bronze -> Silver : le JSON est devenu des colonnes typées
SELECT DOCUMENT FROM BRONZE.RAW_SIRH_COLLABORATEURS LIMIT 1;
SELECT matricule, prenom, nom, type_contrat, date_entree, agence_code_sirh, salaire_annuel_brut
FROM SILVER.SLV_COLLABORATEURS ORDER BY matricule;

-- 2. Tableau JSON -> table d'association (3FN)
SELECT * FROM SILVER.SLV_CHANTIER_EQUIPES ORDER BY chantier_id;

-- 3. SCD2 métier : H002 a 3 versions (embauche, promotion, mutation)
SELECT matricule, agence_code, poste_code, mouvement_origine, valide_du, valide_au, est_version_courante
FROM GOLD.DIM_COLLABORATEUR_SCD2 WHERE matricule = 'H002' ORDER BY valide_du;

-- 4. Snapshot technique (après le 2e lot) : versions observées par dbt
SELECT matricule, type_contrat, salaire_annuel_brut, dbt_valid_from, dbt_valid_to
FROM SNAPSHOTS.SNAP_COLLABORATEURS WHERE matricule IN ('H006', 'H011') ORDER BY matricule, dbt_valid_from;

-- 5. Masquage : le même SELECT, avec le rôle métier -> salaires à NULL
USE ROLE HELIORA_LECTEUR_METIER;
USE WAREHOUSE IDENTIFIER('HELIORA_WH_ANALYSE' || $SUFFIXE);
SELECT mois, matricule, agence_code, salaire_mensuel_brut
FROM GOLD.FCT_EFFECTIF_MENSUEL WHERE mois = '2026-10-01' ORDER BY matricule;

-- 6. Turnover annuel 2025 par agence (définition RH : sorties / effectif moyen)
USE ROLE HELIORA_LECTEUR_RH;
SELECT agence_code,
       COUNT_IF(est_sortie_mois)                                        AS sorties_2025,
       ROUND(COUNT_IF(est_present_fin_mois) / COUNT(DISTINCT mois), 2)  AS effectif_moyen_2025,
       ROUND(100 * DIV0(COUNT_IF(est_sortie_mois),
                        COUNT_IF(est_present_fin_mois) / COUNT(DISTINCT mois)), 1) AS turnover_pct
FROM GOLD.FCT_EFFECTIF_MENSUEL
WHERE YEAR(mois) = 2025
GROUP BY agence_code ORDER BY agence_code;

-- 7. Lignes en échec conservées par les tests (store_failures)
USE ROLE HELIORA_TRANSFORMATION;
SHOW TABLES IN SCHEMA AUDIT;
