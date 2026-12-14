-- =====================================================================
-- 40_gouvernance / sensibilite_et_masquage.sql
-- ---------------------------------------------------------------------
-- Rôle : protéger les données RH sensibles.
--   1. Un TAG de classification posé sur le flux SIRH brut.
--   2. Une POLITIQUE DE MASQUAGE des salaires : visibles en clair pour
--      la RH et pour dbt, remplacés par NULL pour tous les autres
--      (ex : HELIORA_LECTEUR_METIER, qui pilote l'activité chantiers).
--
-- La liste des rôles autorisés vient du manifest (roles_salaire_en_clair) :
-- l'ajout d'un rôle se fait sans toucher au SQL.
--
-- Limite DCM : DCM DÉFINIT la politique, mais la colonne qui la porte
-- est dans une table créée par dbt. C'est donc dbt qui l'APPLIQUE, par
-- un post-hook (macro appliquer_masque_salaire).
-- =====================================================================

DEFINE TAG {{ schema('GOUVERNANCE') }}.SENSIBILITE
  ALLOWED_VALUES 'DONNEE_PERSONNELLE', 'INTERNE', 'PUBLIC'
  COMMENT = 'Niveau de sensibilite de la donnee';

ATTACH TAG {{ schema('GOUVERNANCE') }}.SENSIBILITE = 'DONNEE_PERSONNELLE'
  TO TABLE {{ schema('BRONZE') }}.RAW_SIRH_COLLABORATEURS;

-- IS_ROLE_IN_SESSION tient compte de la hiérarchie : un rôle qui hérite
-- de HELIORA_LECTEUR_RH voit donc aussi les salaires.
DEFINE MASKING POLICY {{ schema('GOUVERNANCE') }}.MASQUE_SALAIRE
  AS (VAL NUMBER) RETURNS NUMBER ->
  CASE
    {%- for r in roles_salaire_en_clair %}
    WHEN IS_ROLE_IN_SESSION('{{ r }}') THEN VAL
    {%- endfor %}
    ELSE NULL
  END
  COMMENT = 'Salaires visibles uniquement par la RH et par dbt';

-- Pour POSER cette politique sur une colonne, dbt a besoin du privilège
-- de compte APPLY MASKING POLICY : il est accordé une fois pour toutes
-- par amorcage/00_amorcage_compte.sql (un privilège de compte ne se
-- gère pas dans un projet DCM limité à une base).
