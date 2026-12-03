@echo off
chcp 65001 >nul
title GardenPro
cd /d "%~dp0web"

where node >nul 2>&1
if errorlevel 1 (
  echo.
  echo Node.js орнатылмаған.
  echo https://nodejs.org сайтынан LTS нұсқасын орнатып, компьютерді қайта қосыңыз.
  echo.
  pause
  exit /b 1
)

echo Пакеттер тексерілуде...
call npm install
if errorlevel 1 (
  echo.
  echo npm install қатемен аяқталды.
  pause
  exit /b 1
)

echo.
echo ========================================
echo  GardenPro іске қосылды
echo  Браузерде ашыңыз:  http://localhost:8000
echo  Бұл қара терезені ЖАППАҢЫЗ
echo ========================================
echo.
start "" http://localhost:8000
call npm run dev
pause
