
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>

<%
    if (session.getAttribute("facultyId") == null) {
        response.sendRedirect("faculty-login.jsp");
        return;
    }

    List<Map<String, Object>> students =
        (List<Map<String, Object>>) request.getAttribute("students");

    Integer semester = (Integer) request.getAttribute("semester");
    String subject = (String) request.getAttribute("subject");
    String classDate = (String) request.getAttribute("classDate");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Mark Attendance | HAZIRI</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            box-sizing: border-box;
            font-family: 'Segoe UI', Arial, sans-serif;
        }

        body {
            margin: 0;
            background: #f7f6fc;
            color: #292344;
        }

        header {
            background: linear-gradient(120deg, #4936a5, #715bd1);
            color: white;
            padding: 22px 6%;
        }

        header h2 {
            margin: 0;
        }

        .container {
            max-width: 1050px;
            margin: 35px auto;
            padding: 0 20px;
        }

        .card {
            background: white;
            padding: 25px;
            border-radius: 16px;
            border: 1px solid #eeeaf8;
            box-shadow: 0 5px 20px rgba(45,35,90,0.05);
        }

        h2 {
            color: #4936a5;
        }

        .details {
            background: #f5f2ff;
            padding: 16px;
            border-radius: 10px;
            margin: 20px 0;
            line-height: 1.8;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }

        th, td {
            padding: 15px 12px;
            text-align: left;
            border-bottom: 1px solid #eeeaf5;
        }

        th {
            background: #f5f2ff;
            color: #4936a5;
        }

        select {
            padding: 9px;
            border: 1px solid #ded9ed;
            border-radius: 8px;
            background: white;
        }

        button {
            margin-top: 22px;
            padding: 13px 23px;
            border: none;
            border-radius: 9px;
            background: #5945b5;
            color: white;
            font-weight: 600;
            cursor: pointer;
        }

        button:hover {
            background: #42318f;
        }

        .back {
            display: inline-block;
            margin-bottom: 18px;
            color: #5945b5;
            text-decoration: none;
        }

        .empty {
            color: #817c91;
            padding: 20px 0;
        }

        @media(max-width: 600px) {
            .card {
                padding: 15px;
                overflow-x: auto;
            }

            table {
                min-width: 550px;
            }
        }
    </style>
</head>

<body>

<header>
    <h2>HAZIRI | Mark Attendance</h2>
</header>

<div class="container">

    <a href="faculty-dashboard" class="back">
        ← Back to Dashboard
    </a>

    <div class="card">

        <h2>Student Attendance</h2>

        <div class="details">
            <strong>Semester:</strong> <%= semester %><br>
            <strong>Subject:</strong> <%= subject %><br>
            <strong>Date:</strong> <%= classDate %>
        </div>

        <% if (students == null || students.isEmpty()) { %>

            <p class="empty">
                No students are enrolled in this semester yet.
            </p>

        <% } else { %>

            <p>Total Students: <strong><%= students.size() %></strong></p>

            <form action="save-faculty-attendance" method="post">

                <input type="hidden" name="semester"
                       value="<%= semester %>">

                <input type="hidden" name="subject"
                       value="<%= subject %>">

                <input type="hidden" name="classDate"
                       value="<%= classDate %>">

                <table>
                    <thead>
                        <tr>
                            <th>Roll Number</th>
                            <th>Student Name</th>
                            <th>Attendance</th>
                        </tr>
                    </thead>

                    <tbody>
                        <% for (Map<String, Object> student : students) { %>

                        <tr>
                            <td>
                                <%= student.get("rollNumber") %>
                            </td>

                            <td>
                                <%= student.get("fullName") %>
                            </td>

                            <td>
                                <select name="status_<%= student.get("id") %>"
                                        required>
                                    <option value="P" selected>Present</option>
                                    <option value="A">Absent</option>
                                </select>

                                <input type="hidden" name="studentIds"
                                       value="<%= student.get("id") %>">
                            </td>
                        </tr>

                        <% } %>
                    </tbody>
                </table>

                <button type="submit">Save Attendance</button>

            </form>

        <% } %>

    </div>
</div>

</body>
</html>
