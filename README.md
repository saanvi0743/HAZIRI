# HAZIRI — Evaluation 1 (Foundation)

This is intentionally the first-stage version, not the complete final-year project.

## Included in Evaluation 1
- Student registration using name, roll number, password and semester.
- Semester-wise login: roll number + semester + password.
- Stay logged in for 30 days.
- Subject-wise attendance entry.
- Custom total, attended, missed, duty leave and medical leave counts.
- Raw and effective attendance calculations.
- MySQL database connected using JDBC.

## Reserved for later evaluations
Evaluation 2: leave application/approval, 75% shortage alerts, classes-needed calculator, attendance history and editing improvements.
Evaluation 3: admin/teacher accounts, teacher attendance entry, monthly reports, PDF export, charts and semester history.

## Requirements
JDK 17+, Maven, MySQL 8+, Apache Tomcat 10.1+.

## Run
1. Run `database.sql` in MySQL Workbench.
2. In `src/main/java/com/haziri/DB.java`, replace `YOUR_MYSQL_PASSWORD` with your MySQL password.
3. Open terminal in the project folder and run `mvn clean package`.
4. Copy `target/haziri.war` into Tomcat's `webapps` folder and start Tomcat.
5. Open `http://localhost:8080/haziri/`.
6. Register, then log in using your roll number, selected semester and password.

## Semester progression
A student can register once. To add their next semester, run (example for semester 2):
`INSERT INTO student_semesters(student_id, semester) SELECT id, 2 FROM students WHERE roll_number='YOUR_ROLL_NUMBER';`
Only semesters added to the database will allow login. Each semester has separate subject records.

## Attendance formula used in this demo
Raw % = attended / total × 100.
Effective % = (attended + duty leave + medical leave) / total × 100.
Duty and medical leave counts are part of missed classes, not extra classes. Confirm the college's official rules before relying on this number.

## Security note
Passwords are BCrypt hashed. The persistent login cookie is HttpOnly and random; its SHA-256 hash is stored in the database. For production, use HTTPS, CSRF protection, login rate limiting and teacher/admin authorization.


## Automatic subjects
When a new student registers in Semester 3, the application automatically creates:
- DBMS
- FEE
- Programming in Java
- CN

For other semesters, the student can add subjects manually in this Evaluation 1 version. In the next iteration, add a `semester_subjects` master table and seed every semester's official subject list centrally. This prevents students from having to enter subject names themselves.

To add more Semester 3 subjects, edit the `subjects` array in `RegisterServlet.java`.
