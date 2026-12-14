-- =====================================================================
-- Test SINGULIER : la date de sortie du SIRH et le mouvement SORTIE
-- racontent la même histoire (même date, dans les deux sens).
-- Une incohérence fausserait le taux de turnover.
-- =====================================================================
WITH sorties_mouvements AS (
    SELECT matricule, date_effet
    FROM {{ ref('slv_mouvements') }}
    WHERE type_mouvement = 'SORTIE'
)
SELECT c.matricule, c.date_sortie AS date_sortie_sirh, s.date_effet AS date_sortie_mouvement
FROM {{ ref('slv_collaborateurs') }} AS c
FULL OUTER JOIN sorties_mouvements AS s ON s.matricule = c.matricule
WHERE (c.date_sortie IS NOT NULL OR s.date_effet IS NOT NULL)
  AND NOT EQUAL_NULL(c.date_sortie, s.date_effet)   -- EQUAL_NULL : NULL = NULL vaut vrai
