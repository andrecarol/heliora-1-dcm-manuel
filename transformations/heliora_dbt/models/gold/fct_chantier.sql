-- =====================================================================
-- GOLD : fct_chantier  (grain : un chantier TERMINÉ)
-- Faits additifs : puissance installée (kWc), montant HT, panneaux.
-- =====================================================================
SELECT
    chantier_id,
    agence_code,
    DATE_TRUNC(MONTH, date_fin)::DATE  AS mois,
    date_fin,
    type_client,
    puissance_kwc,
    nb_panneaux,
    montant_ht,
    nb_intervenants
FROM {{ ref('slv_chantiers') }}
WHERE statut = 'TERMINE'
