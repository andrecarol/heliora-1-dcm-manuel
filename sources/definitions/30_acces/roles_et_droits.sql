-- =====================================================================
-- 30_acces / roles_et_droits.sql
-- ---------------------------------------------------------------------
-- Rôle : appliquer le MOINDRE PRIVILÈGE.
--
-- Deux niveaux de rôles :
--   * RÔLES DE BASE (database roles), propres à chaque environnement,
--     définis ici par DCM : <base>.CHARGEUR, .TRANSFORMATEUR, .LECTEUR ;
--   * RÔLES DE COMPTE fonctionnels, communs aux 3 environnements, créés
--     par amorcage/00_amorcage_compte.sql.
--
--   Rôle de base      -> Rôle(s) de compte                       -> Usage
--   CHARGEUR          -> HELIORA_CHARGEMENT                      -> écrire en Bronze
--   TRANSFORMATEUR    -> HELIORA_TRANSFORMATION                  -> dbt
--   LECTEUR           -> HELIORA_LECTEUR_RH, HELIORA_LECTEUR_METIER -> lire la Gold
--
-- Le SELECT sur les tables Gold est accordé par dbt (config "grants"),
-- car ces tables sont recréées à chaque dbt build.
-- =====================================================================

DEFINE DATABASE ROLE {{ role_base('CHARGEUR') }}
  COMMENT = 'Ecriture dans la couche Bronze';
DEFINE DATABASE ROLE {{ role_base('TRANSFORMATEUR') }}
  COMMENT = 'Lecture Bronze, construction Silver, Snapshots, Gold (dbt)';
DEFINE DATABASE ROLE {{ role_base('LECTEUR') }}
  COMMENT = 'Lecture de la couche Gold';

-- USAGE sur la base : prérequis pour voir quoi que ce soit dedans.
{% for r in ['CHARGEUR', 'TRANSFORMATEUR', 'LECTEUR'] %}
GRANT USAGE ON DATABASE {{ base() }} TO DATABASE ROLE {{ role_base(r) }};
{% endfor %}

-- ---------------------------------------------------------------------
-- CHARGEUR : écrire en Bronze. DELETE rend les chargements rejouables
-- (on supprime un lot avant de le réinsérer).
-- ---------------------------------------------------------------------
GRANT USAGE ON SCHEMA {{ schema('BRONZE') }} TO DATABASE ROLE {{ role_base('CHARGEUR') }};
GRANT SELECT, INSERT, DELETE ON ALL TABLES IN SCHEMA {{ schema('BRONZE') }}
  TO DATABASE ROLE {{ role_base('CHARGEUR') }};

-- ---------------------------------------------------------------------
-- TRANSFORMATEUR : lire Bronze ; créer tables et vues dans les schémas
-- gérés par dbt. AUDIT reçoit les lignes en échec des tests.
-- ---------------------------------------------------------------------
GRANT USAGE ON SCHEMA {{ schema('BRONZE') }} TO DATABASE ROLE {{ role_base('TRANSFORMATEUR') }};
GRANT SELECT ON ALL TABLES IN SCHEMA {{ schema('BRONZE') }} TO DATABASE ROLE {{ role_base('TRANSFORMATEUR') }};

{% for nom in ['SILVER', 'SNAPSHOTS', 'GOLD', 'AUDIT'] %}
GRANT USAGE ON SCHEMA {{ schema(nom) }} TO DATABASE ROLE {{ role_base('TRANSFORMATEUR') }};
GRANT CREATE TABLE, CREATE VIEW ON SCHEMA {{ schema(nom) }} TO DATABASE ROLE {{ role_base('TRANSFORMATEUR') }};
{% endfor %}

-- dbt applique la politique de masquage des salaires (post-hook) :
-- il doit "voir" le schéma GOUVERNANCE et pouvoir utiliser la politique.
GRANT USAGE ON SCHEMA {{ schema('GOUVERNANCE') }} TO DATABASE ROLE {{ role_base('TRANSFORMATEUR') }};

-- ---------------------------------------------------------------------
-- LECTEUR : voir la Gold (le SELECT sur les tables vient de dbt).
-- ---------------------------------------------------------------------
GRANT USAGE ON SCHEMA {{ schema('GOLD') }} TO DATABASE ROLE {{ role_base('LECTEUR') }};

-- ---------------------------------------------------------------------
-- Rattachement aux rôles de compte (créés par l'amorçage).
-- ---------------------------------------------------------------------
GRANT DATABASE ROLE {{ role_base('CHARGEUR') }}       TO ROLE HELIORA_CHARGEMENT;
GRANT DATABASE ROLE {{ role_base('TRANSFORMATEUR') }} TO ROLE HELIORA_TRANSFORMATION;
GRANT DATABASE ROLE {{ role_base('LECTEUR') }}        TO ROLE HELIORA_LECTEUR_RH;
GRANT DATABASE ROLE {{ role_base('LECTEUR') }}        TO ROLE HELIORA_LECTEUR_METIER;

-- ---------------------------------------------------------------------
-- Entrepôts : chacun le sien.
-- ---------------------------------------------------------------------
GRANT USAGE ON WAREHOUSE {{ entrepot('CHARGEMENT') }} TO ROLE HELIORA_CHARGEMENT;
GRANT USAGE ON WAREHOUSE {{ entrepot('DBT') }}        TO ROLE HELIORA_TRANSFORMATION;
GRANT USAGE ON WAREHOUSE {{ entrepot('ANALYSE') }}    TO ROLE HELIORA_LECTEUR_RH;
GRANT USAGE ON WAREHOUSE {{ entrepot('ANALYSE') }}    TO ROLE HELIORA_LECTEUR_METIER;
