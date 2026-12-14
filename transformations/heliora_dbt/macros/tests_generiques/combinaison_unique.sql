{#
  Test GÉNÉRIQUE maison : unicité d'un GROUPE de colonnes (le grain d'une
  table de faits). Équivalent maison de dbt_utils.unique_combination_of_columns,
  sans dépendance à un package. Se déclare au niveau du MODÈLE :
      data_tests:
        - combinaison_unique:
            colonnes: [matricule, mois]
  La boucle Jinja "join" assemble la liste : matricule, mois
#}
{% test combinaison_unique(model, colonnes) %}
SELECT {{ colonnes | join(', ') }}, COUNT(*) AS nb_lignes
FROM {{ model }}
GROUP BY {{ colonnes | join(', ') }}
HAVING COUNT(*) > 1
{% endtest %}
