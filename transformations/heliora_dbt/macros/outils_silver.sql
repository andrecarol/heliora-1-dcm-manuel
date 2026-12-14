{#
  =====================================================================
  Macros utilitaires de la couche Silver
  ---------------------------------------------------------------------
  Une macro dbt est une "fonction" Jinja : elle génère du SQL. On évite
  ainsi de répéter la même expression dans plusieurs modèles.
  =====================================================================
#}

{# Code normalisé : ' lyo ' -> 'LYO' (NULLIF : une chaîne vide devient NULL) #}
{% macro code_normalise(expression) -%}
  NULLIF(UPPER(TRIM({{ expression }})), '')
{%- endmacro %}

{# E-mail normalisé : ' Mehdi.B@Heliora.example ' -> 'mehdi.b@heliora.example' #}
{% macro email_normalise(expression) -%}
  NULLIF(LOWER(TRIM({{ expression }})), '')
{%- endmacro %}

{#
  derniere_version : garde, pour chaque clé métier d'un flux JSON, le
  DERNIER document reçu (le plus récent CHARGE_LE). Le SIRH envoie des
  exports "delta" : une fiche peut donc exister dans plusieurs lots.
    relation : la table Bronze (via source())
    cle_json : le chemin de la clé dans le document, ex : 'matricule'
  QUALIFY filtre sur le résultat d'une fonction de fenêtre (Snowflake).
#}
{% macro derniere_version(relation, cle_json) -%}
  (
    SELECT *
    FROM {{ relation }}
    QUALIFY ROW_NUMBER() OVER (
      PARTITION BY DOCUMENT:{{ cle_json }}::STRING
      ORDER BY CHARGE_LE DESC, LOT_ID DESC
    ) = 1
  )
{%- endmacro %}
