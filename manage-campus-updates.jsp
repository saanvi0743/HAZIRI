
<%@ page contentType="text/html;charset=UTF-8" %>

<%
if (session.getAttribute("facultyId") == null) {
    response.sendRedirect("faculty-login.jsp");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Manage Campus Updates | HAZIRI</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f6fb;
            margin: 0;
            padding: 30px;
        }

        .container {
            max-width: 750px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 16px;
            box-shadow: 0 4px 18px rgba(0,0,0,0.07);
        }

        h2 {
            color: #243b70;
            margin-top: 0;
        }

        label {
            display: block;
            margin: 16px 0 7px;
            font-weight: bold;
        }

        input, select, textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #d5d9e2;
            border-radius: 8px;
            box-sizing: border-box;
            font-size: 14px;
        }

        textarea {
            resize: vertical;
            min-height: 120px;
        }

        button {
            margin-top: 22px;
            padding: 13px 24px;
            background: #344f91;
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 15px;
            cursor: pointer;
        }

        button:hover {
            background: #243b70;
        }

        .back {
            display: inline-block;
            margin-bottom: 20px;
            color: #344f91;
            text-decoration: none;
        }

        .note {
            color: #777;
            font-size: 12px;
        }
    </style>
</head>

<body>

<div class="container">

    <a href="faculty-dashboard" class="back">← Back to Dashboard</a>

    <h2>Publish Campus Update</h2>

    <p>Share upcoming college events, workshops and important announcements.</p>

    <form action="add-campus-update"
          method="post"
          enctype="multipart/form-data">

        <label>Event / Announcement Title</label>
        <input type="text" name="title" maxlength="200" required
               placeholder="e.g. Annual Cultural Fest 2026">

        <label>Category</label>
        <select name="category" required>
            <option value="">Select Category</option>
            <option value="Fest">College Fest</option>
            <option value="Workshop">Workshop</option>
            <option value="Seminar">Seminar</option>
            <option value="Sports">Sports</option>
            <option value="Competition">Competition</option>
            <option value="Notice">General Notice</option>
            <option value="Other">Other</option>
        </select>

        <label>Event Date</label>
        <input type="date" name="eventDate">

        <label>Event Time</label>
        <input type="text" name="eventTime"
               placeholder="e.g. 10:00 AM onwards">

        <label>Venue</label>
        <input type="text" name="venue"
               placeholder="e.g. Main Auditorium">

        <label>Event Description</label>
        <textarea name="description" required
                  placeholder="Write complete information about the event..."></textarea>

        <label>Upload Event Poster</label>
        <input type="file" name="poster"
               accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp"
               required>

        <p class="note">JPG, PNG or WEBP · Maximum size 5 MB</p>

        <button type="submit">Publish Update</button>

    </form>

</div>

</body>
</html>
