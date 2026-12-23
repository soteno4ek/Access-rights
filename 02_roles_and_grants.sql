DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'g_admin') THEN CREATE ROLE g_admin NOLOGIN; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'g_finance') THEN CREATE ROLE g_finance NOLOGIN; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'g_tutors') THEN CREATE ROLE g_tutors NOLOGIN; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'g_students') THEN CREATE ROLE g_students NOLOGIN; END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'admin_center') THEN CREATE ROLE admin_center LOGIN PASSWORD 'admin_pass' INHERIT; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'accountant') THEN CREATE ROLE accountant LOGIN PASSWORD 'acc_pass' INHERIT; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'tutor_aleksandrova') THEN CREATE ROLE tutor_aleksandrova LOGIN PASSWORD 'tutor_pass' INHERIT; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'tutor_kuznetsova') THEN CREATE ROLE tutor_kuznetsova LOGIN PASSWORD 'tutor_pass' INHERIT; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'student_shameshov') THEN CREATE ROLE student_shameshov LOGIN PASSWORD 'student_pass' INHERIT; END IF;
END $$;

GRANT g_admin TO admin_center;
GRANT g_finance TO accountant;
GRANT g_tutors TO tutor_aleksandrova, tutor_kuznetsova;
GRANT g_students TO student_shameshov;

GRANT USAGE ON SCHEMA Teacher TO g_admin, g_finance, g_tutors, g_students;
GRANT USAGE ON SCHEMA security TO g_admin, g_finance, g_tutors, g_students;

GRANT EXECUTE ON FUNCTION security.current_teacher_id() TO g_tutors;
GRANT EXECUTE ON FUNCTION security.current_student_id() TO g_students;
GRANT EXECUTE ON FUNCTION security.student_has_lesson(INTEGER) TO g_students;
GRANT EXECUTE ON FUNCTION security.student_has_payment(INTEGER) TO g_students;
GRANT EXECUTE ON FUNCTION security.tutor_has_registration(INTEGER, INTEGER) TO g_tutors;
GRANT EXECUTE ON FUNCTION security.tutor_has_student(INTEGER) TO g_tutors;
GRANT EXECUTE ON FUNCTION security.student_has_teacher(INTEGER) TO g_students;

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA Teacher TO g_admin;
GRANT SELECT ON security.user_profiles TO g_admin;

GRANT SELECT, INSERT, UPDATE ON Teacher.payments TO g_finance;
GRANT SELECT, INSERT, UPDATE ON Teacher.subscriptions TO g_finance;
GRANT SELECT (student_id, name, phone) ON Teacher.students TO g_finance;
GRANT SELECT (teacher_id, name) ON Teacher.teachers TO g_finance;
GRANT SELECT (lesson_id, teacher_id, subject_id, name, lesson_date, start_time, end_time, status) ON Teacher.lessons TO g_finance;
GRANT SELECT (subject_id, name) ON Teacher.subjects TO g_finance;
GRANT SELECT ON Teacher.registrations TO g_finance;

GRANT SELECT (subject_id, name) ON Teacher.subjects TO g_tutors, g_students;
GRANT SELECT ON Teacher.teacher_subjects TO g_tutors;
GRANT SELECT ON Teacher.teachers TO g_tutors;
GRANT SELECT, UPDATE (status, comment, link, place, room) ON Teacher.lessons TO g_tutors;
GRANT SELECT (student_id, name) ON Teacher.students TO g_tutors;
GRANT SELECT ON Teacher.registrations TO g_tutors;

GRANT SELECT (teacher_id, name) ON Teacher.teachers TO g_students;
GRANT SELECT, UPDATE (phone, email, address) ON Teacher.students TO g_students;
GRANT SELECT ON Teacher.subscriptions TO g_students;
GRANT SELECT (payment_id, subscription_id, payment_date, amount, method, status) ON Teacher.payments TO g_students;
GRANT SELECT ON Teacher.lessons TO g_students;
GRANT SELECT ON Teacher.registrations TO g_students;
