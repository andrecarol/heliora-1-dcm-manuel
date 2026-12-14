-- =====================================================================
-- Test SINGULIER : la puissance répartie entre les intervenants redonne
-- exactement la puissance du chantier (tolérance d'arrondi 0,01 kWc).
-- =====================================================================
SELECT ch.chantier_id, ch.puissance_kwc, SUM(i.kwc_attribues) AS kwc_repartis
FROM {{ ref('fct_chantier') }} AS ch
LEFT JOIN {{ ref('fct_intervention_chantier') }} AS i ON i.chantier_id = ch.chantier_id
GROUP BY ch.chantier_id, ch.puissance_kwc
HAVING ABS(ch.puissance_kwc - COALESCE(SUM(i.kwc_attribues), 0)) > 0.01
