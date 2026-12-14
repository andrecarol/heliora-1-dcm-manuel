-- =====================================================================
-- Test SINGULIER en sévérité WARN : signale les absences anormalement
-- longues, SANS bloquer le pipeline.
-- ---------------------------------------------------------------------
--   severity='warn' : le test s'affiche en WARN, le build continue ;
--   error_if='>3'   : au-delà de 3 cas, il redevient bloquant (ERROR).
-- Avec les données de démo : 1 cas (H004, 115 jours) -> WARN.
-- Le seuil vient d'une variable de dbt_project.yml.
-- =====================================================================
{{ config(severity = 'warn', error_if = '>3', warn_if = '>0') }}

SELECT absence_id, matricule, motif, date_debut, date_fin, nb_jours_calendaires
FROM {{ ref('slv_absences') }}
WHERE nb_jours_calendaires > {{ var('seuil_absence_longue_jours') }}
