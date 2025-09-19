
-- Competitions (English Premier League, Champions League, etc.)
CREATE TABLE competitions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOTNULL UNIQUE,
    country VARCHAR(50),
    level INTEGER,
    seaon_format VARCHAR(20),
    fbref_id VARCHAR(50) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Teams (Manchester United, Liverpool, etc.)
CREATE TABLE teams (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    abreviation VARCHAR(20),
    country VARCHAR(50),
    city VARCHAR(100),
    fbref_id VARCHAR(50) UNIQUE,
    is_favorite BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seasons (2023-24, 2024-25, etc.)
CREATE TABLE seasons (
    id SERIAL PRIMARY KEY,
    name VARCHAR(20) NOT NULL UNIQUE, -- "2024-25"
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_current BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Player positions (more detailed than basic GK/DEF/MID/FWD)
CREATE TABLE positions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE, -- "Centre-Back", "Right-Back", etc.
    abbreviation VARCHAR(5), -- "CB", "RB", etc.
    position_category VARCHAR(20), -- "Goalkeeper", "Defender", "Midfielder", "Forward"
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========================================
-- PLAYER DATA
-- ========================================

-- Players
CREATE TABLE players (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    full_name VARCHAR(150),
    date_of_birth DATE,
    nationality VARCHAR(50),
    height_cm INTEGER,
    weight_kg INTEGER,
    preferred_foot VARCHAR(10), -- 'left', 'right', 'both'
    position_id INTEGER REFERENCES positions(id),
    jersey_number INTEGER,
    fbref_id VARCHAR(50) UNIQUE,
    market_value_euros INTEGER,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Player contracts/transfers (track when players join/leave teams)
CREATE TABLE player_team_contracts (
    id SERIAL PRIMARY KEY,
    player_id INTEGER REFERENCES players(id),
    team_id INTEGER REFERENCES teams(id),
    season_id INTEGER REFERENCES seasons(id),
    jersey_number INTEGER,
    start_date DATE NOT NULL,
    end_date DATE, -- NULL if current
    transfer_fee_euros INTEGER,
    loan_deal BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(player_id, team_id, season_id)
);

-- ========================================
-- MATCH DATA (CORE)
-- ========================================

-- Matches - the heart of the database
CREATE TABLE matches (
    id SERIAL PRIMARY KEY,
    fbref_match_id VARCHAR(50) UNIQUE NOT NULL,
    competition_id INTEGER REFERENCES competitions(id),
    season_id INTEGER REFERENCES seasons(id),
    date DATE NOT NULL,
    kickoff_time TIME,
    matchweek INTEGER,
    
    -- Teams
    home_team_id INTEGER REFERENCES teams(id),
    away_team_id INTEGER REFERENCES teams(id),
    
    -- Basic result
    home_goals INTEGER DEFAULT 0,
    away_goals INTEGER DEFAULT 0,
    home_goals_half_time INTEGER DEFAULT 0,
    away_goals_half_time INTEGER DEFAULT 0,
    
    -- Match status and details
    status VARCHAR(20) DEFAULT 'scheduled', -- 'scheduled', 'live', 'completed', 'postponed'
    attendance INTEGER,
    referee VARCHAR(100),
    stadium VARCHAR(100),
    weather VARCHAR(100),
    temperature_celsius INTEGER,
    
    -- Result from Man United perspective (for easy querying)
    favorite_team_result VARCHAR(1), -- 'W', 'D', 'L', NULL (if Man United not playing)
    favorite_is_home BOOLEAN, -- TRUE if Man United playing at home
    
    -- Metadata
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========================================
-- MATCH STATISTICS
-- ========================================

-- Team-level match statistics
CREATE TABLE match_team_stats (
    id SERIAL PRIMARY KEY,
    match_id INTEGER REFERENCES matches(id),
    team_id INTEGER REFERENCES teams(id),
    is_home_team BOOLEAN NOT NULL,
    
    -- Possession and general play
    possession_percent DECIMAL(5,2),
    pass_completion_percent DECIMAL(5,2),
    passes_attempted INTEGER DEFAULT 0,
    passes_completed INTEGER DEFAULT 0,
    
    -- Attacking stats
    shots INTEGER DEFAULT 0,
    shots_on_target INTEGER DEFAULT 0,
    shots_off_target INTEGER DEFAULT 0,
    shots_blocked INTEGER DEFAULT 0,
    expected_goals DECIMAL(4,2) DEFAULT 0.00,
    corners INTEGER DEFAULT 0,
    crosses INTEGER DEFAULT 0,
    touches_penalty_area INTEGER DEFAULT 0,
    
    -- Defending stats
    tackles INTEGER DEFAULT 0,
    interceptions INTEGER DEFAULT 0,
    blocks INTEGER DEFAULT 0,
    clearances INTEGER DEFAULT 0,
    
    -- Discipline
    fouls_committed INTEGER DEFAULT 0,
    fouls_suffered INTEGER DEFAULT 0,
    yellow_cards INTEGER DEFAULT 0,
    red_cards INTEGER DEFAULT 0,
    
    -- Set pieces
    penalties_awarded INTEGER DEFAULT 0,
    penalties_conceded INTEGER DEFAULT 0,
    offsides INTEGER DEFAULT 0,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(match_id, team_id)
);

-- Individual player performance in matches
CREATE TABLE match_player_stats (
    id SERIAL PRIMARY KEY,
    match_id INTEGER REFERENCES matches(id),
    player_id INTEGER REFERENCES players(id),
    team_id INTEGER REFERENCES teams(id),
    
    -- Playing time
    minutes_played INTEGER DEFAULT 0,
    started BOOLEAN DEFAULT FALSE,
    position VARCHAR(20), -- Position played in this specific match
    
    -- Basic stats
    goals INTEGER DEFAULT 0,
    assists INTEGER DEFAULT 0,
    shots INTEGER DEFAULT 0,
    shots_on_target INTEGER DEFAULT 0,
    expected_goals DECIMAL(4,2) DEFAULT 0.00,
    expected_assists DECIMAL(4,2) DEFAULT 0.00,
    
    -- Passing
    passes_attempted INTEGER DEFAULT 0,
    passes_completed INTEGER DEFAULT 0,
    pass_completion_percent DECIMAL(5,2),
    key_passes INTEGER DEFAULT 0,
    crosses_attempted INTEGER DEFAULT 0,
    crosses_successful INTEGER DEFAULT 0,
    
    -- Defending
    tackles INTEGER DEFAULT 0,
    tackles_won INTEGER DEFAULT 0,
    interceptions INTEGER DEFAULT 0,
    blocks INTEGER DEFAULT 0,
    clearances INTEGER DEFAULT 0,
    duels_won INTEGER DEFAULT 0,
    duels_lost INTEGER DEFAULT 0,
    
    -- Discipline and events
    yellow_cards INTEGER DEFAULT 0,
    red_cards INTEGER DEFAULT 0,
    fouls_committed INTEGER DEFAULT 0,
    fouls_suffered INTEGER DEFAULT 0,
    offsides INTEGER DEFAULT 0,
    
    -- Advanced stats (can be calculated later)
    touches INTEGER DEFAULT 0,
    touches_penalty_area INTEGER DEFAULT 0,
    dribbles_attempted INTEGER DEFAULT 0,
    dribbles_successful INTEGER DEFAULT 0,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(match_id, player_id)
);

-- ========================================
-- MATCH EVENTS (Goals, Cards, Subs)
-- ========================================

CREATE TABLE match_events (
    id SERIAL PRIMARY KEY,
    match_id INTEGER REFERENCES matches(id),
    player_id INTEGER REFERENCES players(id),
    team_id INTEGER REFERENCES teams(id),
    
    -- Event details
    event_type VARCHAR(20) NOT NULL, -- 'goal', 'yellow_card', 'red_card', 'substitution_on', 'substitution_off'
    minute INTEGER NOT NULL,
    added_time INTEGER DEFAULT 0,
    half INTEGER DEFAULT 1, -- 1 = first half, 2 = second half, etc.
    
    -- Goal-specific details
    goal_type VARCHAR(20), -- 'open_play', 'penalty', 'free_kick', 'corner', 'own_goal'
    assist_player_id INTEGER REFERENCES players(id),
    body_part VARCHAR(15), -- 'right_foot', 'left_foot', 'head', 'other'
    
    -- Position on field (for shot maps later)
    x_coordinate DECIMAL(5,2), -- 0-100 (percentage of field length)
    y_coordinate DECIMAL(5,2), -- 0-100 (percentage of field width)
    
    -- Substitution details
    substituted_player_id INTEGER REFERENCES players(id), -- who came off
    
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========================================
-- DATA QUALITY & METADATA
-- ========================================

-- Track data collection jobs
CREATE TABLE data_collection_log (
    id SERIAL PRIMARY KEY,
    collection_type VARCHAR(50), -- 'matches', 'player_stats', 'team_stats'
    source VARCHAR(50), -- 'fbref', 'understat'
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    records_processed INTEGER,
    records_successful INTEGER,
    records_failed INTEGER,
    error_details TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- VIEWS
-- =============================================

CREATE VIEW match_results AS
SELECT 
    m.id,
    m.date,
    m.fbref_match_id,
    ht.name AS home_team,
    at.name AS away_team,
    m.home_goals,
    m.away_goals,
    CASE 
        WHEN m.home_goals > m.away_goals THEN ht.name
        WHEN m.away_goals > m.home_goals THEN at.name
        ELSE 'Draw'
    END AS winner,
    c.name AS competition,
    s.name AS season,
    m.matchweek,
    m.attendance
FROM matches m
JOIN teams ht ON m.home_team_id = ht.id
JOIN teams at ON m.away_team_id = at.id
JOIN competitions c ON m.competition_id = c.id
JOIN seasons s ON m.season_id = s.id
ORDER BY m.date DESC;

-- View for favorite teams' matches only
CREATE VIEW favorite_team_matches AS
SELECT 
    mr.*,
    ft.name AS favorite_team,           -- Which favorite team is playing
    CASE 
        WHEN mr.home_team = ft.name THEN mr.away_team
        ELSE mr.home_team
    END AS opponent,                    -- Always shows the opponent
    CASE 
        WHEN mr.home_team = ft.name THEN TRUE
        ELSE FALSE  
    END AS favorite_is_home,               -- Is favorite team playing at home?
    CASE
        WHEN mr.home_team = ft.name AND mr.home_goals > mr.away_goals THEN 'W'
        WHEN mr.away_team = ft.name AND mr.away_goals > mr.home_goals THEN 'W'
        WHEN mr.home_goals = mr.away_goals THEN 'D'
        ELSE 'L'
    END AS result                       -- Result from favorite team's perspective
FROM match_results mr
JOIN teams ft ON (mr.home_team = ft.name OR mr.away_team = ft.name)
WHERE ft.is_favorite = TRUE            -- Only include favorite teams
ORDER BY mr.date DESC;

-- View for all Premier League matches (broader context)
CREATE VIEW premier_league_matches AS
SELECT mr.*
FROM match_results mr
WHERE mr.competition = 'Premier League'
ORDER BY mr.date DESC;

-- ========================================
-- INDEXES FOR PERFORMANCE
-- ========================================

-- Match queries (most common)
CREATE INDEX idx_matches_date ON matches(date DESC);
CREATE INDEX idx_matches_season ON matches(season_id);
CREATE INDEX idx_matches_teams ON matches(home_team_id, away_team_id);
CREATE INDEX idx_matches_favorite ON matches(favorite_team_result) WHERE favorite_team_result IS NOT NULL;

-- Player stats queries
CREATE INDEX idx_match_player_stats_match ON match_player_stats(match_id);
CREATE INDEX idx_match_player_stats_player ON match_player_stats(player_id);
CREATE INDEX idx_match_player_stats_team ON match_player_stats(team_id);

-- Event queries
CREATE INDEX idx_match_events_match ON match_events(match_id);
CREATE INDEX idx_match_events_player ON match_events(player_id);
CREATE INDEX idx_match_events_type ON match_events(event_type);

-- Team stats
CREATE INDEX idx_match_team_stats_match_team ON match_team_stats(match_id, team_id);

-- FBref ID lookups (for data collection)
CREATE INDEX idx_teams_fbref ON teams(fbref_id);
CREATE INDEX idx_players_fbref ON players(fbref_id);
CREATE INDEX idx_matches_fbref ON matches(fbref_match_id);