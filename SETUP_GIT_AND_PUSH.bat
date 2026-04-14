@echo off
:: ================================================================
::  SETUP_GIT_AND_PUSH.bat
::  Authenticates with GitHub and pushes the podcast feed.
::  Run this from: C:\HermeticPipeline\github_pages_bootstrap\
:: ================================================================

cd /d C:\HermeticPipeline\github_pages_bootstrap

:: ── Refresh PATH to pick up newly installed tools ───────────────
:: winget installs to these locations — add them if not already in PATH
set "PATH=%PATH%;C:\Program Files\GitHub CLI;C:\Program Files\Git\cmd;C:\Program Files\Git\bin"
:: Also try user-level installs
set "PATH=%PATH%;%LOCALAPPDATA%\Programs\GitHub CLI;%LOCALAPPDATA%\GitHub CLI"
:: Pull in system PATH from registry in case this session is stale
for /f "tokens=2*" %%A in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v PATH 2^>nul') do set "SYSPATH=%%B"
if defined SYSPATH set "PATH=%PATH%;%SYSPATH%"

echo Checking tools...
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ERROR: Git not installed.
    echo Download at: https://git-scm.com/download/win
    echo Install with default options, CLOSE this window, then run this again.
    pause & exit /b 1
)
echo   Git: OK

gh --version >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ERROR: GitHub CLI not found in PATH even after install.
    echo This is a PATH refresh issue. Try ONE of these:
    echo   1. Close this CMD window and open a new one, then run again.
    echo   2. Or run:  "C:\Program Files\GitHub CLI\gh.exe" auth login
    echo      and replace 'gh' with that full path in this script.
    pause & exit /b 1
)
echo   GitHub CLI: OK

echo.
echo Step 1: Authenticate with GitHub...
echo (Browser will open. Log in and click Authorize.)
echo.
gh auth login --web --git-protocol https

echo.
echo Step 2: Configure git identity (needed for commits)...
git config --global user.email "myceliation@gmail.com"
git config --global user.name "myceliation"

echo.
echo Step 3: Initialise repo (if first time)...
if not exist ".git" (
    git init
    git branch -M main
    git remote add origin https://github.com/myceliation/sktelema-podcast.git
    echo Repo initialised.
) else (
    echo Repo already initialised.
)

echo.
echo Step 4: Copy latest feed from podcast folder (if exists)...
if exist "C:\HermeticPipeline\podcast\feed.xml" (
    copy /Y "C:\HermeticPipeline\podcast\feed.xml" "feed.xml"
    echo Copied updated feed.xml
)

echo.
echo Step 5: Commit and push...
git add -A
git commit -m "Update podcast feed %DATE%"
git push -u origin main

if %errorlevel%==0 (
    echo.
    echo ============================================================
    echo  SUCCESS.
    echo.
    echo  Your feed is now at:
    echo  https://myceliation.github.io/sktelema-podcast/feed.xml
    echo.
    echo  GitHub Pages takes 1-2 minutes to go live.
    echo  After that:
    echo    1. Go to your Spotify for Podcasters show
    echo    2. Settings - look for RSS / distribution settings
    echo    3. Paste: https://myceliation.github.io/sktelema-podcast/feed.xml
    echo ============================================================
) else (
    echo.
    echo PUSH FAILED.
    echo Try running:  gh auth login
    echo Then run this script again.
)

pause
