# Contexte métier : HÉLIORA

> Entreprise **fictive**, créée pour ce projet de démonstration.

HÉLIORA pose des installations photovoltaïques chez des particuliers et des professionnels, depuis
quatre agences : **Lyon** (2021), **Nantes** (2022), **Bordeaux** (2022) et **Montpellier** (2024).
Les équipes terrain (techniciens de pose, chefs d'équipe) travaillent en hauteur et sur des
installations électriques : leurs **habilitations de sécurité** doivent être à jour. La croissance
dépend de la capacité à recruter et à garder ces profils rares.

## Les sources de données

| Source | Format | Contenu |
|---|---|---|
| SIRH | JSON (export « delta ») | Identité, contrat, salaire, affectation, **tableau d'habilitations** |
| Registre des mouvements RH | Table | Embauche, promotion, mutation, sortie, avec leur **date d'effet** |
| Absences | Table | Maladie, accident du travail, congés, formation |
| Application terrain | JSON | Un compte rendu par chantier, avec le **tableau des intervenants** |
| Référentiel des agences | Table | Code, nom, région, date d'ouverture |

## Le glossaire validé avec la DRH

Chaque indicateur est défini avec le métier **avant** d'être codé.

| Terme | Règle | Données |
|---|---|---|
| Effectif | Collaborateurs sous contrat le **dernier jour du mois** | dates d'entrée et de sortie |
| Embauche | Date d'entrée dans la période (pas un événement qui pourrait manquer) | date d'entrée du SIRH |
| Turnover | Sorties de la période ÷ **effectif moyen** de la période | photo mensuelle des effectifs |
| Absentéisme | Jours ouvrés d'absence maladie ou accident ÷ jours ouvrés théoriques des présents | absences ventilées par mois |
| Habilitation expirée | Date d'expiration dépassée, pour un collaborateur encore présent | tableau JSON des habilitations |
| Agence d'un collaborateur | Agence en vigueur **à la date considérée** | mouvements datés (SCD2) |

## Les questions auxquelles le projet répond

- Quel est l'effectif par agence à fin octobre 2026 ? Combien de CDD et d'alternants ?
- Combien d'embauches et de départs par mois en 2026 ? Quelle part des départs sont des démissions ?
- Quel a été le taux de turnover par agence en 2025 ?
- Quel est le taux d'absentéisme par agence et par trimestre ?
- Combien d'habilitations obligatoires sont expirées, ou à renouveler dans les 90 jours ?
- Combien de kWc ont été installés par salarié dans chaque agence ?
- Quelle est la masse salariale mensuelle par agence ? *(réservée à la RH : masquée pour les autres rôles)*

## Les données de démonstration

Deux lots, dans `donnees_demo/` :

- **Lot de juin 2026** : 4 agences, 14 fiches SIRH, 20 mouvements, 8 absences, 13 chantiers.
- **Lot de novembre 2026** : une mutation (Lyon → Montpellier), deux embauches, une rupture
  conventionnelle, une titularisation d'alternant, une augmentation, 5 chantiers.

Des défauts volontaires (espaces, casse, absence de 115 jours) montrent le nettoyage Silver et les tests.

### Résultats attendus (au 13 décembre 2026)

| Question | Résultat |
|---|---|
| Effectif fin octobre 2026 | 3 par agence |
| Turnover 2025 | Lyon 29,3 % · Nantes 26,7 % · Bordeaux et Montpellier 0 % |
| Embauches 2026 | juillet (Montpellier) et septembre (Lyon) |
| Constat métier | Lyon n'a plus de technicien de pose depuis août 2026 |
