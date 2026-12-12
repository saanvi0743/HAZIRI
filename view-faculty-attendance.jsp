
<%@ page import="java.util.*" %>

<%
    if (session.getAttribute("facultyId") == null) {
        response.sendRedirect("faculty-login.jsp");
        return;
    }

    List<Map<String, Object>> records =
        (List<Map<String, Object>>) request.getAttribute("records");

    if (records == null) {
        records = new ArrayList<>();
    }

    String semester = String.valueOf(request.getAttribute("semester"));
    String subject = String.valueOf(request.getAttribute("subject"));
    String classDate = String.valueOf(request.getAttribute("classDate"));

    int present = 0;
    int absent = 0;

    for (Map<String, Object> record : records) {
        if ("P".equals(record.get("status"))) {
            present++;
        } else {
            absent++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>HAZIRI - Attendance Records</title>

    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            margin: 0;
            background: #f5f3ff;
            color: #29213f;
        }

        header {
            background: #5b3cc4;
            color: white;
            padding: 22px 7%;
        }

        header h1 {
            margin: 0;
        }

        .container {
            width: 90%;
            max-width: 1050px;
            margin: 35px auto;
        }

        .section {
            background: white;
            padding: 25px;
            border-radius: 14px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.06);
            margin-bottom: 22px;
        }

        h2 {
            color: #5b3cc4;
            margin-top: 0;
        }

        .details {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
        }

        .detail-card {
            background: #f2efff;
            padding: 18px;
            border-radius: 9px;
        }

        .detail-card p {
            color: #777;
            margin-bottom: 5px;
            font-size: 13px;
        }

        .detail-card h3 {
            margin: 5px 0;
            color: #49338e;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }

        th, td {
            padding: 14px;
            text-align: left;
            border-bottom: 1px solid #eee;
        }

        th {
            background: #eee9ff;
            color: #49338e;
        }

        .present {
            color: #168044;
            font-weight: bold;
        }

        .absent {
            color: #c03939;
            font-weight: bold;
        }

        .back {
            display: inline-block;
            background: #6745cf;
            color: white;
            padding: 12px 20px;
            border-radius: 7px;
            text-decoration: none;
            margin-top: 15px;
        }

        .empty {
            text-align: center;
            padding: 30px;
            color: #888;
        }

        @media(max-width: 600px) {
            .table-wrapper {
                overflow-x: auto;
            }
        }
    </style>
</head>

<body>

<header>
    <h1>HAZIRI</h1>
    <p>Faculty Attendance Records</p>
</header>

<div class="container">

    <div class="section">
        <h2>Attendance Summary</h2>

        <div class="details">

            <div class="detail-card">
                <p>Semester</p>
                <h3><%= semester %></h3>
            </div>

            <div class="detail-card">
                <p>Subject</p>
                <h3><%= subject %></h3>
            </div>

            <div class="detail-card">
                <p>Class Date</p>
                <h3><%= classDate %></h3>
            </div>

            <div class="detail-card">
                <p>Total Students</p>
                <h3><%= records.size() %></h3>
            </div>

            <div class="detail-card">
                <p>Present</p>
                <h3 class="present"><%= present %></h3>
            </div>

            <div class="detail-card">
                <p>Absent</p>
                <h3 class="absent"><%= absent %></h3>
            </div>

        </div>
    </div>

    <div class="section">

        <h2>Student Attendance Details</h2>

        <% if (records.isEmpty()) { %>

            <div class="empty">
                No attendance records found for this date.
            </div>

        <% } else { %>

            <div class="table-wrapper">
                <table>

                    <tr>
                        <th>Roll Number</th>
                        <th>Student Name</th>
                        <th>Attendance Status</th>
                    </tr>

                    <% for (Map<String, Object> record : records) { %>

                        <tr>
                            <td><%= record.get("rollNumber") %></td>

                            <td><%= record.get("fullName") %></td>

                            <td>
                                <% if ("P".equals(record.get("status"))) { %>
                                    <span class="present">Present</span>
                                <% } else { %>
                                    <span class="absent">Absent</span>
                                <% } %>
                            </td>
                        </tr>

                    <% } %>

                </table>
            </div>

        <% } %>

        <a href="faculty-dashboard" class="back">
            ← Back to Dashboard
        </a>

    </div>

</div>

</body>
</html>
