{#
  =====================================================================
  generate_schema_name : surcharge de la macro dbt du même nom.
  ---------------------------------------------------------------------
  Par défaut, dbt écrit un modèle "+schema: GOLD" dans <profil>_GOLD
  (ex : SILVER_GOLD). Ici les schémas sont créés et sécurisés par DCM :
  on veut EXACTEMENT GOLD. dbt donne priorité aux macros du projet sur
  ses macros internes (global_project), d'où cette surcharge.

  Leçon retenue : si un dossier n'a pas de +schema (bloc oublié dans
  dbt_project.yml), le modèle retombe dans le schéma du profil (SILVER)
  et peut échouer faute de droits.
  =====================================================================
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
  {%- if custom_schema_name is none -%}
    {{ target.schema }}
  {%- else -%}
    {{ custom_schema_name | trim | upper }}
  {%- endif -%}
{%- endmacro %}
