-- =====================================================================
-- Test SINGULIER à SEUILS : signale les absences anormalement longues.
-- ---------------------------------------------------------------------
-- dbt compte les lignes renvoyées (n), puis, avec severity='error' :
--   1. error_if='>3' : si n > 3       -> ERROR (bloque les modèles en aval)
--   2. warn_if='>0'  : sinon, si n > 0 -> WARN (signalé, le build continue)
--   3. sinon                           -> PASS
-- Attention : avec severity='warn', dbt IGNORE error_if (jamais bloquant).
-- Avec les données de démo : 1 cas (H004, 115 jours) -> WARN.
-- Le seuil vient d'une variable de dbt_project.yml.
-- =====================================================================
{{ config(severity = 'error', error_if = '>3', warn_if = '>0') }}

SELECT absence_id, matricule, motif, date_debut, date_fin, nb_jours_calendaires
FROM {{ ref('slv_absences') }}
WHERE nb_jours_calendaires > {{ var('seuil_absence_longue_jours') }}
