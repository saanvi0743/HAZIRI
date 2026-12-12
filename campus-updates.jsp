
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
if (session.getAttribute("facultyId") == null) {
    response.sendRedirect("faculty-login.jsp");
    return;
}

List<Map<String, Object>> updates =
    (List<Map<String, Object>>) request.getAttribute("updates");

if (updates == null) {
    updates = new ArrayList<>();
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Campus Updates | HAZIRI</title>

    <style>
        body {
            margin: 0;
            padding: 30px;
            font-family: Arial, sans-serif;
            background: #f4f6fb;
            color: #26334d;
        }

        .container {
            max-width: 1100px;
            margin: auto;
        }

        .top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 25px;
        }

        h2 {
            margin-bottom: 5px;
            color: #243b70;
        }

        .top p {
            color: #777;
        }

        .btn {
            background: #344f91;
            color: white;
            padding: 12px 18px;
            border-radius: 8px;
            text-decoration: none;
        }

        .updates-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 22px;
        }

        .update-card {
            background: white;
            border-radius: 14px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.06);
        }

        .poster {
            width: 100%;
            height: 210px;
            object-fit: cover;
            background: #e9edf5;
        }

        .content {
            padding: 20px;
        }

        .category {
            display: inline-block;
            background: #edf1ff;
            color: #344f91;
            padding: 6px 11px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
        }

        .content h3 {
            margin: 14px 0 10px;
            color: #263b70;
        }

        .details {
            color: #68738a;
            font-size: 13px;
            line-height: 1.8;
        }

        .description {
            color: #555;
            line-height: 1.6;
            font-size: 14px;
            white-space: pre-wrap;
            overflow-wrap: anywhere;
        }

        .empty {
            background: white;
            text-align: center;
            padding: 55px 20px;
            border-radius: 14px;
            color: #777;
        }
    </style>
</head>

<body>

<div class="container">

    <div class="top">
        <div>
            <h2>Campus Updates</h2>
            <p>Manage and view college events and announcements.</p>
        </div>

        <a href="manage-campus-updates.jsp" class="btn">
            + Publish New Update
        </a>
    </div>

    <% if (updates.isEmpty()) { %>

        <div class="empty">
            <h3>No Campus Updates Yet</h3>
            <p>Publish your first college event or announcement.</p>
        </div>

    <% } else { %>

        <div class="updates-grid">

            <% for (Map<String, Object> m : updates) { %>

                <div class="update-card">

                    <img class="poster"
                         src="campus-poster?file=<%= java.net.URLEncoder.encode(
                             String.valueOf(m.get("poster_filename")), "UTF-8") %>"
                         alt="Event Poster">

                    <div class="content">

                        <span class="category">
                            <%= m.get("category") %>
                        </span>

                        <h3><%= m.get("title") %></h3>

                        <div class="details">

                            <% if (m.get("event_date") != null) { %>
                                📅 Date:
                                <%= new SimpleDateFormat("dd MMM yyyy")
                                    .format(m.get("event_date")) %><br>
                            <% } %>

                            <% if (m.get("event_time") != null) { %>
                                🕒 Time: <%= m.get("event_time") %><br>
                            <% } %>

                            <% if (m.get("venue") != null) { %>
                                📍 Venue: <%= m.get("venue") %>
                            <% } %>

                        </div>

                        <p class="description">
                            <%= m.get("description") %>
                        </p>

                    </div>
                </div>

            <% } %>

        </div>

    <% } %>

</div>

</body>
</html>
