-- =====================================================================
-- Test SINGULIER : deux versions d'un même collaborateur ne se
-- chevauchent jamais. Sinon, la jointure point-in-time renverrait
-- DEUX lignes et l'effectif serait compté deux fois.
-- =====================================================================
SELECT a.matricule, a.valide_du, a.valide_au, b.valide_du AS autre_debut, b.valide_au AS autre_fin
FROM {{ ref('dim_collaborateur_scd2') }} AS a
INNER JOIN {{ ref('dim_collaborateur_scd2') }} AS b
        ON a.matricule = b.matricule
       AND a.collaborateur_sk <> b.collaborateur_sk
       AND a.valide_du <= b.valide_au
       AND b.valide_du <= a.valide_au
