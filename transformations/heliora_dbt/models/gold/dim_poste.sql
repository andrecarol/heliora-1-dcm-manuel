-- =====================================================================
-- GOLD : dim_poste  (grain : un poste) - issue du seed ref_postes
-- =====================================================================
SELECT poste_code, poste_libelle, famille_poste, est_poste_terrain
FROM {{ ref('ref_postes') }}
