@echo off
title Build HAZIRI
cd /d "%~dp0"

set "MAVEN=%USERPROFILE%\Downloads\apache-maven-3.10.1-bin\apache-maven-3.10.1\bin\mvn.cmd"

if exist "%MAVEN%" (
    call "%MAVEN%" clean package
) else (
    where mvn >nul 2>nul
    if errorlevel 1 (
        echo Maven nahi mila. Maven folder ka location check karna hoga.
        pause
        exit /b 1
    )
    call mvn clean package
)

echo.
echo Build process completed.
pause