@echo off
title AI Resume Analyzer Launcher
echo ========================================================
echo   AI Resume Analyzer & Job Match Assistant Launcher
echo ========================================================
echo.

:: 1. Launch FastAPI Backend
echo [1/3] Starting Backend Server (FastAPI on port 8005)...
start "AI Resume Analyzer - Backend" cmd /k "cd /d %~dp0backend && python -m uvicorn app.main:app --reload --port 8005"

:: 2. Launch React Frontend
echo [2/3] Starting Frontend Server (Vite on port 3000)...
start "AI Resume Analyzer - Frontend" cmd /k "cd /d %~dp0frontend && npm run dev"

:: 3. Wait and open browser
echo [3/3] Launching web browser...
timeout /t 3 /nobreak > nul
start http://localhost:3000

echo.
echo ========================================================
echo   App is running!
echo   Frontend: http://localhost:3000
echo   Backend API Docs: http://localhost:8005/docs
echo ========================================================
