-- =====================================================================
-- GOLD : dim_calendrier  (grain : un jour)
-- ---------------------------------------------------------------------
-- Dimension date classique de Kimball, générée sans table source :
--   GENERATOR(ROWCOUNT => n) produit n lignes vides ;
--   ROW_NUMBER() donne 0, 1, 2... sans trou (SEQ4() peut en avoir).
-- Bornes : variables du dbt_project.yml.
-- Simplification assumée : jours ouvrés = lundi à vendredi (les jours
-- fériés pourraient venir d'un seed).
-- =====================================================================
{% set debut = var('date_debut_calendrier') %}
{% set fin = var('date_fin_calendrier') %}

WITH jours AS (
    SELECT DATEADD(DAY, ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1, '{{ debut }}'::DATE) AS date_jour
    FROM TABLE(GENERATOR(ROWCOUNT => 4000))
)
SELECT
    date_jour,
    DATE_TRUNC(MONTH, date_jour)::DATE    AS mois,
    YEAR(date_jour)                       AS annee,
    QUARTER(date_jour)                    AS trimestre,
    DAYOFWEEKISO(date_jour)               AS jour_semaine_iso,   -- 1 = lundi
    DAYOFWEEKISO(date_jour) <= 5          AS est_jour_ouvre
FROM jours
WHERE date_jour <= '{{ fin }}'::DATE
