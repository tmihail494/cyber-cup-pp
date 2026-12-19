-- Выполнять запросы по одному: выделить нужный SELECT и нажать F5.

-- 1. Каталог турниров: сортировка по дате.
SELECT name AS "Турнир", discipline AS "Дисциплина",
       tournament_date AS "Дата", fee AS "Взнос (руб.)",
       capacity AS "Места для команд", prize AS "Призовой фонд (руб.)"
FROM tournaments
ORDER BY tournament_date;

-- 2. Состав каждой команды.
SELECT t.name AS "Команда", p.nickname AS "Игрок",
       CASE WHEN p.nickname = t.captain THEN 'Капитан' ELSE 'Участник' END AS "Роль"
FROM teams t JOIN players p ON p.team_id = t.team_id
ORDER BY t.name, p.nickname;

-- 3. Проверка количества игроков.
SELECT t.name AS "Команда", COUNT(p.player_id) AS "Игроков",
       CASE WHEN COUNT(p.player_id) = 5 THEN 'Состав полный'
            ELSE 'Проверьте состав' END AS "Результат"
FROM teams t LEFT JOIN players p ON p.team_id = t.team_id
GROUP BY t.team_id, t.name
ORDER BY t.name;

-- 4. Заявки и выбранные турниры, расчёт суммы взносов.
SELECT a.application_id AS "Заявка", t.name AS "Команда",
       STRING_AGG(tr.name, ', ' ORDER BY tr.name) AS "Выбранные турниры",
       COUNT(*) AS "Количество турниров",
       SUM(tr.fee) AS "Общая сумма (руб.)",
       CASE a.status WHEN 'accepted' THEN 'Принята'
                     WHEN 'pending' THEN 'На рассмотрении'
                     ELSE 'Отклонена' END AS "Статус"
FROM applications a
JOIN teams t ON t.team_id = a.team_id
JOIN application_tournaments selected ON selected.application_id = a.application_id
JOIN tournaments tr ON tr.tournament_id = selected.tournament_id
GROUP BY a.application_id, t.name, a.status
ORDER BY t.name;

-- 5. Количество подтверждённых заявок и свободные места по турнирам.
SELECT tr.name AS "Турнир", tr.capacity AS "Всего мест",
       COUNT(DISTINCT a.team_id) FILTER (WHERE a.status = 'accepted') AS "Подтверждённые команды",
       tr.capacity - COUNT(DISTINCT a.team_id) FILTER (WHERE a.status = 'accepted') AS "Свободные места"
FROM tournaments tr
LEFT JOIN application_tournaments selected ON selected.tournament_id = tr.tournament_id
LEFT JOIN applications a ON a.application_id = selected.application_id
GROUP BY tr.tournament_id, tr.name, tr.capacity, tr.tournament_date
ORDER BY tr.tournament_date;

-- 6. Индексы таблиц, включая автоматически созданные первичными и уникальными ключами.
SELECT tablename AS "Таблица", indexname AS "Индекс", indexdef AS "Определение"
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('tournaments','teams','players','applications','application_tournaments')
ORDER BY tablename, indexname;
