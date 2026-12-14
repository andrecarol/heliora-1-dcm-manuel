-- =====================================================================
-- donnees_demo/11_lot_complementaire.sql   (lot L2026-11 : novembre 2026)
-- ---------------------------------------------------------------------
-- Rôle : simuler la vie de l'entreprise entre juin et novembre 2026.
-- Le SIRH n'envoie que les fiches MODIFIÉES ou NOUVELLES (export delta) :
--   * H002 muté de Lyon à Montpellier, augmenté     -> nouvelle version SCD2
--   * H006 augmentée                                -> nouvelle version (snapshot)
--   * H009 quitte l'entreprise (rupture conventionnelle)
--   * H011 passe d'alternance à CDI                 -> nouvelle version (snapshot)
--   * H015 et H016 sont embauchés
-- Le chantier CH-26-005, "EN_COURS" en juin, est maintenant terminé.
--
-- À lancer APRÈS un premier dbt build, puis relancer dbt build : le
-- snapshot fermera alors les anciennes versions (dbt_valid_to).
-- =====================================================================

SET SUFFIXE = '_DEV';   -- _DEV, _STAGE ou _PROD

USE ROLE HELIORA_CHARGEMENT;
USE WAREHOUSE IDENTIFIER('HELIORA_WH_CHARGEMENT' || $SUFFIXE);
USE DATABASE IDENTIFIER('HELIORA' || $SUFFIXE);
USE SCHEMA BRONZE;

DELETE FROM RAW_SIRH_COLLABORATEURS WHERE LOT_ID = 'L2026-11';
INSERT INTO RAW_SIRH_COLLABORATEURS (LOT_ID, SOURCE, DOCUMENT)
SELECT 'L2026-11', 'sirh-export', PARSE_JSON(column1)
FROM VALUES
 ('{"matricule":"H002","identite":{"prenom":"Mehdi","nom":"Bensalem","email":"mehdi.bensalem@heliora.example"},"contrat":{"type":"CDI","date_entree":"2021-04-12","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":43000,"temps_travail":1.0},"affectation":{"agence":"MTP","poste":"CHEF_EQUIPE"},"habilitations":[{"code":"BR","obtenue_le":"2024-02-05","expire_le":"2027-02-05"},{"code":"TRAV_HAUTEUR","obtenue_le":"2023-11-20","expire_le":"2026-11-20"}]}'),
 ('{"matricule":"H006","identite":{"prenom":"Awa","nom":"Diallo","email":"awa.diallo@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-03-14","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":41000,"temps_travail":0.8},"affectation":{"agence":"NAN","poste":"COMMERCIAL"},"habilitations":[]}'),
 ('{"matricule":"H009","identite":{"prenom":"Karim","nom":"Haddad","email":"karim.haddad@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-10-03","date_sortie":"2026-10-31","motif_sortie":"RUPTURE_CONVENTIONNELLE","salaire_annuel_brut":40000,"temps_travail":1.0},"affectation":{"agence":"BDX","poste":"CHEF_EQUIPE"},"habilitations":[{"code":"BR","obtenue_le":"2023-10-02","expire_le":"2026-10-02"},{"code":"TRAV_HAUTEUR","obtenue_le":"2024-04-08","expire_le":"2027-04-08"}]}'),
 ('{"matricule":"H011","identite":{"prenom":"Nolan","nom":"Petit","email":"nolan.petit@heliora.example"},"contrat":{"type":"CDI","date_entree":"2024-09-02","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":30500,"temps_travail":1.0},"affectation":{"agence":"BDX","poste":"TECHNICIEN_POSE"},"habilitations":[{"code":"BR","obtenue_le":"2024-10-01","expire_le":"2027-10-01"}]}'),
 ('{"matricule":"H015","identite":{"prenom":"Rayan","nom":"Fabre","email":"rayan.fabre@heliora.example"},"contrat":{"type":"CDI","date_entree":"2026-07-01","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":32000,"temps_travail":1.0},"affectation":{"agence":"MTP","poste":"TECHNICIEN_POSE"},"habilitations":[{"code":"BR","obtenue_le":"2026-07-15","expire_le":"2029-07-15"}]}'),
 ('{"matricule":"H016","identite":{"prenom":"Ines","nom":"Caron","email":"ines.caron@heliora.example"},"contrat":{"type":"CDD","date_entree":"2026-09-01","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":36000,"temps_travail":1.0},"affectation":{"agence":"LYO","poste":"CHARGE_ETUDES"},"habilitations":[]}');

DELETE FROM RAW_MOUVEMENTS WHERE LOT_ID = 'L2026-11';
INSERT INTO RAW_MOUVEMENTS (MOUVEMENT_ID, MATRICULE, TYPE_MOUVEMENT, DATE_EFFET, AGENCE_CODE, POSTE_CODE, LOT_ID) VALUES
  (21,'H015','EMBAUCHE','2026-07-01','MTP','TECHNICIEN_POSE','L2026-11'),
  (22,'H002','MUTATION','2026-08-01','MTP','CHEF_EQUIPE',    'L2026-11'),
  (23,'H016','EMBAUCHE','2026-09-01','LYO','CHARGE_ETUDES',  'L2026-11'),
  (24,'H009','SORTIE',  '2026-10-31','BDX','CHEF_EQUIPE',    'L2026-11');

DELETE FROM RAW_ABSENCES WHERE LOT_ID = 'L2026-11';
INSERT INTO RAW_ABSENCES (ABSENCE_ID, MATRICULE, MOTIF, DATE_DEBUT, DATE_FIN, LOT_ID) VALUES
  ( 9,'H015','FORMATION',   '2026-07-06','2026-07-08','L2026-11'),
  (10,'H005','MALADIE',     '2026-09-14','2026-09-25','L2026-11'),
  (11,'H004','MALADIE',     '2026-10-05','2026-10-07','L2026-11'),
  (12,'H014','CONGES_PAYES','2026-08-03','2026-08-21','L2026-11');

DELETE FROM RAW_CHANTIERS WHERE LOT_ID = 'L2026-11';
INSERT INTO RAW_CHANTIERS (LOT_ID, SOURCE, DOCUMENT)
SELECT 'L2026-11', 'app-terrain', PARSE_JSON(column1)
FROM VALUES
 ('{"chantier_id":"CH-26-005","agence":"LYO","client":{"type":"PARTICULIER","code_postal":"69005"},"statut":"TERMINE","date_fin":"2026-06-19","installation":{"puissance_kwc":4.5,"nb_panneaux":11},"montant_ht":9900,"equipe":["H002"]}'),
 ('{"chantier_id":"CH-26-006","agence":"MTP","client":{"type":"PARTICULIER","code_postal":"34080"},"statut":"TERMINE","date_fin":"2026-07-24","installation":{"puissance_kwc":6.0,"nb_panneaux":15},"montant_ht":12300,"equipe":["H015"]}'),
 ('{"chantier_id":"CH-26-007","agence":"MTP","client":{"type":"PROFESSIONNEL","code_postal":"34500"},"statut":"TERMINE","date_fin":"2026-09-18","installation":{"puissance_kwc":36.0,"nb_panneaux":84},"montant_ht":55000,"equipe":["H002","H015"]}'),
 ('{"chantier_id":"CH-26-008","agence":"BDX","client":{"type":"PARTICULIER","code_postal":"33700"},"statut":"TERMINE","date_fin":"2026-10-09","installation":{"puissance_kwc":9.0,"nb_panneaux":22},"montant_ht":16800,"equipe":["H011","H009"]}'),
 ('{"chantier_id":"CH-26-009","agence":"NAN","client":{"type":"PARTICULIER","code_postal":"44200"},"statut":"TERMINE","date_fin":"2026-11-06","installation":{"puissance_kwc":6.0,"nb_panneaux":15},"montant_ht":12000,"equipe":["H004"]}');
