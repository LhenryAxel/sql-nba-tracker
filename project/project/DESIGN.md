# Document de conception

Par Axel Lhenry

Présentation vidéo : (non fournie)

## Portée (Scope)

### Objectif de la base de données

L’objectif de cette base de données est de permettre le suivi simplifié de joueurs de basketball, de leurs équipes, des matchs disputés et des statistiques individuelles associées à chaque match.  
Elle vise à fournir une structure relationnelle claire permettant d’analyser les performances des joueurs et des équipes au fil d’une saison.

Ce projet s’inspire du fonctionnement d’une ligue professionnelle de type NBA, tout en restant volontairement limité afin de conserver une base de données compréhensible, normalisée et facilement exploitable.

### Éléments inclus dans le périmètre

La base de données inclut :
- les équipes de basketball (ville et nom) ;
- les joueurs (identité, poste, équipe actuelle) ;
- les matchs (date, saison, équipes, scores) ;
- les statistiques individuelles des joueurs pour chaque match.

### Éléments hors périmètre

La base de données ne gère pas :
- l’historique des transferts des joueurs ;
- les blessures ou absences ;
- les entraîneurs et arbitres ;
- les statistiques avancées (PER, TS%, etc.) ;
- plusieurs ligues ou compétitions simultanées.

Ces éléments sont volontairement exclus afin de limiter la complexité du modèle.

---

## Exigences fonctionnelles (Functional Requirements)

### Fonctionnalités offertes à l’utilisateur

Un utilisateur doit pouvoir :
- lister toutes les équipes ;
- consulter les joueurs d’une équipe donnée ;
- rechercher un joueur par son nom ;
- ajouter des équipes, joueurs et matchs ;
- enregistrer les statistiques d’un joueur pour un match ;
- consulter les matchs joués par une équipe ;
- analyser les performances récentes d’un joueur ;
- calculer des statistiques agrégées par saison (moyennes, totaux, victoires/défaites).

### Fonctionnalités hors périmètre

Un utilisateur ne peut pas :
- suivre l’historique des équipes d’un joueur ;
- gérer des contrats ou salaires ;
- représenter des prolongations ou détails avancés de match ;
- analyser des statistiques avancées complexes.

---

## Représentation (Representation)

### Entités

#### Teams (Équipes)

Attributs :
- id : identifiant unique
- city : ville de l’équipe
- name : nom de l’équipe

Les équipes sont séparées des joueurs afin d’éviter toute redondance et de permettre une gestion cohérente des relations.

---

#### Players (Joueurs)

Attributs :
- id : identifiant unique
- first_name : prénom
- last_name : nom
- position : poste (PG, SG, SF, PF, C, G, F)
- team_id : référence vers l’équipe actuelle (nullable)

Le champ `team_id` est nullable afin de représenter un joueur sans équipe (agent libre).  
Une contrainte d’unicité empêche la duplication d’un même joueur dans une même équipe.

---

#### Games (Matchs)

Attributs :
- id : identifiant unique
- season : saison du match
- game_date : date du match
- home_team_id : équipe à domicile
- away_team_id : équipe à l’extérieur
- home_score : score de l’équipe domicile
- away_score : score de l’équipe extérieure
- venue : lieu du match

Les clés étrangères garantissent que chaque match implique exactement deux équipes existantes et différentes.

---

#### Player_stats (Statistiques joueurs)

Attributs :
- id : identifiant unique
- game_id : référence vers le match
- player_id : référence vers le joueur
- minutes, points, rebounds, assists, steals, blocks, turnovers

Cette table représente une relation plusieurs-à-plusieurs entre joueurs et matchs, avec des attributs supplémentaires.

---

### Relations

- Une équipe peut avoir plusieurs joueurs (1 → N).
- Un joueur appartient à une seule équipe à un instant donné (N → 1).
- Un match oppose deux équipes distinctes.
- Un joueur peut participer à plusieurs matchs.
- Un match contient les statistiques de plusieurs joueurs.

Les relations sont implémentées à l’aide de clés étrangères assurant l’intégrité référentielle.

---

## Optimisations

### Index

Des index ont été créés sur :
- les clés étrangères (`team_id`, `home_team_id`, `away_team_id`) ;
- la date des matchs (`game_date`).

Ces index améliorent les performances lors des recherches fréquentes par équipe ou par date.

### Vues

Deux vues ont été créées :
- une vue exposant les matchs avec les noms complets des équipes ;
- une vue exposant les statistiques des joueurs avec les informations de match et d’équipe.

Ces vues simplifient les requêtes complexes et améliorent la lisibilité des résultats.

---

## Limitations

### Limitations du modèle

- L’historique des équipes d’un joueur n’est pas conservé.
- Les statistiques sont limitées aux données de base.
- La base ne gère qu’une seule ligue.

### Représentation limitée

La base de données n’est pas adaptée pour :
- des analyses statistiques avancées ;
- la gestion complète d’une franchise professionnelle ;
- des simulations ou projections complexes.

Ces limitations sont assumées et cohérentes avec l’objectif pédagogique du projet.