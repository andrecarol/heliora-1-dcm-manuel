-- =====================================================================
-- 50_qualite / attentes_bronze.sql
-- ---------------------------------------------------------------------
-- Rôle : contrôles qualité NATIFS Snowflake (Data Metric Functions) dès
-- l'arrivée des données en Bronze, AVANT dbt.
--
-- Différence avec les tests dbt :
--   * une DMF SURVEILLE la table en continu et signale les violations,
--     mais ne bloque ni le chargement, ni dbt ;
--   * un test dbt BLOQUE la suite du build (sévérité error).
-- Les deux sont complémentaires.
--
-- Les DMF exigent l'édition Enterprise : tout le fichier est conditionné
-- par activer_qualite (false par défaut). Si true : exécuter d'abord
-- amorcage/01_qualite_optionnelle.sql.
-- =====================================================================

{% if activer_qualite %}

-- DMF personnalisée : nombre de fiches SIRH avec un salaire nul ou négatif.
DEFINE DATA METRIC FUNCTION {{ schema('GOUVERNANCE') }}.NB_SALAIRES_NON_POSITIFS(
  T TABLE(DOCUMENT VARIANT)
)
RETURNS NUMBER
AS
$$
  SELECT COUNT_IF(DOCUMENT:contrat:salaire_annuel_brut::NUMBER <= 0) FROM T
$$;

ATTACH DATA METRIC FUNCTION {{ schema('GOUVERNANCE') }}.NB_SALAIRES_NON_POSITIFS
  TO TABLE {{ schema('BRONZE') }}.RAW_SIRH_COLLABORATEURS ON (DOCUMENT)
  EXPECTATION SALAIRES_STRICTEMENT_POSITIFS (VALUE = 0);

-- DMF système : aucun mouvement sans matricule.
ATTACH DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT
  TO TABLE {{ schema('BRONZE') }}.RAW_MOUVEMENTS ON (MATRICULE)
  EXPECTATION MOUVEMENTS_AVEC_MATRICULE (VALUE = 0);

{% endif %}
