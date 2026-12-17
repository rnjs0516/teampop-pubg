@echo off
rem TEAMPOP PUBG - rebuild the stats page and push it to GitHub Pages.
rem Run by hand (desktop shortcut) or hourly by Task Scheduler ("TEAMPOP" task).
rem Keep this file ASCII only: cmd misreads multi-byte text in batch files.
setlocal
cd /d "%~dp0"

set "PYTHON=C:\Users\2024961\AppData\Local\Programs\Python\Python313\python.exe"
if not exist "%PYTHON%" set "PYTHON=python"

echo [%date% %time%] start

rem take highlights.txt edits and GitHub Actions builds first.
rem docs/cache conflicts resolve to the local side; the build rewrites them anyway.
git pull -q --rebase --autostash -X theirs
if errorlevel 1 (
  echo [%date% %time%] pull FAILED - see git status
  exit /b 1
)

"%PYTHON%" build.py
if errorlevel 1 (
  echo [%date% %time%] build FAILED - page left as it was
  exit /b 1
)

git add docs cache highlights.json highlights.txt
git diff --cached --quiet && (
  echo [%date% %time%] no change
  exit /b 0
)

git commit -q -m "stats update (local PC)"
if errorlevel 1 (
  echo [%date% %time%] commit FAILED
  exit /b 1
)

git pull -q --rebase -X theirs
git push -q
if errorlevel 1 (
  echo [%date% %time%] push FAILED - will retry next run
  exit /b 1
)

echo [%date% %time%] done
exit /b 0
