create database valorant;
use valorant;
CREATE TABLE team (
    team_id INT PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(100) NOT NULL UNIQUE,
    region VARCHAR(50) NOT NULL
);
CREATE TABLE player (
    player_id INT PRIMARY KEY AUTO_INCREMENT,
    player_name VARCHAR(100) NOT NULL,
    age INT NOT NULL CHECK (age BETWEEN 16 AND 35),
    role VARCHAR(50) NOT NULL,
    team_id INT,
    FOREIGN KEY (team_id) REFERENCES team(team_id)
);
CREATE TABLE tournament (
    tournament_id INT PRIMARY KEY AUTO_INCREMENT,
    tournament_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    prize_pool DECIMAL(12,2) CHECK (prize_pool >= 0)
);
CREATE TABLE match_table (
    match_id INT PRIMARY KEY AUTO_INCREMENT,
    tournament_id INT NOT NULL,
    team1_id INT NOT NULL,
    team2_id INT NOT NULL,
    team1_score INT CHECK (team1_score BETWEEN 0 AND 13),
    team2_score INT CHECK (team2_score BETWEEN 0 AND 13),
    FOREIGN KEY (tournament_id) REFERENCES tournament(tournament_id),
    FOREIGN KEY (team1_id) REFERENCES team(team_id),
    FOREIGN KEY (team2_id) REFERENCES team(team_id)
);
CREATE TABLE match_stats (
    stat_id INT PRIMARY KEY AUTO_INCREMENT,
    match_id INT NOT NULL,
    player_id INT NOT NULL,
    kills INT CHECK (kills >= 0),
    deaths INT CHECK (deaths >= 0),
    assists INT CHECK (assists >= 0),
    FOREIGN KEY (match_id) REFERENCES match_table(match_id),
    FOREIGN KEY (player_id) REFERENCES player(player_id)
);
INSERT INTO team (team_name, region) VALUES
('Paper Rex', 'Asia'),
('FNATIC', 'EMEA'),
('Gen.G', 'APAC'),
('Sentinels', 'NA'),
('G2 Esports', 'EMEA'),
('NRG', 'NA'),
('LOUD', 'BR');


INSERT INTO player (player_name, age, role, team_id) VALUES
('f0rsakeN', 22, 'Duelist', 1),
('Apex', 23, 'Controller', 1),
('Alfajer', 21, 'Sentinel', 2),
('Chronicle', 22, 'Flex', 2),
('t3xture', 24, 'Duelist', 3),
('zekken', 23, 'Controller', 4),
('leaf', 21, 'Duelist', 5),
('trent', 20, 'Initiator', 5),
('mada', 22, 'Flex', 6),
('Aspas', 21, 'Duelist', 7);

INSERT INTO tournament (tournament_name, location, prize_pool) VALUES
('VCT Masters Tokyo', 'Tokyo', 100000),
('VCT Champions LA', 'Los Angeles', 200000),
('Valorant World Cup', 'Berlin', 300000);
INSERT INTO match_table (tournament_id, team1_id, team2_id, team1_score, team2_score) VALUES
(1, 1, 2, 13, 10),
(1, 3, 4, 13, 11),
(2, 5, 6, 8, 13),
(2, 1, 5, 13, 9),
(3, 2, 3, 11, 13),
(3, 4, 7, 12, 13);
INSERT INTO match_stats (match_id, player_id, kills, deaths, assists) VALUES
(1, 1, 24, 15, 6),
(1, 3, 18, 17, 4),
(2, 5, 26, 14, 7),
(3, 7, 19, 13, 5),
(4, 1, 22, 16, 8),
(4, 8, 17, 20, 9),
(5, 3, 20, 15, 5),
(6, 10, 25, 12, 6);

SELECT * FROM team;
SELECT * FROM player;
SELECT * FROM tournament;
SELECT * FROM match_table;
SELECT * FROM match_stats;

SELECT m.match_id,t1.team_name AS Team1,t2.team_name AS Team2,m.team1_score,m.team2_score,tour.tournament_name
FROM match_table m
INNER JOIN team t1 ON m.team1_id = t1.team_id
INNER JOIN team t2 ON m.team2_id = t2.team_id
INNER JOIN tournament tour ON m.tournament_id = tour.tournament_id;

SELECT t.team_name,COUNT(m.match_id) AS matches_played
FROM team t
LEFT JOIN match_table m
ON t.team_id = m.team1_id OR t.team_id = m.team2_id
GROUP BY t.team_id;



SELECT p.team_id,COUNT(p.player_id) AS total_players
FROM player p
GROUP BY p.team_id;

SELECT ms.player_id,AVG(ms.kills) AS avg_kills,SUM(ms.kills) AS total_kills
FROM match_stats ms
GROUP BY ms.player_id;

SELECT player_name
FROM player
WHERE player_id IN (
SELECT player_id
FROM match_stats
WHERE kills > (SELECT AVG(kills) FROM match_stats)
);

CREATE VIEW match_summary AS
SELECT
    m.match_id,
    t1.team_name AS Team1,
    t2.team_name AS Team2,
    m.team1_score,
    m.team2_score,
    tour.tournament_name
FROM match_table m
JOIN team t1 ON m.team1_id = t1.team_id
JOIN team t2 ON m.team2_id = t2.team_id
JOIN tournament tour ON m.tournament_id = tour.tournament_id;

SELECT * FROM match_summary;

START TRANSACTION;

INSERT INTO match_table (tournament_id, team1_id, team2_id, team1_score, team2_score)
VALUES (2, 3, 4, 17, 4);

ROLLBACK;
