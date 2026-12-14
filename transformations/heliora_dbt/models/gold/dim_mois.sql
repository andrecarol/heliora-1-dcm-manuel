-- =====================================================================
-- GOLD : dim_mois  (grain : un mois)
-- Dimension CONFORME : partagée par les faits mensuels (effectif,
-- absences, chantiers) pour pouvoir les croiser sur le même axe temps.
-- =====================================================================
SELECT
    mois,
    LAST_DAY(mois)                      AS mois_fin,
    MIN(annee)                          AS annee,
    MIN(trimestre)                      AS trimestre,
    TO_CHAR(mois, 'YYYY-MM')            AS libelle_mois,
    COUNT_IF(est_jour_ouvre)            AS jours_ouvres
FROM {{ ref('dim_calendrier') }}
GROUP BY mois
