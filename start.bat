@echo off
title ServerShield
rem Start ServerShield on Windows: double-click this file (after extracting the zip).
cd /d "%~dp0"

if not exist "server\app.py" (
  echo.
  echo  Extract the zip first: right-click the zip, choose "Extract All",
  echo  then open the extracted folder and double-click start.bat there.
  echo.
  pause
  exit /b 1
)

where py >nul 2>nul
if %errorlevel%==0 (set "PY=py -3") else (set "PY=python")
%PY% --version >nul 2>nul
if errorlevel 1 (
  echo.
  echo  Python is not installed. Install Python 3.10 or newer from https://www.python.org/downloads/
  echo  and tick "Add python.exe to PATH" during setup. Then double-click start.bat again.
  echo.
  pause
  exit /b 1
)

if not exist ".venv\Scripts\python.exe" (
  echo  First run: setting up ServerShield. This takes about a minute...
  %PY% -m venv .venv
  if errorlevel 1 (
    echo  Could not create the Python environment.
    pause
    exit /b 1
  )
)

".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -q -r server\requirements.txt
if errorlevel 1 (
  echo.
  echo  Installing the packages failed. Check the internet connection and try again.
  echo.
  pause
  exit /b 1
)

echo.
echo  ServerShield is starting. Your browser will open http://127.0.0.1:5000
echo  Keep this window open while you use it. Close it to stop ServerShield.
echo.
start "" cmd /c "timeout /t 3 >nul & start http://127.0.0.1:5000"
cd server
"..\.venv\Scripts\python.exe" app.py
echo.
echo  ServerShield stopped. If there is an error above, copy it and send it.
pause
