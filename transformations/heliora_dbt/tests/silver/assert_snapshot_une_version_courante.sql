-- =====================================================================
-- Test SINGULIER sur le snapshot : une seule version ouverte
-- (dbt_valid_to IS NULL) par matricule.
-- =====================================================================
SELECT matricule, COUNT(*) AS nb_versions_ouvertes
FROM {{ ref('snap_collaborateurs') }}
WHERE dbt_valid_to IS NULL
GROUP BY matricule
HAVING COUNT(*) > 1
