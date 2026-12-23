CREATE SCHEMA security;

CREATE TABLE security.user_profiles (
    username TEXT PRIMARY KEY,
    teacher_id INTEGER REFERENCES Teacher.teachers(teacher_id),
    student_id INTEGER REFERENCES Teacher.students(student_id),
    CHECK ((teacher_id IS NOT NULL)::int + (student_id IS NOT NULL)::int <= 1)
);

INSERT INTO security.user_profiles (username, teacher_id, student_id) VALUES
('tutor_aleksandrova', 1, NULL),
('tutor_kuznetsova', 4, NULL),
('student_shameshov', NULL, 1);

CREATE OR REPLACE FUNCTION security.current_teacher_id()
RETURNS INTEGER
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, security, Teacher
AS $$
    SELECT teacher_id FROM security.user_profiles WHERE username = current_user
$$;

CREATE OR REPLACE FUNCTION security.current_student_id()
RETURNS INTEGER
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, security, Teacher
AS $$
    SELECT student_id FROM security.user_profiles WHERE username = current_user
$$;

CREATE OR REPLACE FUNCTION security.student_has_lesson(p_lesson_id INTEGER)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, security, Teacher
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM Teacher.registrations r
        JOIN Teacher.payments p ON p.payment_id = r.payment_id
        JOIN Teacher.subscriptions s ON s.subscription_id = p.subscription_id
        WHERE r.lesson_id = p_lesson_id
          AND s.student_id = security.current_student_id()
    )
$$;

CREATE OR REPLACE FUNCTION security.student_has_payment(p_payment_id INTEGER)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, security, Teacher
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM Teacher.payments p
        JOIN Teacher.subscriptions s ON s.subscription_id = p.subscription_id
        WHERE p.payment_id = p_payment_id
          AND s.student_id = security.current_student_id()
    )
$$;

CREATE OR REPLACE FUNCTION security.tutor_has_registration(p_lesson_id INTEGER, p_payment_id INTEGER)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, security, Teacher
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM Teacher.lessons l
        WHERE l.lesson_id = p_lesson_id
          AND l.teacher_id = security.current_teacher_id()
    )
$$;

CREATE OR REPLACE FUNCTION security.tutor_has_student(p_student_id INTEGER)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, security, Teacher
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM Teacher.registrations r
        JOIN Teacher.payments p ON p.payment_id = r.payment_id
        JOIN Teacher.subscriptions s ON s.subscription_id = p.subscription_id
        JOIN Teacher.lessons l ON l.lesson_id = r.lesson_id
        WHERE s.student_id = p_student_id
          AND l.teacher_id = security.current_teacher_id()
    )
$$;

CREATE OR REPLACE FUNCTION security.student_has_teacher(p_teacher_id INTEGER)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, security, Teacher
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM Teacher.lessons l
        JOIN Teacher.registrations r ON r.lesson_id = l.lesson_id
        JOIN Teacher.payments p ON p.payment_id = r.payment_id
        JOIN Teacher.subscriptions s ON s.subscription_id = p.subscription_id
        WHERE l.teacher_id = p_teacher_id
          AND s.student_id = security.current_student_id()
    )
$$;

REVOKE ALL ON FUNCTION security.current_teacher_id() FROM PUBLIC;
REVOKE ALL ON FUNCTION security.current_student_id() FROM PUBLIC;
REVOKE ALL ON FUNCTION security.student_has_lesson(INTEGER) FROM PUBLIC;
REVOKE ALL ON FUNCTION security.student_has_payment(INTEGER) FROM PUBLIC;
REVOKE ALL ON FUNCTION security.tutor_has_registration(INTEGER, INTEGER) FROM PUBLIC;
REVOKE ALL ON FUNCTION security.tutor_has_student(INTEGER) FROM PUBLIC;
REVOKE ALL ON FUNCTION security.student_has_teacher(INTEGER) FROM PUBLIC;
