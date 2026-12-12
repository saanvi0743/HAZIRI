
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*" %>

<%
if (session.getAttribute("semesterId") == null) {
    response.sendRedirect("login.jsp");
    return;
}

List<Map<String,Object>> campusUpdates =
    (List<Map<String,Object>>) request.getAttribute("campusUpdates");

if (campusUpdates == null) {
    campusUpdates = new ArrayList<>();
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Campus Events | Haziri</title>
    <link rel="stylesheet" href="style.css">

    <style>
        body {
            padding-left: 220px;
        }

        .dashboard-sidebar {
            position: fixed;
            top: 0;
            left: 0;
            width: 200px;
            height: 100vh;
            background: #20243a;
            padding: 25px 15px;
            box-sizing: border-box;
            z-index: 1000;
        }

        .dashboard-sidebar h2 {
            color: white;
            margin: 0 0 35px;
            font-size: 25px;
        }

        .dashboard-sidebar a {
            display: block;
            color: #cbd0e0;
            text-decoration: none;
            padding: 13px 14px;
            border-radius: 9px;
            margin: 8px 0;
        }

        .dashboard-sidebar a:hover,
        .dashboard-sidebar a.active {
            background: #625ee8;
            color: white;
        }

        .events-container {
            max-width: 1100px;
            margin: 35px auto;
            padding: 20px;
        }

        .events-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 24px;
            margin-top: 25px;
        }

        .event-card {
            background: white;
            border: 1px solid #e3e5ef;
            border-radius: 15px;
            overflow: hidden;
        }

        .event-card img {
            width: 100%;
            height: 230px;
            object-fit: cover;
        }

        .event-content {
            padding: 18px;
        }

        .event-category {
            background: #eeeaff;
            color: #6254c7;
            padding: 5px 11px;
            border-radius: 20px;
            font-size: 12px;
        }

        .event-content p {
            line-height: 1.6;
        }

        @media(max-width: 650px) {
            body {
                padding-left: 0;
            }

            .dashboard-sidebar {
                position: relative;
                width: 100%;
                height: auto;
            }

            .dashboard-sidebar h2 {
                margin-bottom: 12px;
            }
        }
    </style>
</head>

<body>

<aside class="dashboard-sidebar">

    <h2>haziri<span style="color:#9b96ff;">.</span></h2>

   <a href="dashboard#overview">🏠 Dashboard</a>
<a href="dashboard#attendance">📊 Subject Attendance</a>
<a href="dashboard#alerts">🔔 Attendance Alerts</a>
<a href="dashboard#history">📜 Attendance History</a>
<a href="events" class="active">📅 Events</a>
<a href="dashboard#customize">📋 DL / ML</a>
<a href="dashboard#customize">⚙ Customize Attendance</a>
</aside>

<nav>
    <div class="brand">haziri<span>.</span></div>

    <div>
        <span class="muted">
            <%=session.getAttribute("fullName")%>
            · <%=session.getAttribute("rollNumber")%>
            · Semester <%=session.getAttribute("semester")%>
        </span>
        &nbsp;
        <a href="logout">Logout</a>
    </div>
</nav>

<main class="events-container">

    <p class="eyebrow">CAMPUS LIFE</p>

    <h1> Campus Events</h1>

    <p class="muted">
        Stay updated with the latest college events, workshops and announcements.
    </p>

    <% if (campusUpdates.isEmpty()) { %>

        <div class="custom-card">
            <h3>No events available</h3>
            <p class="muted">New campus announcements will appear here.</p>
        </div>

    <% } else { %>

        <div class="events-grid">

            <% for (Map<String,Object> update : campusUpdates) { %>

                <div class="event-card">

                    <img
                        src="campus-poster?file=<%=java.net.URLEncoder.encode(
                            String.valueOf(update.get("poster_filename")), "UTF-8")%>"
                        alt="Event Poster"
                    >

                    <div class="event-content">

                        <span class="event-category">
                            <%=update.get("category")%>
                        </span>

                        <h2><%=update.get("title")%></h2>

                        <% if (update.get("event_date") != null) { %>
                            <p>📅 <%=update.get("event_date")%></p>
                        <% } %>

                        <% if (update.get("event_time") != null) { %>
                            <p>🕒 <%=update.get("event_time")%></p>
                        <% } %>

                        <% if (update.get("venue") != null) { %>
                            <p>📍 <%=update.get("venue")%></p>
                        <% } %>

                        <p style="white-space:pre-wrap; overflow-wrap:anywhere;">
                            <%=update.get("description")%>
                        </p>

                    </div>
                </div>

            <% } %>

        </div>

    <% } %>

</main>

</body>
</html>
