-- 1) Lister toutes les équipes
SELECT id, city, name
FROM teams
ORDER BY city, name;

-- 2) Lister les joueurs d'une équipe donnée
SELECT p.id, p.first_name, p.last_name, p.position
FROM players p
JOIN teams t ON t.id = p.team_id
WHERE t.name = 'Celtics'
ORDER BY p.last_name, p.first_name;

-- 3) Rechercher un joueur par nom partiel
SELECT id, first_name, last_name, position
FROM players
WHERE first_name LIKE '%ste%'
   OR last_name LIKE '%ste%'
ORDER BY last_name, first_name;

-- 4) Ajouter une nouvelle équipe
-- 4) Ajouter une équipe (si elle n'existe pas déjà)
INSERT INTO teams (city, name)
SELECT 'Boston', 'Celtics'
WHERE NOT EXISTS (SELECT 1 FROM teams WHERE name = 'Celtics');

-- 5) Ajouter un joueur et l’associer à une équipe
-- 5) Ajouter un joueur (si il n'existe pas déjà)
INSERT INTO players (first_name, last_name, position, team_id)
SELECT
  'Jayson',
  'Tatum',
  'SF',
  (SELECT id FROM teams WHERE name = 'Celtics')
WHERE NOT EXISTS (
  SELECT 1
  FROM players
  WHERE first_name = 'Jayson'
    AND last_name  = 'Tatum'
    AND team_id    = (SELECT id FROM teams WHERE name = 'Celtics')
);

-- 6) Créer un match entre deux équipes
INSERT INTO games (season, game_date, home_team_id, away_team_id, home_score, away_score, venue)
VALUES (
  2025,
  '2026-01-15',
  (SELECT id FROM teams WHERE name = 'Celtics'),
  (SELECT id FROM teams WHERE name = 'Lakers'),
  114,
  108,
  'TD Garden'
);

-- 7) Ajouter les statistiques d’un joueur pour un match
INSERT INTO player_stats (game_id, player_id, minutes, points, rebounds, assists, steals, blocks, turnovers)
VALUES (
  (SELECT id FROM games WHERE season = 2025 AND game_date = '2026-01-15'),
  (SELECT id FROM players WHERE first_name = 'Jayson' AND last_name = 'Tatum'),
  38.5, 31, 9, 5, 2, 1, 3
);

-- 8) Lister tous les matchs d’une équipe
SELECT *
FROM v_games
WHERE home_team LIKE 'Boston %'
   OR away_team LIKE 'Boston %'
ORDER BY game_date DESC;

-- 9) Afficher les 5 derniers matchs d’un joueur
SELECT
  game_date,
  home_team,
  away_team,
  points,
  rebounds,
  assists,
  minutes
FROM v_player_game_stats
WHERE first_name = 'Jayson'
  AND last_name  = 'Tatum'
ORDER BY game_date DESC
LIMIT 5;

-- 10) Calculer les moyennes par joueur sur une saison
SELECT
  p.id,
  p.first_name,
  p.last_name,
  COUNT(*) AS games_played,
  ROUND(AVG(ps.points), 2)   AS avg_points,
  ROUND(AVG(ps.rebounds), 2) AS avg_rebounds,
  ROUND(AVG(ps.assists), 2)  AS avg_assists
FROM player_stats ps
JOIN players p ON p.id = ps.player_id
JOIN games g ON g.id = ps.game_id
WHERE g.season = 2025
GROUP BY p.id
HAVING games_played >= 5
ORDER BY avg_points DESC;

-- 11) Top 10 des meilleurs marqueurs sur une saison
SELECT
  p.first_name,
  p.last_name,
  SUM(ps.points) AS total_points
FROM player_stats ps
JOIN players p ON p.id = ps.player_id
JOIN games g ON g.id = ps.game_id
WHERE g.season = 2025
GROUP BY p.id
ORDER BY total_points DESC
LIMIT 10;

-- 12) Calculer le bilan victoires / défaites des équipes
SELECT
  t.city || ' ' || t.name AS team,
  SUM(
    CASE
      WHEN g.home_team_id = t.id AND g.home_score > g.away_score THEN 1
      WHEN g.away_team_id = t.id AND g.away_score > g.home_score THEN 1
      ELSE 0
    END
  ) AS wins,
  SUM(
    CASE
      WHEN g.home_team_id = t.id AND g.home_score < g.away_score THEN 1
      WHEN g.away_team_id = t.id AND g.away_score < g.home_score THEN 1
      ELSE 0
    END
  ) AS losses
FROM teams t
JOIN games g ON g.home_team_id = t.id OR g.away_team_id = t.id
WHERE g.season = 2025
GROUP BY t.id
ORDER BY wins DESC, losses ASC;

-- 13) Mettre à jour l’équipe d’un joueur
UPDATE players
SET team_id = (SELECT id FROM teams WHERE name = 'Lakers')
WHERE first_name = 'Jayson' AND last_name = 'Tatum';

-- 14) Supprimer un match
-- Les statistiques associées sont supprimées automatiquement grâce au CASCADE
DELETE FROM games
WHERE season = 2025
  AND game_date = '2026-01-15'
  AND home_team_id = (SELECT id FROM teams WHERE name = 'Celtics')
  AND away_team_id = (SELECT id FROM teams WHERE name = 'Lakers');