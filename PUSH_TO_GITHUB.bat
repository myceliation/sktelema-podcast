@echo off
:: ================================================================
::  PUSH_TO_GITHUB.bat
::  Run this ONCE to initialise the GitHub repo and enable Pages.
::  After that, run it again after each episode to update the feed.
::
::  REQUIRES: Git for Windows (git-scm.com) + GitHub CLI (cli.github.com)
::  Both are free.
:: ================================================================

set REPO_DIR=C:\HermeticPipeline\github_pages_bootstrap
set REPO_URL=https://github.com/myceliation/sktelema-podcast.git

cd /d "%REPO_DIR%"

echo Checking for git...
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Git not installed. Get it at: https://git-scm.com/download/win
    pause & exit /b 1
)

echo Checking for gh CLI...
gh --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: GitHub CLI not installed. Get it at: https://cli.github.com
    pause & exit /b 1
)

:: First time setup
if not exist ".git" (
    echo Initialising repo...
    git init
    git branch -M main
    git remote add origin %REPO_URL%
)

:: Copy latest feed.xml from podcast folder if it exists
if exist "C:\HermeticPipeline\podcast\feed.xml" (
    copy /Y "C:\HermeticPipeline\podcast\feed.xml" "%REPO_DIR%\feed.xml"
    echo Copied latest feed.xml from podcast folder.
)

:: Stage and push
git add -A
git commit -m "Update feed %DATE% %TIME%"
git push -u origin main 2>nul || git push origin main

if %errorlevel%==0 (
    echo.
    echo SUCCESS. Feed is live at:
    echo   https://myceliation.github.io/sktelema-podcast/feed.xml
    echo.
    echo GitHub Pages will be active within 1-2 minutes.
    echo After that, go to your Spotify for Podcasters show:
    echo   Settings - RSS feed - Import your own RSS feed
    echo   Paste: https://myceliation.github.io/sktelema-podcast/feed.xml
) else (
    echo.
    echo PUSH FAILED. Try: gh auth login   then run this again.
)

pause
