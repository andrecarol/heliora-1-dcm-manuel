-- =====================================================================
-- 20_bronze / tables_brutes.sql
-- ---------------------------------------------------------------------
-- Rôle : définir les "contrats d'interface" de la couche Bronze, c'est-
-- à-dire la forme EXACTE dans laquelle les sources déposent leurs données.
--
-- Deux styles cohabitent, comme dans une vraie entreprise :
--   * flux JSON (VARIANT) : le SIRH et l'application terrain envoient des
--     documents imbriqués. On les garde intacts ; dbt les "aplatit".
--   * flux tabulaires : référentiel des agences, mouvements, absences.
--
-- Colonnes techniques communes :
--   LOT_ID      identifiant du lot de chargement (rejouabilité)
--   CHARGE_LE   horodatage du chargement (fraîcheur des sources dbt)
-- =====================================================================

-- Référentiel des agences (fichier maintenu par la direction des opérations)
DEFINE TABLE {{ schema('BRONZE') }}.RAW_AGENCES (
  AGENCE_CODE   VARCHAR(10)   NOT NULL,
  AGENCE_NOM    VARCHAR(100),
  REGION        VARCHAR(100),
  OUVERTE_LE    DATE,
  LOT_ID        VARCHAR(30),
  CHARGE_LE     TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Referentiel des agences HELIORA';

-- Export JSON du SIRH : une fiche collaborateur par ligne.
-- Le JSON contient l'identité, le contrat, l'affectation et un TABLEAU
-- d'habilitations (électrique, travail en hauteur, QualiPV...).
DEFINE TABLE {{ schema('BRONZE') }}.RAW_SIRH_COLLABORATEURS (
  LOT_ID        VARCHAR(30)   NOT NULL,
  SOURCE        VARCHAR(50),
  DOCUMENT      VARIANT,
  CHARGE_LE     TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
{% if activer_qualite %}DATA_METRIC_SCHEDULE = 'TRIGGER_ON_CHANGES'   -- mesure qualite a chaque modification{% endif %}
COMMENT = 'Fiches collaborateurs exportees du SIRH (JSON)';

-- Mouvements RH : source de vérité de l'HISTORIQUE métier
-- (embauche, promotion, mutation, sortie) avec leur date d'effet.
DEFINE TABLE {{ schema('BRONZE') }}.RAW_MOUVEMENTS (
  MOUVEMENT_ID  NUMBER        NOT NULL,
  MATRICULE     VARCHAR(10)   NOT NULL,
  TYPE_MOUVEMENT VARCHAR(20),
  DATE_EFFET    DATE,
  AGENCE_CODE   VARCHAR(10),
  POSTE_CODE    VARCHAR(30),
  LOT_ID        VARCHAR(30),
  CHARGE_LE     TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
{% if activer_qualite %}DATA_METRIC_SCHEDULE = 'TRIGGER_ON_CHANGES'   -- mesure qualite a chaque modification{% endif %}
COMMENT = 'Mouvements RH avec date d effet';

-- Absences déclarées (arrêts, congés, formations)
DEFINE TABLE {{ schema('BRONZE') }}.RAW_ABSENCES (
  ABSENCE_ID    NUMBER        NOT NULL,
  MATRICULE     VARCHAR(10)   NOT NULL,
  MOTIF         VARCHAR(30),
  DATE_DEBUT    DATE,
  DATE_FIN      DATE,
  LOT_ID        VARCHAR(30),
  CHARGE_LE     TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Absences des collaborateurs';

-- Comptes rendus de chantier envoyés par l'application terrain (JSON),
-- avec le TABLEAU des matricules de l'équipe d'installation.
DEFINE TABLE {{ schema('BRONZE') }}.RAW_CHANTIERS (
  LOT_ID        VARCHAR(30)   NOT NULL,
  SOURCE        VARCHAR(50),
  DOCUMENT      VARIANT,
  CHARGE_LE     TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Chantiers termines remontes par l application terrain (JSON)';
