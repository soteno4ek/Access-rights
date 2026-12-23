-- 5.1 Владелец видит всё
SELECT count(*) AS lessons_total FROM Teacher.lessons;
SELECT count(*) AS students_total FROM Teacher.students;

-- 5.2 Администратор
SET ROLE admin_center;
SELECT count(*) AS lessons_total FROM Teacher.lessons;
SELECT student_id, name, email FROM Teacher.students LIMIT 3;
INSERT INTO Teacher.subjects (subject_id, name) VALUES (6, 'География');
DELETE FROM Teacher.subjects WHERE subject_id = 6;
RESET ROLE;

-- 5.3 Бухгалтер
SET ROLE accountant;
SELECT count(*) FROM Teacher.payments;
SELECT student_id, name, phone FROM Teacher.students LIMIT 3;
SELECT email FROM Teacher.students LIMIT 1;
INSERT INTO Teacher.payments (payment_id, subscription_id, payment_date, amount, method, status) VALUES (100, 1, DATE '2026-12-01', 1500, 'Карта', 'Оплачено');
DELETE FROM Teacher.payments WHERE payment_id = 100;
RESET ROLE;

-- 5.4 Репетитор Александра
SET ROLE tutor_aleksandrova;
SELECT count(*) FROM Teacher.lessons;
SELECT lesson_id, name, status FROM Teacher.lessons ORDER BY lesson_id;
UPDATE Teacher.lessons SET status = 'Проведено', comment = 'Обновлено' WHERE lesson_id = 2;
UPDATE Teacher.lessons SET status = 'Проведено', comment = 'Обновлено' WHERE lesson_id = 1;
UPDATE Teacher.lessons SET lesson_date = DATE '2027-01-01' WHERE lesson_id = 1;
SELECT count(*) FROM Teacher.payments;
SELECT student_id, name FROM Teacher.students;
SELECT phone FROM Teacher.students LIMIT 1;
RESET ROLE;

-- 5.5 Ученик Шамешов
SET ROLE student_shameshov;
SELECT * FROM Teacher.subscriptions ORDER BY subscription_id;
SELECT payment_id, amount, status FROM Teacher.payments ORDER BY payment_id;
SELECT lesson_id, name, lesson_date FROM Teacher.lessons ORDER BY lesson_id;
SELECT teacher_id, name FROM Teacher.teachers ORDER BY teacher_id;
SELECT phone FROM Teacher.teachers LIMIT 1;
UPDATE Teacher.students SET phone = '+79990000000', email = 'new@mail.ru' WHERE student_id = 1;
UPDATE Teacher.students SET name = 'Изменённое имя' WHERE student_id = 1;
RESET ROLE;

-- 5.6 Второй репетитор через группу
SET ROLE tutor_kuznetsova;
SELECT count(*) FROM Teacher.lessons;
SELECT lesson_id, name FROM Teacher.lessons ORDER BY lesson_id;
RESET ROLE;

-- Членство в группах
SELECT r.rolname AS group_name, m.rolname AS member_name
FROM pg_auth_members am
JOIN pg_roles r ON r.oid = am.roleid
JOIN pg_roles m ON m.oid = am.member
WHERE r.rolname LIKE 'g_%'
ORDER BY r.rolname, m.rolname;
