-- =====================================================================
-- SILVER : slv_agences  (grain : une ligne par agence)
-- Nettoyage du référentiel : codes en majuscules, noms harmonisés
-- (' Lyon ' -> 'Lyon', 'bordeaux' -> 'Bordeaux'), dernière version gardée.
-- =====================================================================
SELECT
    {{ code_normalise('AGENCE_CODE') }}  AS agence_code,
    INITCAP(TRIM(AGENCE_NOM))            AS agence_nom,
    TRIM(REGION)                         AS region,
    OUVERTE_LE                           AS ouverte_le
FROM {{ source('bronze', 'RAW_AGENCES') }}
QUALIFY ROW_NUMBER() OVER (PARTITION BY {{ code_normalise('AGENCE_CODE') }} ORDER BY CHARGE_LE DESC) = 1
