-- =====================================================================
-- GOLD : mart_pilotage_rh_mensuel  (grain : agence x mois)
-- ---------------------------------------------------------------------
-- Table AGRÉGÉE prête pour un tableau de bord. C'est aussi une table de
-- faits (grain plus grossier). Limite : chaque nouvel axe d'analyse
-- (poste, type de contrat...) demande une nouvelle table agrégée.
-- L'étape 3 remplace cette approche par une VUE SÉMANTIQUE.
--
-- Taux d'absentéisme = jours ouvrés d'absence santé / jours ouvrés
-- théoriques des présents (définition validée avec la DRH).
-- =====================================================================
WITH effectif AS (
    SELECT agence_code, mois,
           COUNT_IF(est_present_fin_mois)                           AS effectif_fin_mois,
           COUNT_IF(est_entree_mois)                                AS embauches,
           COUNT_IF(est_sortie_mois)                                AS sorties,
           SUM(IFF(est_present_fin_mois, jours_ouvres_mois, 0))     AS jours_ouvres_theoriques
    FROM {{ ref('fct_effectif_mensuel') }}
    GROUP BY agence_code, mois
),
absences AS (
    SELECT agence_code, mois, SUM(IFF(est_absence_sante, jours_ouvres_absents, 0)) AS jours_absence_sante
    FROM {{ ref('fct_absence_mensuelle') }}
    GROUP BY agence_code, mois
),
chantiers AS (
    SELECT agence_code, mois, COUNT(*) AS nb_chantiers, SUM(puissance_kwc) AS kwc_installes
    FROM {{ ref('fct_chantier') }}
    GROUP BY agence_code, mois
)
SELECT
    e.agence_code,
    e.mois,
    e.effectif_fin_mois,
    e.embauches,
    e.sorties,
    COALESCE(a.jours_absence_sante, 0)                                   AS jours_absence_sante,
    ROUND(DIV0(COALESCE(a.jours_absence_sante, 0), e.jours_ouvres_theoriques), 4) AS taux_absenteisme,
    COALESCE(c.nb_chantiers, 0)                                          AS nb_chantiers,
    COALESCE(c.kwc_installes, 0)                                         AS kwc_installes
FROM effectif AS e
LEFT JOIN absences  AS a ON a.agence_code = e.agence_code AND a.mois = e.mois
LEFT JOIN chantiers AS c ON c.agence_code = e.agence_code AND c.mois = e.mois
