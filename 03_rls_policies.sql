ALTER TABLE Teacher.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE Teacher.registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE Teacher.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE Teacher.subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE Teacher.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE Teacher.teachers ENABLE ROW LEVEL SECURITY;
ALTER TABLE Teacher.teacher_subjects ENABLE ROW LEVEL SECURITY;

CREATE POLICY p_admin_lessons ON Teacher.lessons FOR ALL TO g_admin USING (true) WITH CHECK (true);
CREATE POLICY p_tutor_lessons_select ON Teacher.lessons FOR SELECT TO g_tutors USING (teacher_id = security.current_teacher_id());
CREATE POLICY p_tutor_lessons_update ON Teacher.lessons FOR UPDATE TO g_tutors USING (teacher_id = security.current_teacher_id()) WITH CHECK (teacher_id = security.current_teacher_id());
CREATE POLICY p_student_lessons_select ON Teacher.lessons FOR SELECT TO g_students USING (security.student_has_lesson(lesson_id));

CREATE POLICY p_admin_reg ON Teacher.registrations FOR ALL TO g_admin USING (true) WITH CHECK (true);
CREATE POLICY p_tutor_reg_select ON Teacher.registrations FOR SELECT TO g_tutors USING (security.tutor_has_registration(lesson_id, payment_id));
CREATE POLICY p_student_reg_select ON Teacher.registrations FOR SELECT TO g_students USING (security.student_has_payment(payment_id));

CREATE POLICY p_admin_pay ON Teacher.payments FOR ALL TO g_admin USING (true) WITH CHECK (true);
CREATE POLICY p_finance_pay ON Teacher.payments FOR ALL TO g_finance USING (true) WITH CHECK (true);
CREATE POLICY p_student_pay_select ON Teacher.payments FOR SELECT TO g_students USING (security.student_has_payment(payment_id));

CREATE POLICY p_admin_sub ON Teacher.subscriptions FOR ALL TO g_admin USING (true) WITH CHECK (true);
CREATE POLICY p_finance_sub ON Teacher.subscriptions FOR ALL TO g_finance USING (true) WITH CHECK (true);
CREATE POLICY p_student_sub_select ON Teacher.subscriptions FOR SELECT TO g_students USING (student_id = security.current_student_id());

CREATE POLICY p_admin_students ON Teacher.students FOR ALL TO g_admin USING (true) WITH CHECK (true);
CREATE POLICY p_finance_students ON Teacher.students FOR ALL TO g_finance USING (true) WITH CHECK (true);
CREATE POLICY p_tutor_students_select ON Teacher.students FOR SELECT TO g_tutors USING (security.tutor_has_student(student_id));
CREATE POLICY p_student_students_select ON Teacher.students FOR SELECT TO g_students USING (student_id = security.current_student_id());
CREATE POLICY p_student_students_update ON Teacher.students FOR UPDATE TO g_students USING (student_id = security.current_student_id()) WITH CHECK (student_id = security.current_student_id());

CREATE POLICY p_admin_teachers ON Teacher.teachers FOR ALL TO g_admin USING (true) WITH CHECK (true);
CREATE POLICY p_finance_teachers ON Teacher.teachers FOR ALL TO g_finance USING (true) WITH CHECK (true);
CREATE POLICY p_tutor_teachers_select ON Teacher.teachers FOR SELECT TO g_tutors USING (teacher_id = security.current_teacher_id());
CREATE POLICY p_student_teachers_select ON Teacher.teachers FOR SELECT TO g_students USING (security.student_has_teacher(teacher_id));

CREATE POLICY p_admin_ts ON Teacher.teacher_subjects FOR ALL TO g_admin USING (true) WITH CHECK (true);
CREATE POLICY p_tutor_ts_select ON Teacher.teacher_subjects FOR SELECT TO g_tutors USING (teacher_id = security.current_teacher_id());
