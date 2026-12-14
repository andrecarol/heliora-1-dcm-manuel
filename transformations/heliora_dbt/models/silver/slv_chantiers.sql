-- =====================================================================
-- SILVER : slv_chantiers  (grain : un chantier)
-- La dernière version du compte rendu fait foi : CH-26-005, "EN_COURS"
-- dans le lot de juin, devient "TERMINE" avec le lot de novembre.
-- L'équipe (tableau JSON) est normalisée dans slv_chantier_equipes.
-- =====================================================================
SELECT
    DOCUMENT:chantier_id::VARCHAR(20)                         AS chantier_id,
    {{ code_normalise('DOCUMENT:agence::STRING') }}           AS agence_code,
    {{ code_normalise('DOCUMENT:statut::STRING') }}           AS statut,
    DOCUMENT:date_fin::DATE                                   AS date_fin,
    {{ code_normalise('DOCUMENT:client:type::STRING') }}      AS type_client,
    DOCUMENT:client:code_postal::VARCHAR(5)                   AS code_postal,
    DOCUMENT:installation:puissance_kwc::NUMBER(8, 2)         AS puissance_kwc,
    DOCUMENT:installation:nb_panneaux::NUMBER(6, 0)           AS nb_panneaux,
    DOCUMENT:montant_ht::NUMBER(12, 2)                        AS montant_ht,
    ARRAY_SIZE(DOCUMENT:equipe)                               AS nb_intervenants
FROM {{ derniere_version(source('bronze', 'RAW_CHANTIERS'), 'chantier_id') }}
