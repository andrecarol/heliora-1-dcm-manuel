# HÉLIORA 1/3 · Socle Snowflake DCM déployé à la main

![Snowflake](https://img.shields.io/badge/Snowflake-DCM%20Projects-29B5E8?logo=snowflake&logoColor=white)
![dbt](https://img.shields.io/badge/dbt-Projects%20on%20Snowflake-FF694B?logo=dbt&logoColor=white)
![Jinja](https://img.shields.io/badge/Jinja-templating-B41717)
![Environnements](https://img.shields.io/badge/environnements-DEV%20%C2%B7%20STAGE%20%C2%B7%20PROD-555)

Plateforme de données **RH** pour HÉLIORA, installateur photovoltaïque fictif à 4 agences :
effectifs, turnover, absentéisme, habilitations de sécurité, reliés à l'activité des chantiers.

Ce premier dépôt montre le **déploiement manuel** : l'infrastructure est décrite en code avec
**Snowflake DCM** et transformée avec **dbt**, puis déployée depuis un workspace Snowflake dans
trois environnements. Le même code sert aux trois ; seules les variables changent.

## La série HÉLIORA

| Dépôt | Étape | Ce qu'il ajoute |
|---|---|---|
| [heliora-1-dcm-manuel](https://github.com/andrecarol/heliora-1-dcm-manuel) | 1 | Socle DCM + dbt, déployé à la main dans DEV, STAGE, PROD |
| [heliora-2-github-actions](https://github.com/andrecarol/heliora-2-github-actions) | 2 | CI/CD : STAGE par pull request, PROD par fusion, surveillance nocturne |
| [heliora-3-vue-semantique](https://github.com/andrecarol/heliora-3-vue-semantique) | 3 | Vue sémantique RH, interrogeable en SQL et avec Cortex Analyst |

## Architecture

```mermaid
flowchart LR
    subgraph SRC[Sources]
        S1[SIRH JSON]
        S2[Mouvements RH]
        S3[Absences]
        S4[App terrain JSON]
        S5[Agences]
    end
    subgraph BR[BRONZE - DCM]
        B[5 tables RAW_*]
    end
    subgraph SI[SILVER - dbt]
        SV[7 modèles slv_*<br/>JSON aplati, 3FN<br/>seeds, snapshot]
    end
    subgraph GO[GOLD - dbt]
        GD[5 dimensions<br/>dont SCD2]
        GF[5 faits + 1 mart]
    end
    SRC --> BR --> SI --> GO
    GO --> BI[BI et analystes]
```

- **Bronze** : données brutes, telles que reçues (deux flux JSON conservés en `VARIANT`).
- **Silver** : nettoyage, typage, JSON aplati et normalisé (tableaux → tables d'association).
- **Gold** : étoile Kimball, dimension SCD2 datée par les mouvements RH, photo mensuelle des effectifs.

Le contexte métier, le glossaire validé avec la DRH et les résultats attendus sont dans
[`docs/contexte-metier.md`](docs/contexte-metier.md).

## Points techniques mis en avant

| Thème | Réalisation |
|---|---|
| Infrastructure déclarative | `DEFINE` DCM pour base, 7 schémas, 3 entrepôts, tables Bronze, rôles, tag, masquage |
| Templating Jinja | Un manifest, trois cibles ; macros de nommage ; boucles sur schémas, entrepôts et rôles |
| Sécurité | Moindre privilège (rôles de base par environnement), **masquage des salaires** défini par DCM et posé par dbt |
| JSON | `DOCUMENT:contrat:type::STRING`, `LATERAL FLATTEN` des habilitations et des équipes |
| Historique | SCD2 métier (dates d'effet) **et** snapshot dbt (historique technique) |
| Kimball | Dimensions conformes, fait « photo périodique », table pont, mesure semi-additive |
| Tests | 73 tests de données + 2 tests unitaires : génériques maison, `where`, `warn`, contrat, réconciliations |
| Qualité native | Data Metric Functions avec `EXPECTATION` (activables par variable) |

## Arborescence

```
manifest.yml                         projet DCM : 3 cibles + variables
sources/macros/nommage.sql           macros Jinja de nommage (dossier natif DCM)
sources/definitions/                 infrastructure déclarative (dossier natif DCM)
  10_socle/                          base, schémas, entrepôts
  20_bronze/                         tables brutes
  30_acces/                          rôles de base et droits
  40_gouvernance/                    tag et politique de masquage
  50_qualite/                        Data Metric Functions (optionnel)
amorcage/                            scripts ACCOUNTADMIN, à exécuter une fois
donnees_demo/                        lots de juin et de novembre 2026
transformations/heliora_dbt/         projet dbt (Silver, Snapshots, Gold, tests)
controles/                           requêtes de vérification
admin/                               démontage complet (commenté)
docs/                                contexte métier, guide de déploiement
```

## Démarrage rapide

1. Exécuter `amorcage/00_amorcage_compte.sql` avec ACCOUNTADMIN (une fois).
2. Remplacer `account_identifier` dans `manifest.yml`.
3. Dans un workspace Snowflake : cible **HELIORA_DEV**, **Plan**, puis **Deploy**.
4. Exécuter `donnees_demo/10_lot_initial.sql`.
5. Projet dbt `transformations/heliora_dbt`, profil **dev** : **Build**.
6. Exécuter `donnees_demo/11_lot_complementaire.sql`, puis **Build** à nouveau.
7. Vérifier avec `controles/20_verifier_couches.sql`.

Répéter les étapes 3 à 7 pour STAGE puis PROD. Le guide détaillé, avec les pièges à éviter, est dans
[`docs/deploiement-manuel.md`](docs/deploiement-manuel.md).

## Auteur

**André KONGA**, Senior Data Engineer (SnowPro Core, SnowPro Specialty Gen AI).
Projet de démonstration : code validé localement (dbt parse et compile, rendu Jinja de DCM, syntaxe SQL).
