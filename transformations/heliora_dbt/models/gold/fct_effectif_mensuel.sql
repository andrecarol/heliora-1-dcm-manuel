-- =====================================================================
-- GOLD : fct_effectif_mensuel  (grain : collaborateur x mois)
-- ---------------------------------------------------------------------
-- Table de faits "photo périodique" (periodic snapshot, Kimball) : une
-- ligne par collaborateur présent au moins un jour dans le mois.
-- C'est elle qui permet un VRAI taux de turnover :
--     sorties de la période / effectif moyen de la période
-- (et non "sortis depuis toujours / embauchés depuis toujours").
--
-- Indicateurs ligne à ligne (drapeaux booléens) :
--   est_present_fin_mois : sous contrat le dernier jour du mois
--   est_entree_mois      : embauché ce mois-ci (d'après la date d'entrée,
--                          pas d'après un événement qui pourrait manquer)
--   est_sortie_mois      : sorti ce mois-ci
-- Convention : date_sortie = dernier jour travaillé.
--
-- Mesure SEMI-ADDITIVE : on n'additionne pas l'effectif de plusieurs
-- mois (3 photos de 10 personnes ne font pas 30 personnes).
-- =====================================================================
{{ config(
    post_hook = "{{ appliquer_masque_salaire('salaire_mensuel_brut') }}"
) }}

WITH mois AS (
    SELECT mois, mois_fin, jours_ouvres
    FROM {{ ref('dim_mois') }}
    WHERE mois <= CURRENT_DATE()
),

grille AS (
    -- Produit "mois x collaborateur" limité aux mois de présence
    SELECT
        m.mois,
        m.mois_fin,
        m.jours_ouvres,
        c.matricule,
        c.type_contrat,
        c.date_entree,
        c.date_sortie,
        c.motif_sortie,
        c.salaire_annuel_brut,
        -- date à laquelle on lit l'affectation : fin de mois, ou jour de sortie
        LEAST(m.mois_fin, COALESCE(c.date_sortie, m.mois_fin)) AS date_reference
    FROM mois AS m
    INNER JOIN {{ ref('slv_collaborateurs') }} AS c
            ON c.date_entree <= m.mois_fin
           AND (c.date_sortie IS NULL OR c.date_sortie >= m.mois)
)

SELECT
    g.mois,
    g.matricule,
    d.collaborateur_sk,
    d.agence_code,
    d.poste_code,
    g.type_contrat,
    (g.date_sortie IS NULL OR g.date_sortie > g.mois_fin)                  AS est_present_fin_mois,
    g.date_entree BETWEEN g.mois AND g.mois_fin                            AS est_entree_mois,
    COALESCE(g.date_sortie BETWEEN g.mois AND g.mois_fin, FALSE)           AS est_sortie_mois,
    IFF(g.date_sortie BETWEEN g.mois AND g.mois_fin, g.motif_sortie, NULL) AS motif_sortie,
    DATEDIFF(MONTH, g.date_entree, g.date_reference)                       AS anciennete_mois,
    g.jours_ouvres                                                         AS jours_ouvres_mois,
    ROUND(g.salaire_annuel_brut / 12, 0)::NUMBER(38, 0)                    AS salaire_mensuel_brut
FROM grille AS g
-- Jointure POINT-IN-TIME sur la dimension SCD2
LEFT JOIN {{ ref('dim_collaborateur_scd2') }} AS d
       ON d.matricule = g.matricule
      AND g.date_reference BETWEEN d.valide_du AND d.valide_au
