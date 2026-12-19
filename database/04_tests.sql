-- Проверка контрольных значений и ограничений на демонстрационных данных.
-- Выполнить файл целиком после заполнения. Тестовые изменения откатываются.
BEGIN;

DO $$
BEGIN
    IF (SELECT count(*) FROM tournaments) <> 3
       OR (SELECT count(*) FROM teams) <> 3
       OR (SELECT count(*) FROM players) <> 15
       OR (SELECT count(*) FROM applications) <> 3
       OR (SELECT count(*) FROM application_tournaments) <> 5 THEN
        RAISE EXCEPTION 'Не совпадает количество записей';
    END IF;
    IF EXISTS (
        SELECT t.team_id FROM teams t LEFT JOIN players p ON p.team_id = t.team_id
        GROUP BY t.team_id HAVING count(p.player_id) <> 5
    ) THEN
        RAISE EXCEPTION 'В команде не пять игроков';
    END IF;
    IF (SELECT sum(tr.fee)
        FROM applications a JOIN teams t ON a.team_id = t.team_id
        JOIN application_tournaments selected ON selected.application_id = a.application_id
        JOIN tournaments tr ON tr.tournament_id = selected.tournament_id
        WHERE t.name = 'Night Wolves') IS DISTINCT FROM 4500::numeric THEN
        RAISE EXCEPTION 'Неверная сумма взносов Night Wolves';
    END IF;

    BEGIN
        UPDATE tournaments SET fee = -1 WHERE tournament_id = 'cs';
        RAISE EXCEPTION 'Отрицательный взнос не был отклонён';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE 'OK: отрицательный взнос отклонён (CHECK)';
    END;

    BEGIN
        INSERT INTO application_tournaments (application_id, tournament_id)
        SELECT application_id, tournament_id FROM application_tournaments LIMIT 1;
        RAISE EXCEPTION 'Повторный выбор не был отклонён';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'OK: повторный выбор отклонён (PRIMARY KEY)';
    END;

    BEGIN
        INSERT INTO application_tournaments (application_id, tournament_id)
        SELECT min(application_id), 'invalid' FROM applications;
        RAISE EXCEPTION 'Несуществующий турнир не был отклонён';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'OK: несуществующий турнир отклонён (FOREIGN KEY)';
    END;

    RAISE NOTICE 'OK: количество записей, составы и сумма взносов проверены';
END;
$$;

ROLLBACK;

