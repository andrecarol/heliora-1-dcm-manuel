-- =====================================================================
-- GOLD : fct_absence_mensuelle  (grain : absence x mois)
-- ---------------------------------------------------------------------
-- Une absence à cheval sur avril et mai est découpée en deux lignes :
-- chaque mois reçoit SES jours ouvrés. Sinon, le taux d'absentéisme de
-- mai serait sous-estimé et celui d'avril surestimé.
-- L'agence est celle du collaborateur au premier jour d'absence.
-- =====================================================================
SELECT
    a.absence_id,
    cal.mois,
    a.matricule,
    d.agence_code,
    a.motif,
    a.est_absence_sante,
    COUNT_IF(cal.est_jour_ouvre)  AS jours_ouvres_absents,
    COUNT(*)                      AS jours_calendaires_absents
FROM {{ ref('slv_absences') }} AS a
INNER JOIN {{ ref('dim_calendrier') }} AS cal
        ON cal.date_jour BETWEEN a.date_debut AND a.date_fin
LEFT JOIN {{ ref('dim_collaborateur_scd2') }} AS d
       ON d.matricule = a.matricule
      AND a.date_debut BETWEEN d.valide_du AND d.valide_au
GROUP BY a.absence_id, cal.mois, a.matricule, d.agence_code, a.motif, a.est_absence_sante
