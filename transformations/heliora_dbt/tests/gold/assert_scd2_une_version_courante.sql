-- =====================================================================
-- Test SINGULIER : exactement UNE version courante par collaborateur.
-- =====================================================================
SELECT matricule, COUNT_IF(est_version_courante) AS nb_versions_courantes
FROM {{ ref('dim_collaborateur_scd2') }}
GROUP BY matricule
HAVING COUNT_IF(est_version_courante) <> 1
