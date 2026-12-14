-- =====================================================================
-- SILVER : slv_collaborateurs  (grain : une ligne par collaborateur)
-- ---------------------------------------------------------------------
-- 1. derniere_version() garde la fiche SIRH la plus récente par matricule
--    (le SIRH envoie des exports delta : une fiche peut être dans 2 lots).
-- 2. On "aplatit" les objets JSON imbriqués : DOCUMENT:contrat:type
--    se lit "dans DOCUMENT, l'objet contrat, la clé type". ::TYPE convertit.
-- 3. Les habilitations (tableau JSON) sont traitées à part dans
--    slv_habilitations : une table par entité = 3e forme normale.
-- 4. Post-hook : le salaire est MASQUÉ pour les rôles non autorisés.
-- =====================================================================
{{ config(
    post_hook = "{{ appliquer_masque_salaire('salaire_annuel_brut') }}"
) }}

SELECT
    DOCUMENT:matricule::VARCHAR(10)                         AS matricule,
    TRIM(DOCUMENT:identite:prenom::STRING)                  AS prenom,
    UPPER(TRIM(DOCUMENT:identite:nom::STRING))              AS nom,
    {{ email_normalise('DOCUMENT:identite:email::STRING') }} AS email,
    {{ code_normalise('DOCUMENT:contrat:type::STRING') }}   AS type_contrat,
    DOCUMENT:contrat:date_entree::DATE                      AS date_entree,
    DOCUMENT:contrat:date_sortie::DATE                      AS date_sortie,    -- JSON null -> NULL
    {{ code_normalise('DOCUMENT:contrat:motif_sortie::STRING') }} AS motif_sortie,
    -- NUMBER(38,0) : même type que la politique de masquage (VAL NUMBER)
    DOCUMENT:contrat:salaire_annuel_brut::NUMBER(38, 0)     AS salaire_annuel_brut,
    DOCUMENT:contrat:temps_travail::NUMBER(3, 2)            AS temps_travail,  -- 1.00 = temps plein
    {{ code_normalise('DOCUMENT:affectation:agence::STRING') }} AS agence_code_sirh,
    {{ code_normalise('DOCUMENT:affectation:poste::STRING') }}  AS poste_code_sirh,
    LOT_ID                                                  AS lot_id,
    CHARGE_LE                                               AS charge_le
FROM {{ derniere_version(source('bronze', 'RAW_SIRH_COLLABORATEURS'), 'matricule') }}
