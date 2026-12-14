{#
  =====================================================================
  sources/macros/nommage.sql  (dossier NATIF de DCM)
  ---------------------------------------------------------------------
  Macros Jinja globales, utilisables dans tous les fichiers de
  sources/definitions. Elles centralisent les conventions de nommage :
  renommer un entrepôt ou une base se fait ici, à un seul endroit.

  Rappel : "suffixe" vaut _DEV, _STAGE ou _PROD selon la cible choisie
  au moment du Plan / Deploy (voir manifest.yml).
  =====================================================================
#}

{# Base de l'environnement : base() -> HELIORA_DEV #}
{% macro base() -%}
{{ base_prefixe }}{{ suffixe }}
{%- endmacro %}

{# Schéma entièrement qualifié (DCM l'exige) : schema('GOLD') -> HELIORA_DEV.GOLD #}
{% macro schema(nom) -%}
{{ base() }}.{{ nom }}
{%- endmacro %}

{# Entrepôt : entrepot('DBT') -> HELIORA_WH_DBT_DEV #}
{% macro entrepot(usage) -%}
{{ base_prefixe }}_WH_{{ usage }}{{ suffixe }}
{%- endmacro %}

{# Rôle de base de données : role_base('LECTEUR') -> HELIORA_DEV.LECTEUR #}
{% macro role_base(nom) -%}
{{ base() }}.{{ nom }}
{%- endmacro %}
