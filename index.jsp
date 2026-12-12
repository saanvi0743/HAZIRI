
<%@ page contentType="text/html;charset=UTF-8" %>

<!DOCTYPE html>
<html>
<head>
    <title>HAZIRI | Attendance Management System</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #eee9ff, #faf8ff, #e5dcff);
            display: flex;
            flex-direction: column;
            color: #292044;
        }

        header {
            padding: 25px 8%;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            font-size: 30px;
            font-weight: bold;
            color: #6344bd;
            letter-spacing: 2px;
        }

        .tagline {
            font-size: 13px;
            color: #777;
        }

        main {
            flex: 1;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            padding: 35px 20px 60px;
            text-align: center;
        }

        .welcome {
            font-size: 42px;
            margin-bottom: 12px;
        }

        .welcome span {
            color: #7655d6;
        }

        .subtitle {
            color: #777;
            font-size: 16px;
            margin-bottom: 45px;
        }

        .cards {
            display: flex;
            justify-content: center;
            gap: 28px;
            flex-wrap: wrap;
            width: 100%;
            max-width: 850px;
        }

        .card {
            background: white;
            width: 340px;
            padding: 38px 28px;
            border-radius: 20px;
            box-shadow: 0 10px 35px rgba(75, 50, 140, 0.10);
            transition: 0.3s;
        }

        .card:hover {
            transform: translateY(-7px);
            box-shadow: 0 15px 40px rgba(75, 50, 140, 0.17);
        }

        .icon {
            font-size: 48px;
            margin-bottom: 20px;
        }

        .card h2 {
            color: #49338e;
            margin-bottom: 12px;
        }

        .card p {
            color: #888;
            font-size: 14px;
            line-height: 1.6;
            margin-bottom: 25px;
        }

        .btn {
            display: block;
            text-decoration: none;
            background: #7151ce;
            color: white;
            padding: 14px;
            border-radius: 9px;
            font-weight: bold;
            transition: 0.2s;
        }

        .btn:hover {
            background: #5033a8;
        }

        footer {
            text-align: center;
            padding: 22px;
            color: #888;
            font-size: 13px;
        }

        @media(max-width: 600px) {
            .welcome {
                font-size: 32px;
            }

            header {
                padding: 20px;
            }

            .card {
                width: 100%;
                max-width: 340px;
            }
        }
    </style>
</head>

<body>

<header>
    <div class="logo">HAZIRI</div>
    <div class="tagline">Smart Attendance Management</div>
</header>

<main>

    <h1 class="welcome">
        Welcome to <span>HAZIRI</span>
    </h1>

    <p class="subtitle">
        Simplifying attendance management for students and faculty.
    </p>

    <div class="cards">

        <div class="card">
            <div class="icon">🎓</div>

            <h2>Student Portal</h2>

            <p>
                Access your attendance dashboard, check subject-wise
                attendance, track leaves and monitor your progress.
            </p>

            <a href="login.jsp" class="btn">
                Student Login →
            </a>
        </div>

        <div class="card">
            <div class="icon">👩‍🏫</div>

            <h2>Faculty Portal</h2>

            <p>
                Manage assigned subjects, mark student attendance
                and maintain attendance records.
            </p>

            <a href="faculty-login.jsp" class="btn">
                Faculty Login →
            </a>
        </div>

    </div>

</main>

<footer>
    © 2026 HAZIRI | Student Attendance Management System
</footer>

</body>
</html>
