-- Activation des clés étrangères
PRAGMA foreign_keys = ON;

-- Table des équipes NBA
CREATE TABLE IF NOT EXISTS teams (
    id   INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE, -- Nom de l'équipe
    city TEXT NOT NULL         -- Ville de l'équipe
);

-- Table des joueurs
CREATE TABLE IF NOT EXISTS players (
    id         INTEGER PRIMARY KEY,
    first_name TEXT NOT NULL,  -- Prénom du joueur
    last_name  TEXT NOT NULL,  -- Nom du joueur
    position   TEXT NOT NULL CHECK (position IN ('PG','SG','SF','PF','C','G','F')),
    team_id    INTEGER,        -- Équipe actuelle du joueur
    FOREIGN KEY (team_id) REFERENCES teams(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    UNIQUE (first_name, last_name, team_id) -- Empêche les doublons dans une équipe
);

-- Index pour accélérer les recherches par équipe
CREATE INDEX idx_players_team
ON players(team_id);

-- Table des matchs
CREATE TABLE IF NOT EXISTS games (
    id            INTEGER PRIMARY KEY,
    season        INTEGER NOT NULL CHECK (season >= 1900), -- Saison NBA
    game_date     TEXT NOT NULL,                            -- Date du match
    home_team_id  INTEGER NOT NULL,                         -- Équipe à domicile
    away_team_id  INTEGER NOT NULL,                         -- Équipe à l'extérieur
    home_score    INTEGER NOT NULL CHECK (home_score >= 0), -- Score domicile
    away_score    INTEGER NOT NULL CHECK (away_score >= 0), -- Score extérieur
    venue         TEXT,                                     -- Salle du match
    FOREIGN KEY (home_team_id) REFERENCES teams(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (away_team_id) REFERENCES teams(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CHECK (home_team_id <> away_team_id),                   -- Équipes différentes
    UNIQUE (season, game_date, home_team_id, away_team_id) -- Match unique
);

-- Index pour optimiser les requêtes sur les matchs
CREATE INDEX idx_games_date ON games(game_date);
CREATE INDEX idx_games_home ON games(home_team_id);
CREATE INDEX idx_games_away ON games(away_team_id);

-- Table des statistiques par joueur et par match
CREATE TABLE IF NOT EXISTS player_stats (
    id        INTEGER PRIMARY KEY,
    game_id   INTEGER NOT NULL, -- Match concerné
    player_id INTEGER NOT NULL, -- Joueur concerné
    minutes   REAL CHECK (minutes IS NULL OR (minutes >= 0 AND minutes <= 60)),
    points    INTEGER NOT NULL DEFAULT 0,
    rebounds  INTEGER NOT NULL DEFAULT 0,
    assists   INTEGER NOT NULL DEFAULT 0,
    steals    INTEGER NOT NULL DEFAULT 0,
    blocks    INTEGER NOT NULL DEFAULT 0,
    turnovers INTEGER NOT NULL DEFAULT 0,
    FOREIGN KEY (game_id) REFERENCES games(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (player_id) REFERENCES players(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (game_id, player_id) -- Une ligne par joueur et par match
);

-- Index pour optimiser les statistiques
CREATE INDEX idx_stats_player ON player_stats(player_id);
CREATE INDEX idx_stats_game ON player_stats(game_id);

-- Vue regroupant les informations principales des matchs
CREATE VIEW IF NOT EXISTS v_games AS
SELECT
    g.id,
    g.season,
    g.game_date,
    ht.city || ' ' || ht.name AS home_team,
    at.city || ' ' || at.name AS away_team,
    g.home_score,
    g.away_score,
    g.venue
FROM games g
JOIN teams ht ON ht.id = g.home_team_id
JOIN teams at ON at.id = g.away_team_id;

-- Vue regroupant les statistiques des joueurs avec le contexte du match
CREATE VIEW IF NOT EXISTS v_player_game_stats AS
SELECT
    ps.id,
    ps.game_id,
    g.season,
    g.game_date,
    p.id AS player_id,
    p.first_name,
    p.last_name,
    p.position,
    t.city || ' ' || t.name AS player_team,
    ht.city || ' ' || ht.name AS home_team,
    at.city || ' ' || at.name AS away_team,
    ps.minutes,
    ps.points,
    ps.rebounds,
    ps.assists,
    ps.steals,
    ps.blocks,
    ps.turnovers
FROM player_stats ps
JOIN players p ON p.id = ps.player_id
LEFT JOIN teams t ON t.id = p.team_id
JOIN games g ON g.id = ps.game_id
JOIN teams ht ON ht.id = g.home_team_id
JOIN teams at ON at.id = g.away_team_id;
