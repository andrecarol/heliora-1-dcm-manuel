-- =====================================================================
-- 10_socle / base_et_schemas.sql
-- ---------------------------------------------------------------------
-- Rôle : créer la base de l'environnement et l'architecture MÉDAILLON.
--
--   BRONZE      données brutes, telles que reçues (JSON du SIRH, de
--               l'application terrain, référentiels)      -> DCM + scripts
--   SILVER      données nettoyées, typées, normalisées     -> dbt
--   SNAPSHOTS   historique technique SCD2 (dbt snapshot)   -> dbt
--   GOLD        modèle en étoile Kimball, prêt pour la BI  -> dbt
--   AUDIT       lignes en échec des tests dbt (store_failures)
--   GOUVERNANCE tags et politiques de masquage             -> DCM
--   DBT_PROJETS objets natifs DBT PROJECT                  -> snow dbt deploy
--
-- Rappels DCM :
--   * DEFINE décrit l'ÉTAT VOULU. DCM calcule seul CREATE / ALTER / rien.
--   * Retirer un DEFINE = l'objet sera SUPPRIMÉ au prochain Deploy :
--     toujours lire le Plan avant de déployer.
-- =====================================================================

DEFINE DATABASE {{ base() }}
  DATA_RETENTION_TIME_IN_DAYS = {{ retention_jours }}
  COMMENT = 'HELIORA - installateur photovoltaique - donnees RH et chantiers - {{ environnement }}';

{#
  Boucle Jinja : un seul bloc pour tous les schémas.
  Ajouter un schéma = ajouter une ligne à la liste, sans dupliquer de SQL.
#}
{% set schemas = [
    ('BRONZE',      'Bronze : donnees brutes (JSON SIRH, application terrain, referentiels)'),
    ('SILVER',      'Silver : donnees nettoyees et normalisees (dbt)'),
    ('SNAPSHOTS',   'Historique technique SCD2 des fiches SIRH (dbt snapshot)'),
    ('GOLD',        'Gold : etoile Kimball RH et chantiers (dbt)'),
    ('AUDIT',       'Lignes en echec des tests dbt (store_failures)'),
    ('GOUVERNANCE', 'Tags et politiques de masquage'),
    ('DBT_PROJETS', 'Objets natifs DBT PROJECT')
] %}

{% for nom, commentaire in schemas %}
DEFINE SCHEMA {{ schema(nom) }}
  COMMENT = '{{ commentaire }}';
{% endfor %}
