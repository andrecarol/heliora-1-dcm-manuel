-- =====================================================================
-- Test SINGULIER de RÉCONCILIATION : l'effectif du mois en cours,
-- calculé par la table de faits, est égal au nombre de collaborateurs
-- présents d'après le SIRH. Un écart révèle une jointure qui duplique
-- ou qui perd des lignes.
-- =====================================================================
WITH fait AS (
    SELECT COUNT_IF(est_present_fin_mois) AS effectif
    FROM {{ ref('fct_effectif_mensuel') }}
    WHERE mois = DATE_TRUNC(MONTH, CURRENT_DATE())
),
sirh AS (
    SELECT COUNT(*) AS effectif
    FROM {{ ref('slv_collaborateurs') }}
    WHERE date_entree <= LAST_DAY(CURRENT_DATE())
      AND (date_sortie IS NULL OR date_sortie > LAST_DAY(CURRENT_DATE()))
)
SELECT fait.effectif AS effectif_fait, sirh.effectif AS effectif_sirh
FROM fait CROSS JOIN sirh
WHERE fait.effectif <> sirh.effectif
