
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Faculty Login | HAZIRI</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
        * {
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            background: linear-gradient(135deg, #e8efff, #f5eaff);
        }

        .login-box {
            background: white;
            width: 380px;
            padding: 40px;
            border-radius: 18px;
            box-shadow: 0 8px 30px rgba(0,0,0,0.12);
        }

        h1 {
            text-align: center;
            color: #4936a5;
            margin-bottom: 8px;
        }

        .subtitle {
            text-align: center;
            color: #777;
            margin-bottom: 30px;
        }

        label {
            display: block;
            margin: 15px 0 7px;
            font-weight: bold;
            color: #333;
        }

        input {
            width: 100%;
            padding: 13px;
            border: 1px solid #ccc;
            border-radius: 8px;
            outline: none;
        }

        input:focus {
            border-color: #6550c8;
        }

        button {
            width: 100%;
            padding: 13px;
            margin-top: 25px;
            background: #5742b5;
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            cursor: pointer;
        }

        button:hover {
            background: #40308f;
        }

        .error {
            color: #d93025;
            text-align: center;
            font-size: 14px;
        }

        .links {
            text-align: center;
            margin-top: 22px;
            font-size: 14px;
        }

        a {
            color: #5742b5;
            text-decoration: none;
        }
    </style>
</head>

<body>

<div class="login-box">

    <h1>HAZIRI</h1>
    <p class="subtitle">Faculty Login Portal</p>

    <% if (request.getParameter("error") != null) { %>
        <p class="error">Invalid email or password. Please try again.</p>
    <% } %>

    <form action="faculty-login" method="post">

        <label>Faculty Email</label>
        <input type="email" name="email"
               placeholder="Enter your email" required>

        <label>Password</label>
        <input type="password" name="password"
               placeholder="Enter your password" required>

        <button type="submit">Login as Faculty</button>

    </form>

    <div class="links">
        <a href="login.jsp">Student Login</a>
    </div>

</div>

</body>
</html>
