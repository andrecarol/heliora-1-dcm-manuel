# Guide de déploiement manuel

On déploie d'abord **DEV** de bout en bout, puis **STAGE**, puis **PROD**. Seuls la cible DCM, le
suffixe des scripts et le profil dbt changent. **DCM passe toujours avant dbt** : dbt a besoin des
schémas et des droits créés par DCM.

## A. Une seule fois pour tout le compte

1. Worksheet, rôle ACCOUNTADMIN : exécuter `amorcage/00_amorcage_compte.sql`.
   Il crée la base de pilotage `PILOTAGE_DCM`, l'entrepôt `HELIORA_WH_ADMIN`, 3 rôles propriétaires DCM,
   4 rôles fonctionnels **rattachés à SYSADMIN**, les privilèges de compte, et les 3 objets DCM PROJECT.
2. Récupérer l'identifiant du compte et le reporter dans les 3 `account_identifier` du manifest :
   ```sql
   SELECT CURRENT_ORGANIZATION_NAME() || '-' || CURRENT_ACCOUNT_NAME();
   ```
3. Créer un workspace et y importer ce dépôt.

## B. Pour chaque environnement

| # | Action | Résultat attendu |
|---|---|---|
| 1 | Cible `HELIORA_DEV`, **Plan** | Liste des CREATE : base, 7 schémas, 3 entrepôts, 5 tables, rôles, droits, tag, politique |
| 2 | Lire le plan, puis **Deploy** | Objets créés |
| 3 | `donnees_demo/10_lot_initial.sql` (`SET SUFFIXE = '_DEV'`) | 14, 20, 8, 13 lignes |
| 4 | dbt, profil **dev**, **Build** | 19 modèles, 1 WARN (absence longue), 0 ERROR |
| 5 | `donnees_demo/11_lot_complementaire.sql`, puis **Build** | Le snapshot ferme les anciennes versions |
| 6 | `controles/20_verifier_couches.sql` | Salaires à NULL pour `HELIORA_LECTEUR_METIER` |

Pour STAGE : cible `HELIORA_STAGE`, `SET SUFFIXE = '_STAGE'`, profil **stage**. Pour PROD : `HELIORA_PROD`,
`'_PROD'`, profil **prod**.

## Pièges rencontrés et corrigés dans ce projet

| Symptôme | Cause | Correction |
|---|---|---|
| `Schema ... DBT_PROJETS does not exist or not authorized` | DCM pas déployé dans cet environnement | Plan + Deploy DCM d'abord |
| DAG invisible : *must have MONITOR granted on DBT PROJECT* | Rôles non rattachés à SYSADMIN | `GRANT ROLE ... TO ROLE SYSADMIN` (fait par l'amorçage) |
| Plus aucun droit après un nettoyage | Rôles supprimés puis recréés | Redéployer DCM dans chaque environnement |
| Modèle écrit dans `SILVER_GOLD` | Comportement par défaut de dbt | Macro `generate_schema_name` du projet |
| Build `ERROR=1`, modèles `SKIP` | Test bloquant en échec | Lire la table du test dans le schéma `AUDIT` |

## Ce qu'il faut retenir de DCM

- Un `DEFINE` décrit l'**état voulu** ; DCM calcule CREATE, ALTER ou rien.
- Retirer un `DEFINE` du code, c'est demander la **suppression** de l'objet : on lit toujours le Plan.
- Seuls `manifest.yml`, `sources/definitions/` et `sources/macros/` sont requis par DCM ; le reste est
  une organisation propre à ce projet.
