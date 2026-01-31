-- seed.sql
-- Jeu de données de test pour NBA Player Tracker
-- Nettoie la base avant d'insérer des données (évite les doublons / erreurs)
-- À exécuter après avoir chargé schema.sql dans nba.db

PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

-- Nettoyage (ordre important à cause des clés étrangères)
DELETE FROM player_stats;
DELETE FROM games;
DELETE FROM players;
DELETE FROM teams;

-- Équipes
INSERT INTO teams (city, name) VALUES
('Boston', 'Celtics'),
('Los Angeles', 'Lakers'),
('Golden State', 'Warriors'),
('Milwaukee', 'Bucks'),
('Denver', 'Nuggets');

-- Joueurs Celtics
INSERT INTO players (first_name, last_name, position, team_id) VALUES
('Jayson', 'Tatum', 'SF', (SELECT id FROM teams WHERE name = 'Celtics')),
('Jaylen', 'Brown', 'SG', (SELECT id FROM teams WHERE name = 'Celtics')),
('Jrue', 'Holiday', 'PG', (SELECT id FROM teams WHERE name = 'Celtics'));

-- Joueurs Lakers
INSERT INTO players (first_name, last_name, position, team_id) VALUES
('LeBron', 'James', 'SF', (SELECT id FROM teams WHERE name = 'Lakers')),
('Anthony', 'Davis', 'PF', (SELECT id FROM teams WHERE name = 'Lakers')),
('D''Angelo', 'Russell', 'PG', (SELECT id FROM teams WHERE name = 'Lakers'));

-- Joueurs Warriors
INSERT INTO players (first_name, last_name, position, team_id) VALUES
('Stephen', 'Curry', 'PG', (SELECT id FROM teams WHERE name = 'Warriors')),
('Klay', 'Thompson', 'SG', (SELECT id FROM teams WHERE name = 'Warriors')),
('Draymond', 'Green', 'PF', (SELECT id FROM teams WHERE name = 'Warriors'));

-- Joueurs Bucks
INSERT INTO players (first_name, last_name, position, team_id) VALUES
('Giannis', 'Antetokounmpo', 'PF', (SELECT id FROM teams WHERE name = 'Bucks')),
('Damian', 'Lillard', 'PG', (SELECT id FROM teams WHERE name = 'Bucks'));

-- Joueurs Nuggets
INSERT INTO players (first_name, last_name, position, team_id) VALUES
('Nikola', 'Jokic', 'C', (SELECT id FROM teams WHERE name = 'Nuggets')),
('Jamal', 'Murray', 'PG', (SELECT id FROM teams WHERE name = 'Nuggets'));

-- Matchs (saison 2025)
INSERT INTO games (season, game_date, home_team_id, away_team_id, home_score, away_score, venue) VALUES
(
  2025, '2026-01-10',
  (SELECT id FROM teams WHERE name = 'Celtics'),
  (SELECT id FROM teams WHERE name = 'Lakers'),
  112, 108, 'TD Garden'
),
(
  2025, '2026-01-12',
  (SELECT id FROM teams WHERE name = 'Warriors'),
  (SELECT id FROM teams WHERE name = 'Bucks'),
  118, 121, 'Chase Center'
),
(
  2025, '2026-01-15',
  (SELECT id FROM teams WHERE name = 'Nuggets'),
  (SELECT id FROM teams WHERE name = 'Celtics'),
  104, 110, 'Ball Arena'
);

-- Statistiques : Tatum (2 matchs)
INSERT INTO player_stats (game_id, player_id, minutes, points, rebounds, assists, steals, blocks, turnovers) VALUES
(
  (SELECT id FROM games WHERE game_date = '2026-01-10'),
  (SELECT id FROM players WHERE first_name = 'Jayson' AND last_name = 'Tatum'),
  38, 32, 8, 5, 1, 1, 3
),
(
  (SELECT id FROM games WHERE game_date = '2026-01-15'),
  (SELECT id FROM players WHERE first_name = 'Jayson' AND last_name = 'Tatum'),
  36, 28, 10, 6, 2, 0, 2
);

-- Statistiques : LeBron (1 match)
INSERT INTO player_stats (game_id, player_id, minutes, points, rebounds, assists, steals, blocks, turnovers) VALUES
(
  (SELECT id FROM games WHERE game_date = '2026-01-10'),
  (SELECT id FROM players WHERE first_name = 'LeBron' AND last_name = 'James'),
  39, 27, 7, 9, 1, 1, 4
);

-- Statistiques : Curry (1 match)
INSERT INTO player_stats (game_id, player_id, minutes, points, rebounds, assists, steals, blocks, turnovers) VALUES
(
  (SELECT id FROM games WHERE game_date = '2026-01-12'),
  (SELECT id FROM players WHERE first_name = 'Stephen' AND last_name = 'Curry'),
  35, 34, 5, 6, 2, 0, 3
);

-- Statistiques : Giannis (1 match)
INSERT INTO player_stats (game_id, player_id, minutes, points, rebounds, assists, steals, blocks, turnovers) VALUES
(
  (SELECT id FROM games WHERE game_date = '2026-01-12'),
  (SELECT id FROM players WHERE first_name = 'Giannis' AND last_name = 'Antetokounmpo'),
  37, 31, 12, 5, 1, 2, 3
);

-- Statistiques : Jokic (1 match)
INSERT INTO player_stats (game_id, player_id, minutes, points, rebounds, assists, steals, blocks, turnovers) VALUES
(
  (SELECT id FROM games WHERE game_date = '2026-01-15'),
  (SELECT id FROM players WHERE first_name = 'Nikola' AND last_name = 'Jokic'),
  34, 22, 14, 11, 1, 1, 2
);

COMMIT;