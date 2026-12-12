
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*" %>

<%
if(session.getAttribute("semesterId") == null) {
    response.sendRedirect("login.jsp");
    return;
}

List<Map<String,Object>> subjects =
    (List<Map<String,Object>>) request.getAttribute("subjects");

if(subjects == null) {
    subjects = new ArrayList<>();
}

double total = 0;
double credited = 0;
double rawAtt = 0;

for(Map<String,Object> m : subjects) {

    int t = ((Number)m.get("total_classes")).intValue();
    int a = ((Number)m.get("attended_classes")).intValue();
    int missed = ((Number)m.get("missed_classes")).intValue();
    int d = ((Number)m.get("duty_leaves")).intValue();
    int med = ((Number)m.get("medical_leaves")).intValue();

    int approvedLeaves = Math.min(
        Math.max(0, missed),
        Math.max(0, d) + Math.max(0, med)
    );

    total += t;
    rawAtt += a;
    credited += a + approvedLeaves;
}
double overallNormal = total == 0 ? 0 : rawAtt * 100.0 / total;

double overallEffective = total == 0 ? 0 : credited * 100.0 / total;

double raw = total == 0 ? 0 : rawAtt * 100.0 / total;

double effective = total == 0 ? 0 : credited * 100.0 / total;
effective = Math.min(effective, 100.0);
%>

<!DOCTYPE html>
<html>
<head>
<title>Haziri Dashboard</title>

<link rel="stylesheet" href="style.css">

<style>
.custom-card {
    background: #fff;
    border: 1px solid #e3e5ef;
    border-radius: 14px;
    padding: 22px;
    margin: 18px 0;
}

.custom-card h3 {
    margin-top: 0;
}

.sim-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    gap: 18px;
    margin-top: 18px;
}

.sim-box {
    background: #f5f6fc;
    padding: 16px;
    border-radius: 12px;
    margin-top: 15px;
}

.sim-box label {
    display: block;
    font-weight: 600;
    margin-bottom: 10px;
}

.sim-box input {
    width: 100%;
    padding: 10px;
    box-sizing: border-box;
    border: 1px solid #d8dbea;
    border-radius: 8px;
}

.sim-result {
    font-size: 23px;
    font-weight: bold;
    margin-top: 12px;
}

.green {
    color: #15945b;
}

.red {
    color: #dc4545;
}

.sim-note {
    color: #73778b;
    font-size: 13px;
    margin-top: 8px;
}

.current-percent {
    font-size: 26px;
    font-weight: bold;
    color: #625ee8;
}

.leave-warning {
    color: #dc4545;
    font-weight: 600;
}

.leave-success {
    color: #15945b;
    font-weight: 600;
}

.alert-card {
    padding: 16px 20px;
    border-radius: 12px;
    margin: 14px 0;
    border: 1px solid;
}

.alert-danger {
    background: #fff0f0;
    border-color: #ffcaca;
    color: #c62828;
}

.alert-warning {
    background: #fff8e8;
    border-color: #f5d995;
    color: #946200;
}

.alert-safe {
    background: #edfff4;
    border-color: #b8edcc;
    color: #167a45;
}

.alert-card h3 {
    margin: 0 0 7px;
}

.alert-card p {
    margin: 0;
    font-size: 14px;
}
.progress-track {
    width: 130px;
    height: 10px;
    background: #e5e7eb;
    border-radius: 20px;
    overflow: hidden;
}

.progress-fill {
    height: 100%;
    border-radius: 20px;
    transition: width 0.4s ease;
}

.progress-red {
    background: #e53935;
}

.progress-yellow {
    background: #fbc02d;
}

.progress-green {
    background: #2eae65;
}
.history-scroll {
    max-height: 220px;
    overflow-y: auto;
}

.history-scroll table {
    width: 100%;
    border-collapse: collapse;
}

.history-scroll th {
    position: sticky;
    top: 0;
    background: white;
    z-index: 1;
}
/* Collapsible Dashboard Sections */

.collapsible-section {
    background: #ffffff;
    border: 1px solid #e5e7eb;
    border-radius: 12px;
    padding: 18px 22px;
    margin: 18px 0;
}

.collapsible-section summary {
    font-size: 18px;
    font-weight: 600;
    cursor: pointer;
    color: #1f2937;
    list-style: none;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.collapsible-section summary::-webkit-details-marker {
    display: none;
}

.collapsible-section summary::after {
    content: "+";
    font-size: 24px;
    color: #64748b;
}

.collapsible-section[open] summary::after {
    content: "−";
}

.collapsible-section[open] summary {
    margin-bottom: 18px;
    padding-bottom: 12px;
    border-bottom: 1px solid #e5e7eb;
}

/* HAZIRI SIDEBAR */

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
html {
    scroll-behavior: smooth;
}

#overview,
#attendance,
#alerts,
#history,
#customize {
    scroll-margin-top: 90px;
}
.student-profile-card {
    background: #252b43;
    border: 1px solid #373e5b;
    border-radius: 16px;
    padding: 22px 26px;
    margin: 22px 0;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.profile-label {
    color: #a39cff;
    font-size: 12px;
    letter-spacing: 2px;
    font-weight: bold;
}

.student-profile-card h2 {
    margin: 8px 0;
}

.student-profile-card p {
    margin: 6px 0;
}

.profile-icon {
    font-size: 42px;
}
.overall-attendance-card {
    background: #252b43;
    border: 1px solid #373e5b;
    border-radius: 16px;
    padding: 22px 26px;
    margin: 20px 0;
}

.overall-stats {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
    margin-top: 18px;
}

.overall-stats h2 {
    font-size: 30px;
    color: #a39cff;
    margin: 8px 0;
}

@media (max-width: 600px) {
    .overall-stats {
        grid-template-columns: 1fr;
    }
}

.user-info {
     color: #E8CFA8 !important;
    font-weight: 600;
    font-size: 14px;
}




/* HAZIRI - SAGE GREEN THEME */

body {
    background: #EAF2EE;
    color: #29483C;
}

/* Sidebar */
.dashboard-sidebar {
    background: #DCEAE3;
}

.dashboard-sidebar h2 {
    color: #29483C;
}

.dashboard-sidebar a {
    color: #557568;
}

.dashboard-sidebar a:hover,
.dashboard-sidebar a.active {
    background: #648B78;
    color: #FFFFFF;
}

/* Student Profile */
.student-profile-card {
    background: #FFFFFF;
    border: 1px solid #D5E3DA;
    color: #29483C;
}

.profile-label {
    color: #648B78;
}

/* Overall Attendance */
.overall-attendance-card {
    background: #FFFFFF;
    border: 1px solid #D5E3DA;
    color: #29483C;
}

.overall-stats h2 {
    color: #648B78;
}

/* Other Cards */
.custom-card,
.collapsible-section {
    background: #FFFFFF;
    border-color: #D5E3DA;
}

.collapsible-section summary {
    color: #29483C;
}

/* Simulator */
.sim-box {
    background: #F1F6F2;
}

.current-percent {
    color: #648B78;
}

/* Profile details */
.user-info {
    color: #557B68 !important;
}


</style>
</head>

<body>


<aside class="dashboard-sidebar">

    <h2>haziri<span style="color:#9b96ff;">.</span></h2>
<a href="dashboard?section=overview"
   class="${activeSection == 'overview' ? 'active' : ''}">
   🏠 Dashboard
</a>

<a href="dashboard?section=attendance"
   class="${activeSection == 'attendance' ? 'active' : ''}">
   📊 Subject Attendance
</a>

<a href="dashboard?section=alerts"
   class="${activeSection == 'alerts' ? 'active' : ''}">
   🔔 Attendance Alerts
</a>

<a href="dashboard?section=history"
   class="${activeSection == 'history' ? 'active' : ''}">
   📜 Attendance History
</a>

<a href="events">📅 Events</a>

<a href="dashboard?section=customize"
   class="${activeSection == 'customize' ? 'active' : ''}">
   📋 DL / ML
</a>

<a href="dashboard?section=customize"
   class="${activeSection == 'customize' ? 'active' : ''}">
   ⚙ Customize Attendance
</a>

</aside>

<nav>
    <div class="brand">haziri<span>.</span></div>

    <div>
    <span class="user-info">
        <%=session.getAttribute("fullName")%> ·
        <%=session.getAttribute("rollNumber")%> ·
        Semester <%=session.getAttribute("semester")%>
    </span>

    &nbsp;
    <a href="logout">Logout</a>
</div>
</nav>

<main class="wrap" id="overview">
    <% if ("overview".equals(request.getAttribute("activeSection"))) { %>

<p class="eyebrow">
    SEMESTER <%=session.getAttribute("semester")%>
</p>

<h1>Your attendance dashboard</h1>


<div class="student-profile-card">

    <div>
        <p class="profile-label">STUDENT PROFILE</p>

        <h2><%=session.getAttribute("fullName")%></h2>

        <p>
            Roll Number: <b><%=session.getAttribute("rollNumber")%></b>
        </p>

        <p>
            Semester: <b><%=session.getAttribute("semester")%></b>
        </p>
    </div>

    <div class="profile-icon">🎓</div>

</div>
<div class="overall-attendance-card">

    <h2>Overall Attendance</h2>

    <div class="overall-stats">

        <div>
            <p class="muted">Normal Attendance</p>
            <h2><%=String.format("%.2f", overallNormal)%>%</h2>
        </div>

        <div>
            <p class="muted">Effective Attendance</p>
            <h2><%=String.format("%.2f", overallEffective)%>%</h2>
        </div>

    </div>

</div>


<p class="muted">
    Your attendance is updated automatically when faculty marks you Present or Absent.
</p>

<% if(request.getParameter("error") != null) { %>
    <p class="error"><%=request.getParameter("error")%></p>
<% } %>

<% if(request.getParameter("saved") != null) { %>
    <p class="success">Attendance saved successfully.</p>
<% } %>


<!-- OVERALL ATTENDANCE -->

<section class="stats">

    <div class="stat dark">
        <p>Effective attendance</p>
        <strong><%=String.format("%.2f", effective)%>%</strong>
        <small>Includes eligible duty and medical leave credits</small>
    </div>

    <div class="stat">
        <p>Raw attendance</p>
        <strong><%=String.format("%.2f", raw)%>%</strong>
        <small>Attended classes only</small>
    </div>

    <div class="stat">
        <p>Total classes</p>
        <strong><%=Math.round(total)%></strong>
        <small>All subjects combined</small>
    </div>





</section>
<% } %>

<!-- OVERALL ATTENDANCE ALERT -->

<% if ("alerts".equals(request.getAttribute("activeSection"))) { %>

  <div class="collapsible-section" id="alerts">
    <h2>Attendance Alerts</h2>

    <% if(total == 0) { %>

        <div class="alert-card alert-warning">
            <h3>Attendance Not Available</h3>
            <p>Your attendance will appear once faculty marks your classes.</p>
        </div>

    <% } else if(effective < 75) { %>

        <div class="alert-card alert-danger">
            <h3>⚠ Low Attendance Alert!</h3>
            <p>
                Your overall attendance is
                <b><%=String.format("%.2f", effective)%>%</b>.
                It is below the required 75%.
                Attend upcoming classes regularly.
            </p>
        </div>

    <% } else if(effective <= 80) { %>

        <div class="alert-card alert-warning">
            <h3>⚠ Attendance Caution!</h3>
            <p>
                Your attendance is
                <b><%=String.format("%.2f", effective)%>%</b>.
                Avoid bunking classes.
            </p>
        </div>

    <% } else { %>

        <div class="alert-card alert-safe">
            <h3>✓ Attendance Safe!</h3>
            <p>
                Your overall attendance is
                <b><%=String.format("%.2f", effective)%>%</b>.
                Keep maintaining your attendance.
            </p>
        </div>

    <% } %>
  

    

<% for(Map<String,Object> alertM : subjects) {

    int alertT = ((Number)alertM.get("total_classes")).intValue();
    int alertA = ((Number)alertM.get("attended_classes")).intValue();
    int alertMiss = ((Number)alertM.get("missed_classes")).intValue();
    int alertD = ((Number)alertM.get("duty_leaves")).intValue();
    int alertMed = ((Number)alertM.get("medical_leaves")).intValue();

    int alertLeaves = Math.min(
        Math.max(0, alertMiss),
        Math.max(0, alertD) + Math.max(0, alertMed)
    );

    double alertPct = alertT == 0 ? 0 :
        Math.min(100, (alertA + alertLeaves) * 100.0 / alertT);
%>

    <% if(alertT == 0) { %>
        <div class="alert-card alert-warning">
            <b><%=alertM.get("subject_name")%></b>
            <p>No attendance records available yet.</p>
        </div>

    <% } else if(alertPct < 75) { %>
        <div class="alert-card alert-danger">
            <b><%=alertM.get("subject_name")%></b>
            <p>Low attendance: <%=String.format("%.2f",alertPct)%>%. Attend more classes!</p>
        </div>

    <% } else if(alertPct <= 80) { %>
        <div class="alert-card alert-warning">
            <b><%=alertM.get("subject_name")%></b>
            <p>Caution: <%=String.format("%.2f",alertPct)%>%. Avoid bunking.</p>
        </div>

    <% } else { %>
        <div class="alert-card alert-safe">
            <b><%=alertM.get("subject_name")%></b>
            <p>Safe: <%=String.format("%.2f",alertPct)%>%. Keep it up!</p>
        </div>
    <% } %>

<% } %>

</div>
</section>

<% } %>


<!-- SUBJECT WISE ATTENDANCE -->
 
<% if ("attendance".equals(request.getAttribute("activeSection"))) { %>
<section class="panel" id="attendance">

    <h2>Subject-wise attendance</h2>

    <div class="tablewrap">

        <table>

            <tr>
                <th>Subject</th>
                <th>Total</th>
                <th>Attended</th>
                <th>Missed</th>
                <th>Duty</th>
                <th>Medical</th>
                <th>Normal %</th>
                <th>Effective %</th>
                 <th>Progress</th>
</tr>

<% for(Map<String,Object> m : subjects) {

    int t = ((Number)m.get("total_classes")).intValue();
    int a = ((Number)m.get("attended_classes")).intValue();
    int miss = ((Number)m.get("missed_classes")).intValue();
    int d = ((Number)m.get("duty_leaves")).intValue();
    int med = ((Number)m.get("medical_leaves")).intValue();

    int approvedLeaves = Math.min(
        Math.max(0, miss),
        Math.max(0, d) + Math.max(0, med)
    );

   double pct = t == 0 ? 0 :
    Math.min(100, (a + approvedLeaves) * 100.0 / t);
double normalPct = t == 0 ? 0 : a * 100.0 / t;

int progressWidth = (int) pct;

String progressClass = pct < 75 ? "progress-red" :
                       pct <= 80 ? "progress-yellow" :
                       "progress-green";
%>


<tr>
    <td><b><%=m.get("subject_name")%></b></td>
    <td><%=t%></td>
    <td><%=a%></td>
    <td><%=miss%></td>
    <td><%=d%></td>
    <td><%=med%></td>
    <td><b><%=String.format("%.1f", normalPct)%>%</b></td>
<td><b><%=String.format("%.1f", pct)%>%</b></td>
<td>
    <div class="progress-track">
        <div class="progress-fill <%= progressClass %>" 
             style="width: <%= progressWidth %>%;"></div>
    </div>
</td>
</tr>

<% } %>

        </table>

    </div>

    <% if(subjects.isEmpty()) { %>
        <p class="hint">No attendance records available yet.</p>
    <% } %>

</section>
<% } %>


<!-- Attendance History -->

<% if ("history".equals(request.getAttribute("activeSection"))) { %>
<div class="collapsible-section" id="history">
    <h2>Attendance History</h2>

    <%
    List<Map<String, Object>> history =
        (List<Map<String, Object>>) request.getAttribute("attendanceHistory");
    %>

    <% if (history == null || history.isEmpty()) { %>

        <p>No attendance history available yet.</p>

    <% } else { %>

        <div class="history-scroll">
            <table>
                <tr>
                    <th>Date</th>
                    <th>Subject</th>
                    <th>Status</th>
                </tr>

                <% for (Map<String, Object> historyRecord : history) {
                    String historyStatus = (String) historyRecord.get("status");
                %>

                <tr>
                    <td><%= historyRecord.get("class_date") %></td>
                    <td><%= historyRecord.get("subject_name") %></td>
                    <td>
                        <% if ("P".equalsIgnoreCase(historyStatus)) { %>
                            <span style="color:green;font-weight:bold;">Present</span>
                        <% } else { %>
                            <span style="color:red;font-weight:bold;">Absent</span>
                        <% } %>
                    </td>
                </tr>

                <% } %>
            </table>
        </div>

        <% } %>
</div>
<% } %>

<!-- CUSTOMIZE ATTENDANCE -->

<% if ("customize".equals(request.getAttribute("activeSection"))) { %>
<div class="collapsible-section" id="customize">
    <h2>Customize Your Attendance</h2>
    <summary>Customize Your Attendance</summary>

    <p class="muted">
        Calculate how bunking, extra classes and leaves
        may affect your attendance.
    </p>

   <% for(Map<String,Object> m : subjects) { 

        int t = ((Number)m.get("total_classes")).intValue();
        int a = ((Number)m.get("attended_classes")).intValue();
        int d = ((Number)m.get("duty_leaves")).intValue();
        int med = ((Number)m.get("medical_leaves")).intValue();
        int missed = ((Number)m.get("missed_classes")).intValue();

        int approvedLeaves = Math.min(
            Math.max(0, missed),
            Math.max(0, d) + Math.max(0, med)
        );

        int available = Math.max(0, missed - approvedLeaves);

        double credits = a + approvedLeaves;
        double current = t == 0 ? 0 : Math.min(100, credits * 100.0 / t);
    %>

    <div class="custom-card">

        <h3><%=m.get("subject_name")%></h3>

        <p class="muted">Current effective attendance</p>

        <div class="current-percent">
            <%=String.format("%.2f", current)%>%
        </div>


        <!-- BUNK AND EXTRA CLASSES -->

        <div class="sim-grid">

            <div class="sim-box attendance-simulator"
                 data-total="<%=t%>"
                 data-credited="<%=credits%>">

                <h3>Bunk Classes</h3>

                <label>Number of classes to bunk</label>

                <input type="number"
                       class="bunk-input"
                       min="0"
                       max="1000"
                       value="0">

                <p class="sim-result red bunk-result">
                    <%=String.format("%.2f", current)%>%
                </p>

                <p class="sim-note bunk-change">No change</p>

                <p class="sim-note">
                    Estimated attendance after bunking.
                </p>

            </div>


            <div class="sim-box attendance-simulator"
                 data-total="<%=t%>"
                 data-credited="<%=credits%>">

                <h3>Attend Extra Classes</h3>

                <label>Number of extra classes</label>

                <input type="number"
                       class="attend-input"
                       min="0"
                       max="1000"
                       value="0">

                <p class="sim-result green attend-result">
                    <%=String.format("%.2f", current)%>%
                </p>

                <p class="sim-note attend-change">No change</p>

                <p class="sim-note">
                    Estimated attendance after extra classes.
                </p>

            </div>

        </div>


        <!-- DUTY AND MEDICAL LEAVE -->

        <div class="sim-box leave-calculator"
             data-total="<%=t%>"
             data-credited="<%=credits%>"
             data-available="<%=available%>">

            <h3>Duty Leave + Medical Leave</h3>

            <p class="sim-note">
                Enter additional DL or ML to calculate your
                estimated attendance if the leaves are approved.
            </p>

            <div class="sim-grid">

                <div>

                    <label>Additional Duty Leave</label>

                    <input type="number"
                           class="dl-input"
                           min="0"
                           max="1000"
                           value="0">

                </div>

                <div>

                    <label>Additional Medical Leave</label>

                    <input type="number"
                           class="ml-input"
                           min="0"
                           max="1000"
                           value="0">

                </div>

            </div>

            <p class="sim-note">
                Available missed classes for additional leaves:
                <b><%=available%></b>
            </p>

            <p class="sim-note">Estimated attendance if approved</p>

            <p class="sim-result green leave-result">
                <%=String.format("%.2f", current)%>%
            </p>

            <p class="sim-note leave-note">
                No additional leaves entered.
            </p>

        </div>

    </div>

        <% } %>

</div>
</section>
<% } %>



<% if ("overview".equals(request.getAttribute("activeSection"))) { %>
<!-- ATTENDANCE UPDATES -->

<section class="panel">

    <h2>Attendance Updates</h2>

    <p class="muted">
        Your official attendance is updated automatically
        when faculty marks you Present or Absent.
    </p>

    <p class="hint">
        The DL/ML calculator above is only an estimate.
        It does not change your official attendance.
    </p>

</section>
<% } %>
</main>


<!-- BUNK AND EXTRA CLASS JAVASCRIPT -->

<script>

document.querySelectorAll(".attendance-simulator").forEach(function(card) {

    const total = Number(card.dataset.total);
    const credited = Number(card.dataset.credited);

    const bunkInput = card.querySelector(".bunk-input");
    const attendInput = card.querySelector(".attend-input");



    const bunkResult = card.querySelector(".bunk-result");
    const attendResult = card.querySelector(".attend-result");

    const bunkChange = card.querySelector(".bunk-change");
    const attendChange = card.querySelector(".attend-change");

    const current = total === 0 ? 0 : credited * 100 / total;

    function calculate() {

        if(bunkInput) {

            const bunk = Math.max(0, Number(bunkInput.value) || 0);

            const afterBunk = total + bunk === 0
                ? 0
                : credited * 100 / (total + bunk);

            bunkResult.textContent = afterBunk.toFixed(2) + "%";

            bunkChange.textContent = bunk === 0
                ? "No change"
                : "Decreases by " +
                  Math.max(0, current - afterBunk).toFixed(2) +
                  " percentage points";
        }


        if(attendInput) {

            const attend = Math.max(0, Number(attendInput.value) || 0);

            const afterAttend = total + attend === 0
                ? 0
                : (credited + attend) * 100 / (total + attend);

            attendResult.textContent = afterAttend.toFixed(2) + "%";

            attendChange.textContent = attend === 0
                ? "No change"
                : "Increases by " +
                  Math.max(0, afterAttend - current).toFixed(2) +
                  " percentage points";
        }

    }

    if(bunkInput) {
        bunkInput.addEventListener("input", calculate);
    }

    if(attendInput) {
        attendInput.addEventListener("input", calculate);
    }

    calculate();

});


// DUTY LEAVE AND MEDICAL LEAVE JAVASCRIPT

document.querySelectorAll(".leave-calculator").forEach(function(card) {

    const total = Number(card.dataset.total);
    const credited = Number(card.dataset.credited);
    const available = Number(card.dataset.available);

    const dlInput = card.querySelector(".dl-input");
    const mlInput = card.querySelector(".ml-input");

    const result = card.querySelector(".leave-result");
    const note = card.querySelector(".leave-note");

    const current = total === 0 ? 0 : credited * 100 / total;

    function calculateLeave() {

        const dl = Math.max(0, Number(dlInput.value) || 0);
        const ml = Math.max(0, Number(mlInput.value) || 0);

        const requested = dl + ml;

        const allowed = Math.min(requested, available);

        const percentage = total === 0
            ? 0
            : Math.min(100, (credited + allowed) * 100 / total);

        result.textContent = percentage.toFixed(2) + "%";

        if(requested === 0) {

            note.textContent = "No additional leaves entered.";
            note.className = "sim-note leave-note";

        } else if(requested > available) {

            note.textContent =
                "Only " + available +
                " additional missed classes are available. Estimate is limited to this number.";

            note.className = "sim-note leave-note leave-warning";

        } else {

            note.textContent =
                "Estimated result if " + requested +
                " leave(s) are approved.";

            note.className = "sim-note leave-note leave-success";
        }

    }

    dlInput.addEventListener("input", calculateLeave);
    mlInput.addEventListener("input", calculateLeave);

    calculateLeave();

});

</script>

</body>
</html>
