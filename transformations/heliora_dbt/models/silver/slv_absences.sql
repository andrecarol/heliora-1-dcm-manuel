-- =====================================================================
-- SILVER : slv_absences  (grain : une absence)
-- Le motif 'maladie' (casse incorrecte en Bronze) devient 'MALADIE'.
-- =====================================================================
SELECT
    ABSENCE_ID                                    AS absence_id,
    {{ code_normalise('MATRICULE') }}             AS matricule,
    {{ code_normalise('MOTIF') }}                 AS motif,
    DATE_DEBUT                                    AS date_debut,
    DATE_FIN                                      AS date_fin,
    DATEDIFF(DAY, DATE_DEBUT, DATE_FIN) + 1       AS nb_jours_calendaires,
    {{ code_normalise('MOTIF') }} IN ('MALADIE', 'ACCIDENT_TRAVAIL') AS est_absence_sante
FROM {{ source('bronze', 'RAW_ABSENCES') }}
QUALIFY ROW_NUMBER() OVER (PARTITION BY ABSENCE_ID ORDER BY CHARGE_LE DESC) = 1
