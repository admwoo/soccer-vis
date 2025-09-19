-- ========================================
-- INITIAL SEED DATA
-- ========================================

-- Insert Manchester United as initial favorite
INSERT INTO teams (name, abbreviation, country, city, is_favorite) 
VALUES ('Manchester United', 'MUN', 'England', 'Manchester', TRUE);

-- Insert current season
INSERT INTO seasons (name, start_date, end_date, is_current) 
VALUES ('2024-25', '2024-08-01', '2025-05-31', TRUE);

-- Insert major competitions
INSERT INTO competitions (name, country, level, season_format) VALUES
('Premier League', 'England', 1, 'league'),
('Champions League', 'Europe', 1, 'group+knockout'),
('Europa League', 'Europe', 2, 'group+knockout'),
('Conference League', 'Europe', 3, 'group+knockout'),
('FA Cup', 'England', 1, 'knockout'),
('Carabao Cup', 'England', 2, 'knockout'),
('Community Shield', 'England', 1, 'knockout');

-- Insert common positions
INSERT INTO positions (name, short_name, position_category) VALUES
('Goalkeeper', 'GK', 'Goalkeeper'),
('Centre-Back', 'CB', 'Defender'),
('Left-Back', 'LB', 'Defender'),
('Right-Back', 'RB', 'Defender'),
('Defensive Midfielder', 'DM', 'Midfielder'),
('Central Midfielder', 'CM', 'Midfielder'),
('Attacking Midfielder', 'AM', 'Midfielder'),
('Left Midfielder', 'LM', 'Midfielder'),
('Right Midfielder', 'RM', 'Midfielder'),
('Left Winger', 'LW', 'Forward'),
('Right Winger', 'RW', 'Forward'),
('Central Forward', 'CF', 'Forward'),
('Striker', 'ST', 'Forward');