DROP SCHEMA IF EXISTS Teacher CASCADE;
DROP SCHEMA IF EXISTS security CASCADE;

CREATE SCHEMA Teacher;

CREATE TABLE Teacher.subjects (
    subject_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL CHECK (LENGTH(TRIM(name)) BETWEEN 3 AND 100)
);

CREATE TABLE Teacher.teachers (
    teacher_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL CHECK (LENGTH(TRIM(name)) BETWEEN 3 AND 100),
    phone TEXT,
    email TEXT,
    address TEXT
);

CREATE TABLE Teacher.students (
    student_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL CHECK (LENGTH(TRIM(name)) BETWEEN 3 AND 100),
    phone TEXT,
    email TEXT,
    address TEXT
);

CREATE TABLE Teacher.teacher_subjects (
    teacher_id INTEGER NOT NULL REFERENCES Teacher.teachers(teacher_id),
    subject_id INTEGER NOT NULL REFERENCES Teacher.subjects(subject_id),
    PRIMARY KEY (teacher_id, subject_id)
);

CREATE TABLE Teacher.subscriptions (
    subscription_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES Teacher.students(student_id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    lessons_left INTEGER NOT NULL CHECK (lessons_left >= 0),
    CHECK (end_date >= start_date)
);

CREATE TABLE Teacher.lessons (
    lesson_id INTEGER PRIMARY KEY,
    teacher_id INTEGER NOT NULL REFERENCES Teacher.teachers(teacher_id),
    subject_id INTEGER NOT NULL REFERENCES Teacher.subjects(subject_id),
    name TEXT NOT NULL CHECK (LENGTH(TRIM(name)) BETWEEN 3 AND 100),
    lesson_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('Запланировано', 'Проведено', 'Отменено')),
    format TEXT NOT NULL CHECK (format IN ('Офлайн', 'Онлайн')),
    link TEXT,
    place TEXT,
    room INTEGER,
    comment TEXT,
    CHECK (end_time > start_time),
    CHECK (
        (format = 'Онлайн' AND link IS NOT NULL AND place IS NULL AND room IS NULL)
        OR
        (format = 'Офлайн' AND link IS NULL AND place IS NOT NULL)
    ),
    CHECK (
        (place = 'Кабинет' AND room IS NOT NULL)
        OR (place IN ('Дом репетитора', 'Дом ученика') AND room IS NULL)
        OR (place IS NULL AND format = 'Онлайн')
    )
);

CREATE TABLE Teacher.payments (
    payment_id INTEGER PRIMARY KEY,
    subscription_id INTEGER NOT NULL REFERENCES Teacher.subscriptions(subscription_id),
    payment_date DATE NOT NULL,
    amount NUMERIC(8,2) NOT NULL CHECK (amount > 0),
    method TEXT NOT NULL CHECK (method IN ('Наличные', 'Карта', 'Перевод')),
    status TEXT NOT NULL CHECK (status IN ('Оплачено', 'Ожидает', 'Возврат'))
);

CREATE TABLE Teacher.registrations (
    lesson_id INTEGER NOT NULL REFERENCES Teacher.lessons(lesson_id),
    payment_id INTEGER NOT NULL REFERENCES Teacher.payments(payment_id),
    PRIMARY KEY (lesson_id, payment_id)
);

INSERT INTO Teacher.subjects (subject_id, name) VALUES
(1, 'Физика'),
(2, 'Математика'),
(3, 'Информатика'),
(4, 'Химия'),
(5, 'Биология');

INSERT INTO Teacher.teachers (teacher_id, name, phone, email, address) VALUES
(1, 'Александрова А. А.', '79845261262', 'Aleks@gmail.com', 'ул. Пушкина 10'),
(2, 'Федоровцева О. Н.', '79826549281', 'fed@gmail.com', 'ул. Гоголя 5'),
(3, 'Смирнов П. В.', '79811111111', 'smirnov@gmail.com', 'ул. Чехова 15'),
(4, 'Кузнецова Е. А.', '79844444444', 'kuz@gmail.com', 'ул. Толстого 20'),
(5, 'Морозов Д. К.', '79866666666', 'morozov@gmail.com', 'ул. Некрасова 7');

INSERT INTO Teacher.students (student_id, name, phone, email, address) VALUES
(1, 'Шамешов О. Н.', '79827403952', 'nelox@gmail.com', 'ул. Ленина 3'),
(2, 'Крывчун Н. Е.', '79863216546', 'to4nonelox@gmail.com', 'ул. Мира 8'),
(3, 'Трубицин Т. А.', '79824568745', 'eshka@gmail.com', 'ул. Гагарина 12'),
(4, 'Иванов И. И.', '79822222222', 'ivanov@gmail.com', 'ул. Пушкина 5'),
(5, 'Петров П. П.', '79833333333', 'petrov@gmail.com', 'ул. Советская 14'),
(6, 'Сидоров С. С.', '79855555555', 'sidorov@gmail.com', 'ул. Кирова 22'),
(7, 'Николаев Н. Н.', '79877777777', 'nikolaev@gmail.com', 'ул. Лермонтова 9'),
(8, 'Орлов О. О.', '79888888888', 'orlov@gmail.com', 'ул. Достоевского 11'),
(9, 'Волков В. В.', '79899999999', 'volkov@gmail.com', 'ул. Тютчева 18'),
(10, 'Зайцев З. З.', '79800000000', 'zaitsev@gmail.com', 'ул. Фета 4');

INSERT INTO Teacher.teacher_subjects (teacher_id, subject_id) VALUES
(1,1),(1,2),(2,1),(2,2),(2,3),(3,1),(3,2),(3,3),(4,3),(4,4),(4,5),(5,4),(5,5);

INSERT INTO Teacher.subscriptions (subscription_id, student_id, start_date, end_date, lessons_left) VALUES
(1, 1, DATE '2026-10-11', DATE '2026-11-11', 8),
(2, 2, DATE '2026-10-11', DATE '2026-11-11', 10),
(3, 3, DATE '2026-10-05', DATE '2026-11-05', 6),
(4, 2, DATE '2026-10-27', DATE '2026-11-27', 15),
(5, 4, DATE '2026-10-01', DATE '2026-11-01', 12),
(6, 5, DATE '2026-10-15', DATE '2026-11-15', 8),
(7, 6, DATE '2026-10-20', DATE '2026-11-20', 10),
(8, 7, DATE '2026-10-25', DATE '2026-11-25', 6),
(9, 8, DATE '2026-11-01', DATE '2026-12-01', 15),
(10, 9, DATE '2026-11-05', DATE '2026-12-05', 10),
(11, 1, DATE '2026-11-15', DATE '2026-12-15', 12),
(12, 10, DATE '2026-11-10', DATE '2026-12-10', 8),
(14, 4, DATE '2026-11-15', DATE '2026-12-15', 6),
(15, 5, DATE '2026-11-20', DATE '2026-12-20', 10);

INSERT INTO Teacher.lessons (lesson_id, teacher_id, subject_id, name, lesson_date, start_time, end_time, status, format, link, place, room, comment) VALUES
(1, 1, 1, 'Термодинамика', DATE '2026-10-21', TIME '15:30', TIME '17:00', 'Проведено', 'Офлайн', NULL, 'Кабинет', 101, 'Разбор задач'),
(2, 2, 1, 'МКТ', DATE '2026-10-25', TIME '14:15', TIME '15:45', 'Запланировано', 'Онлайн', 'zoom.us/123', NULL, NULL, NULL),
(3, 1, 2, 'Начала математического анализа', DATE '2026-10-25', TIME '17:30', TIME '19:00', 'Отменено', 'Офлайн', NULL, 'Дом ученика', NULL, 'Перенос'),
(4, 2, 1, 'МКТ', DATE '2026-10-28', TIME '14:15', TIME '15:45', 'Запланировано', 'Офлайн', NULL, 'Дом репетитора', NULL, NULL),
(5, 3, 3, 'Алгоритмы', DATE '2026-11-01', TIME '12:00', TIME '13:30', 'Проведено', 'Офлайн', NULL, 'Кабинет', 103, 'Хорошо'),
(6, 1, 1, 'Оптика', DATE '2026-11-02', TIME '16:00', TIME '17:30', 'Проведено', 'Офлайн', NULL, 'Кабинет', 101, NULL),
(7, 2, 2, 'Производная', DATE '2026-11-03', TIME '18:00', TIME '19:30', 'Запланировано', 'Онлайн', 'zoom.us/456', NULL, NULL, NULL),
(8, 4, 4, 'Органика', DATE '2026-11-04', TIME '09:00', TIME '10:30', 'Проведено', 'Офлайн', NULL, 'Кабинет', 104, NULL),
(9, 5, 5, 'Генетика', DATE '2026-11-05', TIME '13:00', TIME '14:30', 'Запланировано', 'Офлайн', NULL, 'Кабинет', 106, NULL),
(10, 1, 2, 'Интегралы', DATE '2026-11-06', TIME '10:00', TIME '11:30', 'Проведено', 'Онлайн', 'zoom.us/789', NULL, NULL, NULL),
(11, 3, 1, 'Электричество', DATE '2026-11-07', TIME '15:00', TIME '16:30', 'Проведено', 'Офлайн', NULL, 'Кабинет', 102, NULL),
(12, 2, 3, 'Базы данных', DATE '2026-11-08', TIME '11:00', TIME '12:30', 'Запланировано', 'Офлайн', NULL, 'Дом репетитора', NULL, NULL),
(13, 4, 5, 'Цитология', DATE '2026-11-09', TIME '14:00', TIME '15:30', 'Отменено', 'Офлайн', NULL, 'Кабинет', 104, 'Отмена'),
(14, 5, 4, 'Неорганика', DATE '2026-11-10', TIME '16:00', TIME '17:30', 'Проведено', 'Офлайн', NULL, 'Кабинет', 106, NULL),
(15, 1, 1, 'Кинематика', DATE '2026-11-11', TIME '17:30', TIME '19:00', 'Запланировано', 'Онлайн', 'zoom.us/111', NULL, NULL, NULL),
(16, 3, 2, 'Логарифмы', DATE '2026-11-12', TIME '09:30', TIME '11:00', 'Проведено', 'Офлайн', NULL, 'Кабинет', 103, NULL),
(17, 2, 1, 'Магнетизм', DATE '2026-11-13', TIME '12:00', TIME '13:30', 'Проведено', 'Офлайн', NULL, 'Дом ученика', NULL, NULL),
(18, 4, 3, 'Программирование', DATE '2026-11-14', TIME '15:00', TIME '16:30', 'Запланировано', 'Онлайн', 'zoom.us/222', NULL, NULL, NULL),
(19, 5, 5, 'Эволюция', DATE '2026-11-15', TIME '11:00', TIME '12:30', 'Проведено', 'Офлайн', NULL, 'Кабинет', 106, NULL),
(20, 1, 2, 'Дифференциалы', DATE '2026-11-16', TIME '14:00', TIME '15:30', 'Запланировано', 'Офлайн', NULL, 'Кабинет', 101, NULL);

INSERT INTO Teacher.payments (payment_id, subscription_id, payment_date, amount, method, status) VALUES
(1, 1, DATE '2026-10-11', 2200, 'Карта', 'Оплачено'),
(2, 2, DATE '2026-08-11', 2200, 'Наличные', 'Оплачено'),
(3, 3, DATE '2026-02-11', 2200, 'Перевод', 'Ожидает'),
(4, 4, DATE '2026-11-24', 2999, 'Карта', 'Возврат'),
(5, 1, DATE '2026-10-11', 2200, 'Карта', 'Оплачено'),
(6, 5, DATE '2026-10-01', 2500, 'Карта', 'Оплачено'),
(7, 1, DATE '2026-10-11', 2200, 'Карта', 'Оплачено'),
(8, 6, DATE '2026-10-15', 2400, 'Наличные', 'Оплачено'),
(9, 7, DATE '2026-10-20', 2600, 'Перевод', 'Оплачено'),
(10, 8, DATE '2026-10-25', 1800, 'Карта', 'Ожидает'),
(11, 9, DATE '2026-11-01', 3000, 'Наличные', 'Оплачено'),
(12, 11, DATE '2026-11-15', 2500, 'Перевод', 'Оплачено'),
(13, 10, DATE '2026-11-05', 2200, 'Карта', 'Оплачено'),
(14, 12, DATE '2026-11-10', 2000, 'Карта', 'Оплачено'),
(15, 14, DATE '2026-11-15', 1800, 'Карта', 'Оплачено'),
(16, 15, DATE '2026-11-20', 2200, 'Перевод', 'Оплачено'),
(17, 3, DATE '2026-02-11', 2200, 'Перевод', 'Оплачено'),
(18, 8, DATE '2026-10-25', 1800, 'Карта', 'Оплачено'),
(19, 11, DATE '2026-11-15', 2500, 'Перевод', 'Возврат'),
(20, 3, DATE '2026-02-11', 2200, 'Перевод', 'Оплачено'),
(21, 7, DATE '2026-10-20', 2600, 'Перевод', 'Оплачено'),
(22, 9, DATE '2026-11-01', 3000, 'Наличные', 'Оплачено'),
(23, 12, DATE '2026-11-10', 2000, 'Карта', 'Оплачено'),
(24, 14, DATE '2026-11-15', 1800, 'Карта', 'Возврат'),
(25, 6, DATE '2026-10-15', 2400, 'Наличные', 'Оплачено');

INSERT INTO Teacher.registrations (lesson_id, payment_id) VALUES
(1,1),(2,2),(3,3),(4,4),(4,5),(5,6),(6,7),(7,8),(8,9),(9,10),(10,11),(11,12),(12,13),(13,14),(14,15),(15,16),(16,17),(17,18),(18,19),(19,20),(20,21),
(1,11),(2,20),(3,17),(4,15),(5,22),(6,25),(7,21),(8,23),(9,24),(10,16),(11,19),(12,6),
(14,25),(15,8),(16,9),(17,10),(18,11),(19,12),(20,13),
(1,2),(2,1),(3,22),(4,23),(5,24),(6,3),(7,4),(8,5),(9,6),(10,7),(11,8),(12,9),
(13,10),(14,11),(15,12),(16,13),(17,14),(18,15),(19,16),(20,17),
(1,18),(2,19),(3,20),(4,21);
