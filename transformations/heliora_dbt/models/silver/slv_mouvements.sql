-- =====================================================================
-- SILVER : slv_mouvements  (grain : un mouvement RH)
-- Source de vérité de l'HISTORIQUE métier : chaque ligne donne
-- l'affectation (agence, poste) valable à partir de DATE_EFFET.
-- =====================================================================
SELECT
    MOUVEMENT_ID                                 AS mouvement_id,
    {{ code_normalise('MATRICULE') }}            AS matricule,
    {{ code_normalise('TYPE_MOUVEMENT') }}       AS type_mouvement,
    DATE_EFFET                                   AS date_effet,
    {{ code_normalise('AGENCE_CODE') }}          AS agence_code,
    {{ code_normalise('POSTE_CODE') }}           AS poste_code,
    LOT_ID                                       AS lot_id
FROM {{ source('bronze', 'RAW_MOUVEMENTS') }}
QUALIFY ROW_NUMBER() OVER (PARTITION BY MOUVEMENT_ID ORDER BY CHARGE_LE DESC) = 1
