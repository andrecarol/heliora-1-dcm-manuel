-- =====================================================================
-- Test SINGULIER : chaque collaborateur du SIRH a un mouvement EMBAUCHE.
-- ---------------------------------------------------------------------
-- Pourquoi ? La dimension SCD2 est construite à partir des mouvements.
-- Un collaborateur sans embauche n'aurait aucune version : il
-- disparaîtrait des effectifs. (Leçon : une métrique "embauches" calculée
-- sur des événements incomplets sous-estime la réalité.)
-- Le test renvoie les collaborateurs fautifs ; 0 ligne = succès.
-- =====================================================================
SELECT c.matricule, c.date_entree
FROM {{ ref('slv_collaborateurs') }} AS c
LEFT JOIN {{ ref('slv_mouvements') }} AS m
       ON m.matricule = c.matricule
      AND m.type_mouvement = 'EMBAUCHE'
WHERE m.mouvement_id IS NULL
