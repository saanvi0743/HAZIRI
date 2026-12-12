
<%@ page import="java.util.*" %>

<%
    if (session.getAttribute("facultyId") == null) {
        response.sendRedirect("faculty-login.jsp");
        return;
    }

    String facultyName = (String) session.getAttribute("facultyName");

    List<String[]> subjects =
        (List<String[]>) request.getAttribute("subjects");

    if (subjects == null) {
        subjects = new ArrayList<>();
    }
List<String[]> students =
    (List<String[]>) request.getAttribute("students");

if (students == null) {
    students = new ArrayList<>();
}
    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
    <title>HAZIRI - Faculty Dashboard</title>

    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
        }

        body {
            background: #f5f3ff;
            color: #25213b;
        }

        header {
            background: #5b3cc4;
            color: white;
            padding: 22px 7%;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        header h1 {
            font-size: 27px;
        }

        header a {
            color: white;
            text-decoration: none;
            background: rgba(255,255,255,0.15);
            padding: 10px 17px;
            border-radius: 7px;
        }

        .container {
            width: 86%;
            max-width: 1100px;
            margin: 35px auto;
        }

        .welcome {
            margin-bottom: 28px;
        }

        .welcome h2 {
            font-size: 28px;
            margin-bottom: 8px;
        }

        .welcome p {
            color: #777;
        }

        .section {
            background: white;
            padding: 25px;
            border-radius: 14px;
            margin-bottom: 25px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.06);
        }

        .section h3 {
            color: #5b3cc4;
            margin-bottom: 15px;
            font-size: 21px;
        }

        .section > p {
            color: #777;
            margin-bottom: 12px;
            line-height: 1.5;
        }

        .subject-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
        }

        .subject-card {
            background: #f2efff;
            border-left: 5px solid #7655dc;
            padding: 18px;
            border-radius: 9px;
        }

        .subject-card h4 {
            margin-bottom: 8px;
            color: #44308c;
        }

        .subject-card p {
            color: #777;
            font-size: 14px;
        }

        label {
            display: block;
            margin: 15px 0 7px;
            font-weight: bold;
            font-size: 14px;
        }

        input, select {
            width: 100%;
            padding: 12px;
            border: 1px solid #d6d1e8;
            border-radius: 7px;
            outline: none;
            background: white;
        }

        input:focus, select:focus {
            border-color: #7655dc;
        }

        button {
            margin-top: 20px;
            padding: 12px 22px;
            background: #6745cf;
            color: white;
            border: none;
            border-radius: 7px;
            cursor: pointer;
            font-size: 15px;
        }

        button:hover {
            background: #4e30ad;
        }

        .message {
            padding: 13px;
            border-radius: 7px;
            margin-bottom: 18px;
        }

        .success {
            background: #e5f8eb;
            color: #176b35;
        }

        .error {
            background: #ffe9e9;
            color: #a52b2b;
        }

        .note {
            color: #777;
            font-size: 13px;
            margin-top: 12px;
        }

        @media(max-width: 600px) {
            .container {
                width: 92%;
            }

            header {
                padding: 18px;
            }

            header h1 {
                font-size: 22px;
            }
        }
    </style>
</head>

<body>

<header>
    <h1>HAZIRI</h1>
    <a href="faculty-logout">Logout</a>
</header>

<div class="container">

    <div class="welcome">
        <h2>
            Welcome, <%= facultyName == null ? "Faculty" : facultyName %>!
        </h2>
        <p>Manage student attendance from your dashboard.</p>
    </div>





<!-- MANAGE STUDENTS -->

<details class="section" id="manageStudents">

    <summary style="
        color:#5b3cc4;
        font-size:21px;
        font-weight:bold;
        cursor:pointer;
        list-style:none;
    ">
        &#128105;&#8205;&#127891; Manage Students
        <span style="float:right;">&#8964;</span>
    </summary>

    <p>Add new students or edit existing student details.</p>

    <!-- ADD NEW STUDENT -->

    <div class="custom-card">

        <h3> Add New Student</h3>

        <form action="add-student" method="post">

            <label>Student Name</label>
            <input type="text" name="name"
                   placeholder="Enter full name"
                   maxlength="100" required>

            <label>Roll Number</label>
            <input type="text" name="roll"
                   placeholder="Enter roll number"
                   maxlength="50" required>

            <label>Password</label>
            <input type="password" name="password"
                   placeholder="Minimum 6 characters"
                   minlength="6" required>

            <label>Semester</label>
            <select name="semester" required>
                <option value="">Select Semester</option>

                <%
                    java.util.Set<Integer> assignedSemesters =
                        new java.util.LinkedHashSet<>();

                    for (String[] subject : subjects) {
                        assignedSemesters.add(
                            Integer.parseInt(subject[0])
                        );
                    }

                    for (Integer sem : assignedSemesters) {
                %>
                    <option value="<%= sem %>">
                        Semester <%= sem %>
                    </option>
                <%
                    }
                %>

            </select>

            <button type="submit">Add Student</button>

        </form>

    </div>

    <hr>

    <!-- EDIT EXISTING STUDENTS -->

    <h3>  Edit Existing Students</h3>

    <% if (students.isEmpty()) { %>

        <p>No students found in your assigned semesters.</p>

    <% } else { %>

        <% for (String[] student : students) { %>

            <form action="edit-student" method="post"
                  style="border-bottom:1px solid #eee; padding:15px 0;">

                <input type="hidden" name="studentId"
                       value="<%= student[0] %>">

                <label>Roll Number</label>
                <input type="text" name="rollNumber"
                       value="<%= student[1] %>"
                       maxlength="50" required>

                <label>Student Name</label>
                <input type="text" name="fullName"
                       value="<%= student[2] %>"
                       maxlength="100" required>

                <button type="submit">Save Changes</button>

            </form>

        <% } %>

    <% } %>

</details>


<!-- CAMPUS UPDATES -->

<div class="section">

    <h3> &#128226; Campus Updates</h3>

    <p>
        Publish college events, workshops, seminars and important notices
        for students.
    </p>

    <a href="manage-campus-updates.jsp"
       style="
           display:inline-block;
           background:#6745cf;
           color:white;
           padding:12px 22px;
           border-radius:7px;
           text-decoration:none;
           margin-top:8px;
       ">
        + Publish New Update
    </a>

    <a href="campus-updates"
       style="
           display:inline-block;
           background:#eeeaff;
           color:#5b3cc4;
           padding:12px 22px;
           border-radius:7px;
           text-decoration:none;
           margin:8px 0 0 8px;
       ">
        View Published Updates
    </a>

</div>


    <% if ("attendanceSaved".equals(success)) { %>
        <div class="message success">
            Attendance saved successfully!
        </div>
    <% } %>

    <% if ("alreadyMarked".equals(error)) { %>
        <div class="message error">
            Attendance has already been marked for this subject and date.
        </div>
    <% } else if (error != null) { %>
        <div class="message error">
            There was a problem saving attendance. Please check your details.
        </div>
    <% } %>


    <!-- ASSIGNED SUBJECTS -->

    <div class="section">

        <h3>My Assigned Subjects</h3>

        <div class="subject-grid">

            <% if (subjects.isEmpty()) { %>

                <p>No subjects assigned yet.</p>

            <% } else { %>

                <% for (String[] item : subjects) { %>

                    <div class="subject-card">
                        <h4><%= item[1] %></h4>
                        <p>Semester <%= item[0] %></p>
                    </div>

                <% } %>

            <% } %>

        </div>
    </div>


    <!-- MANUAL ATTENDANCE -->

    <div class="section">

        <h3>Mark Attendance</h3>

        <p>Select your assigned subject and class date.</p>

        <form action="faculty-mark-attendance" method="get">

            <label>Select Subject</label>

            <select id="manualSubject" required>
                <option value="">-- Choose Subject --</option>

                <% for (String[] item : subjects) { %>
                    <option value="<%= item[0] %>|<%= item[1] %>">
                        Semester <%= item[0] %> - <%= item[1] %>
                    </option>
                <% } %>

            </select>

            <input type="hidden" name="semester" id="manualSemester">
            <input type="hidden" name="subject" id="manualSubjectName">

            <label>Class Date</label>
            <input type="date" name="classDate" required>

            <button type="submit">Continue to Mark Attendance</button>

        </form>

    </div>


    <!-- VIEW ATTENDANCE RECORDS -->

    <div class="section">

        <h3>View Attendance Records</h3>

        <p>Check attendance records of students for a particular class.</p>

        <form action="view-faculty-attendance" method="get">

            <label>Select Subject</label>

            <select id="viewSubject" required>
                <option value="">-- Choose Subject --</option>

                <% for (String[] item : subjects) { %>
                    <option value="<%= item[0] %>|<%= item[1] %>">
                        Semester <%= item[0] %> - <%= item[1] %>
                    </option>
                <% } %>

            </select>

            <input type="hidden" name="semester" id="viewSemester">
            <input type="hidden" name="subject" id="viewSubjectName">

            <label>Select Class Date</label>
            <input type="date" name="classDate" required>

            <button type="submit">View Attendance</button>

        </form>

    </div>


    <!-- DOWNLOAD EXCEL TEMPLATE -->

    <div class="section">

        <h3>Download Attendance Excel Template</h3>

        <p>Download the student list and fill attendance using P or A.</p>

        <form action="download-attendance-template" method="get">

            <label>Select Subject</label>

            <select id="downloadSubject" required>
                <option value="">-- Choose Subject --</option>

                <% for (String[] item : subjects) { %>
                    <option value="<%= item[0] %>|<%= item[1] %>">
                        Semester <%= item[0] %> - <%= item[1] %>
                    </option>
                <% } %>

            </select>

            <input type="hidden" name="semester" id="downloadSemester">
            <input type="hidden" name="subject" id="downloadSubjectName">

            <button type="submit">Download Excel Template</button>

        </form>

        <p class="note">
            Fill the Status column with P for Present or A for Absent.
        </p>

    </div>


    <!-- UPLOAD EXCEL -->

    <div class="section">

        <h3>Upload Completed Attendance</h3>

        <p>Upload your completed Excel attendance sheet.</p>

        <form action="upload-attendance"
              method="post"
              enctype="multipart/form-data">

            <label>Select Subject</label>

            <select id="uploadSubject" required>
                <option value="">-- Choose Subject --</option>

                <% for (String[] item : subjects) { %>
                    <option value="<%= item[0] %>|<%= item[1] %>">
                        Semester <%= item[0] %> - <%= item[1] %>
                    </option>
                <% } %>

            </select>

            <input type="hidden" name="semester" id="uploadSemester">
            <input type="hidden" name="subject" id="uploadSubjectName">

            <label>Class Date</label>
            <input type="date" name="classDate" required>

            <label>Choose Excel File</label>
            <input type="file" name="file" accept=".xlsx" required>

            <button type="submit">Upload Attendance</button>

        </form>

    </div>

</div>


<script>

    function connectSubjectDropdown(selectId, semesterId, subjectId) {

        const dropdown = document.getElementById(selectId);

        dropdown.addEventListener("change", function() {

            const value = this.value;

            if (value) {

                const parts = value.split("|");

                document.getElementById(semesterId).value = parts[0];

                document.getElementById(subjectId).value =
                    parts.slice(1).join("|");

            } else {

                document.getElementById(semesterId).value = "";
                document.getElementById(subjectId).value = "";

            }

        });
    }

    connectSubjectDropdown(
        "manualSubject",
        "manualSemester",
        "manualSubjectName"
    );

    connectSubjectDropdown(
        "viewSubject",
        "viewSemester",
        "viewSubjectName"
    );

    connectSubjectDropdown(
        "downloadSubject",
        "downloadSemester",
        "downloadSubjectName"
    );

    connectSubjectDropdown(
        "uploadSubject",
        "uploadSemester",
        "uploadSubjectName"
    );

</script>

</body>
</html>
