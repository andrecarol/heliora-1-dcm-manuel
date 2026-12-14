-- =====================================================================
-- GOLD : fct_habilitation  (grain : collaborateur x habilitation)
-- ---------------------------------------------------------------------
-- Statut calculé au moment du build :
--   EXPIREE       date d'expiration dépassée
--   A_RENOUVELER  expire dans moins de N jours (variable dbt)
--   VALIDE        sinon
-- Question type : "combien de techniciens actifs ont une habilitation
-- électrique expirée ?" (sécurité des chantiers).
-- =====================================================================
SELECT
    h.matricule,
    h.habilitation_code,
    r.habilitation_libelle,
    r.obligatoire_terrain,
    d.agence_code,
    d.poste_code,
    h.obtenue_le,
    h.expire_le,
    CASE
        WHEN h.expire_le < CURRENT_DATE() THEN 'EXPIREE'
        WHEN h.expire_le < DATEADD(DAY, {{ var('delai_alerte_habilitation_jours') }}, CURRENT_DATE()) THEN 'A_RENOUVELER'
        ELSE 'VALIDE'
    END                                                         AS statut_habilitation,
    (c.date_sortie IS NULL OR c.date_sortie >= CURRENT_DATE())  AS est_collaborateur_actif
FROM {{ ref('slv_habilitations') }} AS h
INNER JOIN {{ ref('slv_collaborateurs') }} AS c ON c.matricule = h.matricule
LEFT JOIN {{ ref('ref_habilitations') }} AS r ON r.habilitation_code = h.habilitation_code
LEFT JOIN {{ ref('dim_collaborateur_scd2') }} AS d
       ON d.matricule = h.matricule
      AND d.est_version_courante
