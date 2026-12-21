@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo ============================================
echo  Step 1  Commits waiting to be pushed
echo ============================================
git log --oneline -3
echo.

echo ============================================
echo  Step 2  Looking for a local proxy
echo          Turn on your VPN / proxy app first
echo ============================================
set FOUND=
call :try 7890
call :try 7891
call :try 10809
call :try 10808
call :try 1080
call :try 8080

if "%FOUND%"=="" goto DIRECT

echo Found a working proxy on port %FOUND%
set HTTP_PROXY=http://127.0.0.1:%FOUND%
set HTTPS_PROXY=http://127.0.0.1:%FOUND%
echo Pushing through the proxy ...
git -c http.proxy=%HTTPS_PROXY% -c https.proxy=%HTTPS_PROXY% -c http.schannelCheckRevoke=false push origin main
goto RESULT

:DIRECT
echo No working local proxy found.
echo Trying a direct connection ...
git -c http.schannelCheckRevoke=false push origin main

:RESULT
echo.
echo ============================================
echo  Exit code: %ERRORLEVEL%
echo  0 = success, other = failed
echo ============================================
echo If it still says Connection was reset,
echo github.com is being blocked on this network.
echo Turn on a VPN / proxy app and run this file again.
echo.
pause
goto :eof

:try
if not "%FOUND%"=="" goto :eof
curl -s -m 4 -x http://127.0.0.1:%1 -o nul https://github.com
if not errorlevel 1 set FOUND=%1
goto :eof
