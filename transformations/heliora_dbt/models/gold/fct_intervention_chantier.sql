-- =====================================================================
-- GOLD : fct_intervention_chantier  (grain : chantier x intervenant)
-- ---------------------------------------------------------------------
-- Table "pont" entre chantiers et collaborateurs. La puissance est
-- RÉPARTIE à parts égales entre les intervenants (kwc_attribues), pour
-- que la somme par collaborateur redonne bien le total installé
-- (vérifié par le test assert_kwc_reparti_integralement).
-- Le poste est celui du collaborateur le jour de fin du chantier.
-- =====================================================================
SELECT
    ch.chantier_id,
    e.matricule,
    d.collaborateur_sk,
    d.poste_code,
    ch.agence_code                                  AS agence_chantier,
    d.agence_code                                   AS agence_collaborateur,
    ch.mois,
    e.est_chef_de_chantier,
    ch.puissance_kwc / ch.nb_intervenants           AS kwc_attribues
FROM {{ ref('fct_chantier') }} AS ch
INNER JOIN {{ ref('slv_chantier_equipes') }} AS e ON e.chantier_id = ch.chantier_id
LEFT JOIN {{ ref('dim_collaborateur_scd2') }} AS d
       ON d.matricule = e.matricule
      AND ch.date_fin BETWEEN d.valide_du AND d.valide_au
