{#
  Test GÉNÉRIQUE maison : une date de fin ne précède jamais la date de début.
  Utilisation dans un .yml, sur la colonne de début :
      - periode_valide:
          colonne_fin: date_sortie
  Une fin NULL (période ouverte) est acceptée.
#}
{% test periode_valide(model, column_name, colonne_fin) %}
SELECT *
FROM {{ model }}
WHERE {{ colonne_fin }} IS NOT NULL
  AND {{ colonne_fin }} < {{ column_name }}
{% endtest %}
