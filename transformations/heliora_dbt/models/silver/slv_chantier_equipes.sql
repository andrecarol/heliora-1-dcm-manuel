-- =====================================================================
-- SILVER : slv_chantier_equipes  (grain : chantier x collaborateur)
-- Table d'association (relation N-N) issue du tableau JSON "equipe" :
-- un chantier a plusieurs intervenants, un intervenant plusieurs chantiers.
-- e.INDEX = position dans le tableau (0 = premier cité = chef de chantier).
-- =====================================================================
SELECT
    c.DOCUMENT:chantier_id::VARCHAR(20)        AS chantier_id,
    {{ code_normalise('e.VALUE::STRING') }}    AS matricule,
    e.INDEX = 0                                AS est_chef_de_chantier
FROM {{ derniere_version(source('bronze', 'RAW_CHANTIERS'), 'chantier_id') }} AS c,
     LATERAL FLATTEN(INPUT => c.DOCUMENT:equipe) AS e
