# Задание 12. Права доступа

## Поставленная задача

В своей базе данных предложить осмысленные категории пользователей и их права, частично настроить их на уровне СУБД (как минимум на чтение: таблиц, отдельных строк и отдельных столбцов, на запись в различные таблицы и столбцы). Сделать осмысленных пользователей и группы из предметной области. Продемонстрировать различия в возможностях созданных пользователей и владельца базы данных.

## Категории пользователей

- `postgres` - владелец БД и схемы, суперпользователь, обходит RLS
- `admin_center` - администратор центра, полный CRUD на таблицы схемы Teacher
- `accountant` - бухгалтер, ведёт оплаты и абонементы, видит учеников и репетиторов без email/адреса, не может удалять платежи
- `tutor_aleksandrova` - репетитор Александра (teacher_id=1), видит только свои уроки, меняет только status/comment/link/place/room
- `tutor_kuznetsova` - репетитор Кузнецова (teacher_id=4), добавлен в группу `g_tutors`
- `student_shameshov` - ученик Шамешов (student_id=1), видит свои абонементы, оплаты, занятия и репетиторов, может менять свои phone/email/address

## Группы

- `g_admin` - администраторы
- `g_finance` - финансы
- `g_tutors` - репетиторы
- `g_students` - ученики

## Матрица доступа

| Объект / операция | Владелец | admin_center | accountant | tutor | student |
|---|---|---|---|---|---|
| subjects SELECT | все | все | subject_id, name | subject_id, name | subject_id, name |
| teachers SELECT | все | все | teacher_id, name | своя строка (RLS), все столбцы | свои репетиторы (RLS), teacher_id, name |
| students SELECT | все | все | student_id, name, phone | свои ученики (RLS), student_id, name | своя строка (RLS), все столбцы |
| students UPDATE | все | все | нет | нет | своя строка (RLS), phone, email, address |
| lessons SELECT | все | все | базовые поля | свои строки (RLS), все столбцы | свои занятия (RLS), все столбцы |
| lessons UPDATE | все | все | нет | свои строки (RLS), поля status, comment, link, place, room | нет |
| subscriptions | все | все | SELECT/INSERT/UPDATE | нет | свои строки (RLS) |
| payments | все | все | SELECT/INSERT/UPDATE без DELETE | нет | свои оплаты (RLS) |
| registrations | все | все | SELECT | записи на свои уроки (RLS) | свои записи (RLS) |

## Привязка пользователя к сущности

Создана схема `security` с таблицей `security.user_profiles(username, teacher_id, student_id)` и `SECURITY DEFINER` функциями `current_teacher_id()`, `current_student_id()` и вспомогательными проверками

<img width="542" height="348" alt="image" src="https://github.com/user-attachments/assets/ce32a384-decf-41ae-a215-b7976080711f" />

<img width="496" height="791" alt="image" src="https://github.com/user-attachments/assets/6dda8bf7-1315-4ea5-acb6-c00db5de4637" />

## Демонстрация различий

### Владелец видит всё

<img width="544" height="178" alt="image" src="https://github.com/user-attachments/assets/dfea4c94-a6e3-43fc-b994-778332b06bfa" />

<img width="535" height="176" alt="image" src="https://github.com/user-attachments/assets/9d4e2296-c0f1-4565-9a43-b5a2eccca442" />

### Администратор центра

<img width="663" height="251" alt="image" src="https://github.com/user-attachments/assets/ad21b894-aa74-44f4-a5e1-2de70a0467e4" />

<img width="670" height="300" alt="image" src="https://github.com/user-attachments/assets/eb48ba78-453b-465e-a265-85ef6aac5828" />

<img width="666" height="207" alt="image" src="https://github.com/user-attachments/assets/834f4c9f-ae88-4156-8a51-4bded57fc62f" />

<img width="665" height="210" alt="image" src="https://github.com/user-attachments/assets/84e101a4-1c22-487c-b169-88767cd97ad2" />

### Бухгалтер: столбцовые права и запрет DELETE

Ожидается ошибка permission denied на email и на DELETE

<img width="608" height="196" alt="image" src="https://github.com/user-attachments/assets/28bfe3d9-4dd8-4d01-bc91-9d86bb8988c4" />

<img width="573" height="245" alt="image" src="https://github.com/user-attachments/assets/411b12ef-0e72-40f6-aa7a-0a4bb35fadfc" />

<img width="618" height="202" alt="image" src="https://github.com/user-attachments/assets/bd07ec0e-d357-42a1-a95f-fcc6243fd8de" />

<img width="484" height="123" alt="image" src="https://github.com/user-attachments/assets/10f4aa02-719f-4bcf-9c88-ea2e071e47cf" />

### Репетитор: RLS на строки и столбцы на UPDATE

Ожидается: count = 6, UPDATE lesson_id=2 = 0, UPDATE lesson_id=1 = 1, UPDATE lesson_date = permission denied

<img width="651" height="213" alt="image" src="https://github.com/user-attachments/assets/cf0c2c7f-a994-481d-af69-ecd3d88ec7da" />

<img width="671" height="338" alt="image" src="https://github.com/user-attachments/assets/edcdc780-8538-4e94-994f-8b9f47cccc03" />

### Ученик: RLS на свои данные и частичный UPDATE

Ожидается: видны только свои строки, UPDATE phone работает, UPDATE name = permission denied

<img width="853" height="341" alt="image" src="https://github.com/user-attachments/assets/cb72e514-ec87-4f3f-b385-193748f1d1ad" />

<img width="857" height="412" alt="image" src="https://github.com/user-attachments/assets/fc2478fb-b291-4c17-9154-487e02f03593" />

<img width="858" height="545" alt="image" src="https://github.com/user-attachments/assets/2c2586f8-78c4-40f9-8056-9020920dd0c4" />

<img width="869" height="410" alt="image" src="https://github.com/user-attachments/assets/7a949e87-68c8-442f-90a3-69f1a4bc364d" />

<img width="854" height="288" alt="image" src="https://github.com/user-attachments/assets/fc8726bf-750c-42b0-a4da-fc81ddffc929" />

<img width="886" height="273" alt="image" src="https://github.com/user-attachments/assets/0dbaabe5-0e3a-48f4-a8d5-c2e7e41a37cd" />

<img width="856" height="280" alt="image" src="https://github.com/user-attachments/assets/3f765219-541c-4292-bc05-df56cd905a30" />

### Группа g_tutors для второго репетитора

Ожидается 4 урока (teacher_id=4) через членство в группе g_tutors

<img width="605" height="212" alt="image" src="https://github.com/user-attachments/assets/9c25c7ae-b492-4af3-a9e6-02feea1bf022" />

<img width="638" height="257" alt="image" src="https://github.com/user-attachments/assets/379e212d-c823-4b3c-b3ad-076dc49598ad" />
