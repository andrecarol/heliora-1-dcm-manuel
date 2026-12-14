-- =====================================================================
-- SILVER : slv_habilitations  (grain : collaborateur x habilitation)
-- ---------------------------------------------------------------------
-- LATERAL FLATTEN "déplie" le tableau JSON habilitations[] : une fiche
-- avec 2 habilitations produit 2 lignes. h.VALUE est l'élément courant.
-- Une fiche avec un tableau vide ([]) ne produit aucune ligne.
-- =====================================================================
SELECT
    f.DOCUMENT:matricule::VARCHAR(10)                       AS matricule,
    {{ code_normalise('h.VALUE:code::STRING') }}            AS habilitation_code,
    h.VALUE:obtenue_le::DATE                                AS obtenue_le,
    h.VALUE:expire_le::DATE                                 AS expire_le
FROM {{ derniere_version(source('bronze', 'RAW_SIRH_COLLABORATEURS'), 'matricule') }} AS f,
     LATERAL FLATTEN(INPUT => f.DOCUMENT:habilitations) AS h
