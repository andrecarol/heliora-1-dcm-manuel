{#
  Test GÉNÉRIQUE maison : réutilisable sur n'importe quelle colonne,
  depuis un fichier .yml :   data_tests: [strictement_positif]
  Un test dbt échoue s'il renvoie au moins une ligne.
  Ici : toute valeur <= 0 est une anomalie (NULL est contrôlé à part,
  avec not_null).
#}
{% test strictement_positif(model, column_name) %}
SELECT *
FROM {{ model }}
WHERE {{ column_name }} <= 0
{% endtest %}
