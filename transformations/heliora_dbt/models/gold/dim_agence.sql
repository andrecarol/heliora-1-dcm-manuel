-- =====================================================================
-- GOLD : dim_agence  (grain : une agence)
-- Ce modèle a un CONTRAT dbt (gold.yml, contract: enforced) : dbt
-- vérifie AVANT de créer la table que les colonnes et leurs types sont
-- exactement ceux promis aux consommateurs (BI, vue sémantique).
-- =====================================================================
SELECT
    agence_code::VARCHAR(10)    AS agence_code,
    agence_nom::VARCHAR(100)    AS agence_nom,
    region::VARCHAR(100)        AS region,
    ouverte_le::DATE            AS ouverte_le
FROM {{ ref('slv_agences') }}
