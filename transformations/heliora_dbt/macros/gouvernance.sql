{#
  =====================================================================
  appliquer_masque_salaire
  ---------------------------------------------------------------------
  Pose la politique de masquage définie par DCM (GOUVERNANCE.MASQUE_SALAIRE)
  sur une colonne de salaire. Utilisée en POST-HOOK : dbt recrée la table
  à chaque build, la politique doit donc être reposée à chaque fois.

  {{ this }}           : la table que le modèle vient de créer
  {{ this.database }}  : HELIORA_DEV / _STAGE / _PROD selon la cible
  Prérequis : privilège APPLY MASKING POLICY (amorçage) et USAGE sur
  le schéma GOUVERNANCE (DCM, 30_acces/roles_et_droits.sql).
  =====================================================================
#}
{% macro appliquer_masque_salaire(colonne) -%}
  ALTER TABLE {{ this }} MODIFY COLUMN {{ colonne }}
    SET MASKING POLICY {{ this.database }}.GOUVERNANCE.MASQUE_SALAIRE
{%- endmacro %}
