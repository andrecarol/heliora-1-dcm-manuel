-- =====================================================================
-- 10_socle / entrepots.sql
-- ---------------------------------------------------------------------
-- Rôle : un entrepôt (warehouse) par usage, pour suivre les coûts
-- séparément et dimensionner chaque charge :
--   CHARGEMENT -> scripts d'ingestion Bronze   (rôle HELIORA_CHARGEMENT)
--   DBT        -> transformations dbt          (rôle HELIORA_TRANSFORMATION)
--   ANALYSE    -> BI, worksheets, Cortex Analyst (rôles lecteurs)
-- Les tailles viennent du manifest (SMALL pour dbt en PROD).
-- =====================================================================

{% set entrepots = [
    ('CHARGEMENT', taille_wh_chargement, 'Chargement des flux bruts en Bronze'),
    ('DBT',        taille_wh_dbt,        'Transformations dbt Silver et Gold'),
    ('ANALYSE',    taille_wh_analyse,    'Requetes analytiques RH et Cortex Analyst')
] %}

{% for usage, taille, commentaire in entrepots %}
DEFINE WAREHOUSE {{ entrepot(usage) }}
  WAREHOUSE_SIZE = '{{ taille }}'
  AUTO_SUSPEND = {{ mise_en_veille_s }}   -- mise en veille = pas de crédits consommés
  AUTO_RESUME = TRUE                      -- redémarre à la première requête
  INITIALLY_SUSPENDED = TRUE              -- ne consomme rien à la création
  COMMENT = '{{ commentaire }} - {{ environnement }}';
{% endfor %}
