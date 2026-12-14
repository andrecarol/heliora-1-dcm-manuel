-- =====================================================================
-- donnees_demo/10_lot_initial.sql   (lot L2026-06 : situation au 1er juin 2026)
-- ---------------------------------------------------------------------
-- Rôle : alimenter la couche BRONZE avec des données de démonstration :
--   * 4 agences, 14 fiches SIRH (JSON), 20 mouvements RH,
--   * 8 absences, 13 comptes rendus de chantier (JSON).
-- Ensuite : lancer "dbt build" (le snapshot enregistre les 1res versions).
--
-- ÉTAPE 1 (manuel) : exécuter dans une worksheet. Changer UNIQUEMENT la
-- ligne SET ci-dessous pour viser _STAGE ou _PROD.
--
-- Rejouable : chaque table est vidée pour ce lot (DELETE) avant l'INSERT.
-- =====================================================================

SET SUFFIXE = '_DEV';   -- _DEV, _STAGE ou _PROD

USE ROLE HELIORA_CHARGEMENT;
-- IDENTIFIER() transforme une chaîne en nom d'objet : c'est ce qui
-- permet de construire le nom de l'entrepôt et de la base à partir du suffixe.
USE WAREHOUSE IDENTIFIER('HELIORA_WH_CHARGEMENT' || $SUFFIXE);
USE DATABASE IDENTIFIER('HELIORA' || $SUFFIXE);
USE SCHEMA BRONZE;

-- ---------------------------------------------------------------------
-- 1. Référentiel des agences (flux tabulaire)
-- ---------------------------------------------------------------------
DELETE FROM RAW_AGENCES WHERE LOT_ID = 'L2026-06';
INSERT INTO RAW_AGENCES (AGENCE_CODE, AGENCE_NOM, REGION, OUVERTE_LE, LOT_ID) VALUES
  ('LYO', ' Lyon ',       'Auvergne-Rhone-Alpes', '2021-03-01', 'L2026-06'),   -- espaces volontaires : nettoyés en Silver
  ('NAN', 'Nantes',       'Pays de la Loire',     '2022-01-01', 'L2026-06'),
  ('BDX', 'bordeaux',     'Nouvelle-Aquitaine',   '2022-09-01', 'L2026-06'),   -- casse volontaire
  ('MTP', 'Montpellier',  'Occitanie',            '2024-04-01', 'L2026-06');

-- ---------------------------------------------------------------------
-- 2. Fiches SIRH (JSON imbriqué). PARSE_JSON convertit le texte en VARIANT.
--    Structure : identite{}, contrat{}, affectation{}, habilitations[]
-- ---------------------------------------------------------------------
DELETE FROM RAW_SIRH_COLLABORATEURS WHERE LOT_ID = 'L2026-06';
INSERT INTO RAW_SIRH_COLLABORATEURS (LOT_ID, SOURCE, DOCUMENT)
SELECT 'L2026-06', 'sirh-export', PARSE_JSON(column1)
FROM VALUES
 ('{"matricule":"H001","identite":{"prenom":"Claire","nom":"Fontaine","email":"claire.fontaine@heliora.example"},"contrat":{"type":"CDI","date_entree":"2021-03-01","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":58000,"temps_travail":1.0},"affectation":{"agence":"LYO","poste":"RESPONSABLE_AGENCE"},"habilitations":[{"code":"SST","obtenue_le":"2023-03-10","expire_le":"2025-03-10"}]}'),
 ('{"matricule":"H002","identite":{"prenom":"Mehdi","nom":"Bensalem","email":"Mehdi.Bensalem@Heliora.example "},"contrat":{"type":"CDI","date_entree":"2021-04-12","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":41000,"temps_travail":1.0},"affectation":{"agence":"LYO","poste":"CHEF_EQUIPE"},"habilitations":[{"code":"BR","obtenue_le":"2024-02-05","expire_le":"2027-02-05"},{"code":"TRAV_HAUTEUR","obtenue_le":"2023-11-20","expire_le":"2026-11-20"}]}'),
 ('{"matricule":"H003","identite":{"prenom":"Lucas","nom":"Moreau","email":"lucas.moreau@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-02-07","date_sortie":"2025-06-30","motif_sortie":"DEMISSION","salaire_annuel_brut":31000,"temps_travail":1.0},"affectation":{"agence":"LYO","poste":"TECHNICIEN_POSE"},"habilitations":[{"code":"BR","obtenue_le":"2022-03-01","expire_le":"2025-03-01"}]}'),
 ('{"matricule":"H004","identite":{"prenom":"Sofia","nom":"Almeida","email":"sofia.almeida@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-05-02","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":32500,"temps_travail":1.0},"affectation":{"agence":"NAN","poste":"TECHNICIEN_POSE"},"habilitations":[{"code":"BR","obtenue_le":"2024-06-10","expire_le":"2027-06-10"},{"code":"TRAV_HAUTEUR","obtenue_le":"2025-01-15","expire_le":"2028-01-15"}]}'),
 ('{"matricule":"H005","identite":{"prenom":"Thomas","nom":"Girard","email":"thomas.girard@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-01-03","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":56000,"temps_travail":1.0},"affectation":{"agence":"NAN","poste":"RESPONSABLE_AGENCE"},"habilitations":[{"code":"QUALIPV","obtenue_le":"2022-06-01","expire_le":"2026-06-01"}]}'),
 ('{"matricule":"H006","identite":{"prenom":"Awa","nom":"Diallo","email":"awa.diallo@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-03-14","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":39000,"temps_travail":0.8},"affectation":{"agence":"NAN","poste":"COMMERCIAL"},"habilitations":[]}'),
 ('{"matricule":"H007","identite":{"prenom":"Hugo","nom":"Lambert","email":"hugo.lambert@heliora.example"},"contrat":{"type":"CDD","date_entree":"2025-03-03","date_sortie":"2025-12-31","motif_sortie":"FIN_CDD","salaire_annuel_brut":29000,"temps_travail":1.0},"affectation":{"agence":"NAN","poste":"TECHNICIEN_POSE"},"habilitations":[{"code":"BR","obtenue_le":"2025-03-20","expire_le":"2028-03-20"}]}'),
 ('{"matricule":"H008","identite":{"prenom":"Julie","nom":"Perrin","email":"julie.perrin@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-09-01","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":55000,"temps_travail":1.0},"affectation":{"agence":"BDX","poste":"RESPONSABLE_AGENCE"},"habilitations":[{"code":"QUALIPV","obtenue_le":"2023-05-10","expire_le":"2027-05-10"}]}'),
 ('{"matricule":"H009","identite":{"prenom":"Karim","nom":"Haddad","email":"karim.haddad@heliora.example"},"contrat":{"type":"CDI","date_entree":"2022-10-03","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":40000,"temps_travail":1.0},"affectation":{"agence":"BDX","poste":"CHEF_EQUIPE"},"habilitations":[{"code":"BR","obtenue_le":"2023-10-02","expire_le":"2026-10-02"},{"code":"TRAV_HAUTEUR","obtenue_le":"2024-04-08","expire_le":"2027-04-08"}]}'),
 ('{"matricule":"H010","identite":{"prenom":"Emma","nom":"Rousseau","email":"emma.rousseau@heliora.example"},"contrat":{"type":"CDI","date_entree":"2023-01-16","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":38000,"temps_travail":1.0},"affectation":{"agence":"BDX","poste":"CHARGE_ETUDES"},"habilitations":[{"code":"QUALIPV","obtenue_le":"2024-02-12","expire_le":"2028-02-12"}]}'),
 ('{"matricule":"H011","identite":{"prenom":"Nolan","nom":"Petit","email":"nolan.petit@heliora.example"},"contrat":{"type":"ALTERNANCE","date_entree":"2024-09-02","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":17000,"temps_travail":1.0},"affectation":{"agence":"BDX","poste":"TECHNICIEN_POSE"},"habilitations":[{"code":"BR","obtenue_le":"2024-10-01","expire_le":"2027-10-01"}]}'),
 ('{"matricule":"H012","identite":{"prenom":"Lea","nom":"Marchand","email":"lea.marchand@heliora.example"},"contrat":{"type":"CDI","date_entree":"2024-04-01","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":54000,"temps_travail":1.0},"affectation":{"agence":"MTP","poste":"RESPONSABLE_AGENCE"},"habilitations":[{"code":"SST","obtenue_le":"2024-05-02","expire_le":"2026-05-02"}]}'),
 ('{"matricule":"H013","identite":{"prenom":"Yanis","nom":"Morel","email":"yanis.morel@heliora.example"},"contrat":{"type":"CDI","date_entree":"2024-05-06","date_sortie":"2026-03-31","motif_sortie":"DEMISSION","salaire_annuel_brut":31500,"temps_travail":1.0},"affectation":{"agence":"MTP","poste":"TECHNICIEN_POSE"},"habilitations":[{"code":"BR","obtenue_le":"2024-05-20","expire_le":"2027-05-20"}]}'),
 ('{"matricule":"H014","identite":{"prenom":"Chloe","nom":"Garnier","email":"chloe.garnier@heliora.example"},"contrat":{"type":"CDI","date_entree":"2023-06-01","date_sortie":null,"motif_sortie":null,"salaire_annuel_brut":30000,"temps_travail":1.0},"affectation":{"agence":"LYO","poste":"ASSISTANT_ADMIN"},"habilitations":[]}');

-- ---------------------------------------------------------------------
-- 3. Mouvements RH : chaque collaborateur a une EMBAUCHE (règle vérifiée
--    par un test dbt), puis éventuellement PROMOTION, MUTATION, SORTIE.
-- ---------------------------------------------------------------------
DELETE FROM RAW_MOUVEMENTS WHERE LOT_ID = 'L2026-06';
INSERT INTO RAW_MOUVEMENTS (MOUVEMENT_ID, MATRICULE, TYPE_MOUVEMENT, DATE_EFFET, AGENCE_CODE, POSTE_CODE, LOT_ID) VALUES
  ( 1,'H001','EMBAUCHE', '2021-03-01','LYO','RESPONSABLE_AGENCE','L2026-06'),
  ( 2,'H002','EMBAUCHE', '2021-04-12','LYO','TECHNICIEN_POSE',   'L2026-06'),
  ( 3,'H002','PROMOTION','2023-01-01','LYO','CHEF_EQUIPE',       'L2026-06'),
  ( 4,'H003','EMBAUCHE', '2022-02-07','LYO','TECHNICIEN_POSE',   'L2026-06'),
  ( 5,'H003','SORTIE',   '2025-06-30','LYO','TECHNICIEN_POSE',   'L2026-06'),
  ( 6,'H004','EMBAUCHE', '2022-05-02','LYO','TECHNICIEN_POSE',   'L2026-06'),
  ( 7,'H004','MUTATION', '2024-09-01','NAN','TECHNICIEN_POSE',   'L2026-06'),
  ( 8,'H005','EMBAUCHE', '2022-01-03','NAN','RESPONSABLE_AGENCE','L2026-06'),
  ( 9,'H006','EMBAUCHE', '2022-03-14','NAN','COMMERCIAL',        'L2026-06'),
  (10,'H007','EMBAUCHE', '2025-03-03','NAN','TECHNICIEN_POSE',   'L2026-06'),
  (11,'H007','SORTIE',   '2025-12-31','NAN','TECHNICIEN_POSE',   'L2026-06'),
  (12,'H008','EMBAUCHE', '2022-09-01','BDX','RESPONSABLE_AGENCE','L2026-06'),
  (13,'H009','EMBAUCHE', '2022-10-03','BDX','TECHNICIEN_POSE',   'L2026-06'),
  (14,'H009','PROMOTION','2024-01-01','BDX','CHEF_EQUIPE',       'L2026-06'),
  (15,'H010','EMBAUCHE', '2023-01-16','BDX','CHARGE_ETUDES',     'L2026-06'),
  (16,'H011','EMBAUCHE', '2024-09-02','BDX','TECHNICIEN_POSE',   'L2026-06'),
  (17,'H012','EMBAUCHE', '2024-04-01','MTP','RESPONSABLE_AGENCE','L2026-06'),
  (18,'H013','EMBAUCHE', '2024-05-06','MTP','TECHNICIEN_POSE',   'L2026-06'),
  (19,'H013','SORTIE',   '2026-03-31','MTP','TECHNICIEN_POSE',   'L2026-06'),
  (20,'H014','EMBAUCHE', '2023-06-01','LYO','ASSISTANT_ADMIN',   'L2026-06');

-- ---------------------------------------------------------------------
-- 4. Absences (l'arrêt n°1 dure plus de 90 jours : un test dbt en
--    sévérité WARN le signale sans bloquer le pipeline).
-- ---------------------------------------------------------------------
DELETE FROM RAW_ABSENCES WHERE LOT_ID = 'L2026-06';
INSERT INTO RAW_ABSENCES (ABSENCE_ID, MATRICULE, MOTIF, DATE_DEBUT, DATE_FIN, LOT_ID) VALUES
  (1,'H004','MALADIE',          '2025-01-06','2025-04-30','L2026-06'),
  (2,'H002','CONGES_PAYES',     '2025-08-04','2025-08-22','L2026-06'),
  (3,'H009','FORMATION',        '2025-03-10','2025-03-12','L2026-06'),
  (4,'H006','maladie',          '2025-11-17','2025-11-21','L2026-06'),   -- casse volontaire
  (5,'H011','ACCIDENT_TRAVAIL', '2026-02-02','2026-02-20','L2026-06'),
  (6,'H013','MALADIE',          '2026-01-12','2026-01-16','L2026-06'),
  (7,'H010','CONGES_PAYES',     '2026-04-27','2026-05-08','L2026-06'),   -- à cheval sur 2 mois
  (8,'H012','FORMATION',        '2026-05-18','2026-05-19','L2026-06');

-- ---------------------------------------------------------------------
-- 5. Chantiers (JSON de l'application terrain), avec le tableau "equipe".
-- ---------------------------------------------------------------------
DELETE FROM RAW_CHANTIERS WHERE LOT_ID = 'L2026-06';
INSERT INTO RAW_CHANTIERS (LOT_ID, SOURCE, DOCUMENT)
SELECT 'L2026-06', 'app-terrain', PARSE_JSON(column1)
FROM VALUES
 ('{"chantier_id":"CH-25-001","agence":"LYO","client":{"type":"PARTICULIER","code_postal":"69003"},"statut":"TERMINE","date_fin":"2025-02-14","installation":{"puissance_kwc":6.0,"nb_panneaux":15},"montant_ht":11800,"equipe":["H002","H003"]}'),
 ('{"chantier_id":"CH-25-002","agence":"NAN","client":{"type":"PARTICULIER","code_postal":"44000"},"statut":"TERMINE","date_fin":"2025-03-21","installation":{"puissance_kwc":9.0,"nb_panneaux":22},"montant_ht":16500,"equipe":["H004"]}'),
 ('{"chantier_id":"CH-25-003","agence":"BDX","client":{"type":"PROFESSIONNEL","code_postal":"33300"},"statut":"TERMINE","date_fin":"2025-04-30","installation":{"puissance_kwc":36.0,"nb_panneaux":84},"montant_ht":52000,"equipe":["H009","H011"]}'),
 ('{"chantier_id":"CH-25-004","agence":"LYO","client":{"type":"PROFESSIONNEL","code_postal":"69100"},"statut":"TERMINE","date_fin":"2025-06-12","installation":{"puissance_kwc":24.0,"nb_panneaux":56},"montant_ht":38500,"equipe":["H002","H003"]}'),
 ('{"chantier_id":"CH-25-005","agence":"NAN","client":{"type":"PARTICULIER","code_postal":"44300"},"statut":"TERMINE","date_fin":"2025-07-08","installation":{"puissance_kwc":3.0,"nb_panneaux":8},"montant_ht":7200,"equipe":["H004","H007"]}'),
 ('{"chantier_id":"CH-25-006","agence":"BDX","client":{"type":"PARTICULIER","code_postal":"33000"},"statut":"TERMINE","date_fin":"2025-09-19","installation":{"puissance_kwc":6.0,"nb_panneaux":15},"montant_ht":12100,"equipe":["H011"]}'),
 ('{"chantier_id":"CH-25-007","agence":"MTP","client":{"type":"PARTICULIER","code_postal":"34000"},"statut":"TERMINE","date_fin":"2025-10-03","installation":{"puissance_kwc":9.0,"nb_panneaux":22},"montant_ht":16900,"equipe":["H013"]}'),
 ('{"chantier_id":"CH-25-008","agence":"NAN","client":{"type":"PROFESSIONNEL","code_postal":"44800"},"statut":"TERMINE","date_fin":"2025-11-27","installation":{"puissance_kwc":18.0,"nb_panneaux":42},"montant_ht":30200,"equipe":["H004","H007"]}'),
 ('{"chantier_id":"CH-26-001","agence":"LYO","client":{"type":"PARTICULIER","code_postal":"69007"},"statut":"TERMINE","date_fin":"2026-01-23","installation":{"puissance_kwc":4.5,"nb_panneaux":11},"montant_ht":9600,"equipe":["H002"]}'),
 ('{"chantier_id":"CH-26-002","agence":"MTP","client":{"type":"PROFESSIONNEL","code_postal":"34070"},"statut":"TERMINE","date_fin":"2026-02-26","installation":{"puissance_kwc":30.0,"nb_panneaux":70},"montant_ht":46000,"equipe":["H013"]}'),
 ('{"chantier_id":"CH-26-003","agence":"BDX","client":{"type":"PARTICULIER","code_postal":"33200"},"statut":"TERMINE","date_fin":"2026-04-10","installation":{"puissance_kwc":6.0,"nb_panneaux":15},"montant_ht":12400,"equipe":["H009","H011"]}'),
 ('{"chantier_id":"CH-26-004","agence":"NAN","client":{"type":"PARTICULIER","code_postal":"44100"},"statut":"TERMINE","date_fin":"2026-05-15","installation":{"puissance_kwc":9.0,"nb_panneaux":22},"montant_ht":17100,"equipe":["H004"]}'),
 ('{"chantier_id":"CH-26-005","agence":"LYO","client":{"type":"PARTICULIER","code_postal":"69005"},"statut":"EN_COURS","date_fin":null,"installation":{"puissance_kwc":4.5,"nb_panneaux":11},"montant_ht":9900,"equipe":["H002"]}');

-- Contrôle rapide
SELECT 'RAW_SIRH_COLLABORATEURS' AS TABLE_BRONZE, COUNT(*) AS NB FROM RAW_SIRH_COLLABORATEURS
UNION ALL SELECT 'RAW_MOUVEMENTS', COUNT(*) FROM RAW_MOUVEMENTS
UNION ALL SELECT 'RAW_ABSENCES',   COUNT(*) FROM RAW_ABSENCES
UNION ALL SELECT 'RAW_CHANTIERS',  COUNT(*) FROM RAW_CHANTIERS;
