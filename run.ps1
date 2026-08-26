# One-Click PowerShell Launcher for AI Resume Analyzer
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  AI Resume Analyzer & Job Match Assistant Launcher" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# Start Backend
Write-Host "[1/3] Starting Backend Server (FastAPI on port 8005)..." -ForegroundColor Yellow
Start-Process cmd -ArgumentList "/k cd /d `"$ScriptDir\backend`" && python -m uvicorn app.main:app --reload --port 8005"

# Start Frontend
Write-Host "[2/3] Starting Frontend Server (Vite on port 3000)..." -ForegroundColor Yellow
Start-Process cmd -ArgumentList "/k cd /d `"$ScriptDir\frontend`" && npm run dev"

# Wait & Open Browser
Write-Host "[3/3] Opening browser at http://localhost:3000 ..." -ForegroundColor Green
Start-Sleep -Seconds 3
Start-Process "http://localhost:3000"

Write-Host ""
Write-Host "App is running at http://localhost:3000 !" -ForegroundColor Green
