-- Заполнение демонстрационными данными. Выполнить после 01_schema.sql.
BEGIN;

-- Значения соответствуют tournaments.json проекта.
INSERT INTO tournaments (tournament_id, name, discipline, tournament_date, fee, capacity, prize)
VALUES
    ('cs', 'CS2 Winter Cup', 'Counter-Strike 2', '2026-12-26', 2000, 16, 20000),
    ('dota', 'Dota 2 Battle', 'Dota 2', '2026-12-27', 2500, 8, 15000),
    ('valorant', 'Valorant Challenge', 'Valorant', '2026-12-28', 1500, 16, 10000);

-- Названия команд, ники и контакты вымышлены.
INSERT INTO teams (name, captain, email)
VALUES ('Night Wolves', 'Wolf', 'wolf@example.com'),
       ('Pixel Storm', 'Pixel', 'pixel@example.com'),
       ('Neon Squad', 'Neon', 'neon@example.com');

INSERT INTO players (team_id, nickname)
SELECT t.team_id, p.nickname
FROM (VALUES
    ('Night Wolves', 'Wolf'), ('Night Wolves', 'Frost'), ('Night Wolves', 'Echo'),
    ('Night Wolves', 'Blade'), ('Night Wolves', 'Ghost'),
    ('Pixel Storm', 'Pixel'), ('Pixel Storm', 'Volt'), ('Pixel Storm', 'Raven'),
    ('Pixel Storm', 'Flash'), ('Pixel Storm', 'Storm'),
    ('Neon Squad', 'Neon'), ('Neon Squad', 'Sky'), ('Neon Squad', 'Zero'),
    ('Neon Squad', 'Nova'), ('Neon Squad', 'Spark')
) AS p(team_name, nickname)
JOIN teams t ON t.name = p.team_name;

INSERT INTO applications (team_id, created_at, status)
SELECT t.team_id, a.created_at::timestamp, a.status
FROM (VALUES ('Night Wolves', '2026-12-18 15:00:00', 'accepted'),
             ('Pixel Storm', '2026-12-19 10:00:00', 'pending'),
             ('Neon Squad', '2026-12-19 12:00:00', 'accepted')
) AS a(team_name, created_at, status)
JOIN teams t ON t.name = a.team_name;

INSERT INTO application_tournaments (application_id, tournament_id)
SELECT a.application_id, v.tournament_id
FROM (VALUES ('Night Wolves', 'cs'), ('Night Wolves', 'dota'),
             ('Pixel Storm', 'valorant'), ('Neon Squad', 'cs'),
             ('Neon Squad', 'valorant')
) AS v(team_name, tournament_id)
JOIN teams t ON t.name = v.team_name
JOIN applications a ON a.team_id = t.team_id;

COMMIT;
