-- =====================================================================
-- GOLD : dim_collaborateur_scd2  (grain : une VERSION d'affectation)
-- ---------------------------------------------------------------------
-- SCD de type 2 "métier" : une nouvelle version à chaque EMBAUCHE,
-- PROMOTION ou MUTATION, à sa DATE D'EFFET.
--   valide_du  = date d'effet du mouvement
--   valide_au  = veille du mouvement suivant (LEAD), sinon date de
--                sortie, sinon 9999-12-31 (version ouverte)
-- Cette dimension permet la jointure "point-in-time" : quelle était
-- l'agence de H002 au 31 juillet 2026 ? -> Lyon ; au 31 août -> Montpellier.
-- collaborateur_sk : clé de substitution (MD5 de matricule + date d'effet).
-- =====================================================================
WITH versions AS (
    SELECT
        matricule,
        mouvement_id,
        type_mouvement,
        date_effet,
        agence_code,
        poste_code,
        LEAD(date_effet) OVER (PARTITION BY matricule ORDER BY date_effet, mouvement_id) AS debut_version_suivante
    FROM {{ ref('slv_mouvements') }}
    WHERE type_mouvement IN ('EMBAUCHE', 'PROMOTION', 'MUTATION')
)
SELECT
    MD5(v.matricule || '|' || TO_CHAR(v.date_effet, 'YYYY-MM-DD'))           AS collaborateur_sk,
    v.matricule,
    c.prenom,
    c.nom,
    v.agence_code,
    v.poste_code,
    v.type_mouvement                                                         AS mouvement_origine,
    v.date_effet                                                             AS valide_du,
    COALESCE(DATEADD(DAY, -1, v.debut_version_suivante), c.date_sortie, '9999-12-31'::DATE) AS valide_au,
    v.debut_version_suivante IS NULL                                         AS est_version_courante
FROM versions AS v
INNER JOIN {{ ref('slv_collaborateurs') }} AS c
        ON c.matricule = v.matricule
