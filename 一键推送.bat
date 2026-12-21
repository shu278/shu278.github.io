@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ================================
echo  Step 1  Local commit to be pushed
echo ================================
git log --oneline -3
echo.
echo ================================
echo  Step 2  Pushing to GitHub main
echo ================================
git push origin main
set CODE=%ERRORLEVEL%
echo.
echo ================================
echo  Exit code: %CODE%
echo  (0 = success, other = failed)
echo ================================
echo If success, GitHub Actions will rebuild the site in about 1-2 minutes.
echo Check: https://github.com/shu278/shu278.github.io/actions
echo.
pause
