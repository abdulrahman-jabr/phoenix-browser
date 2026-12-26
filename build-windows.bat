@echo off
chcp 65001 >nul
echo ============================================
echo  Phoenix Browser - Windows local build
echo ============================================
echo Prerequisites: Git, Python 3, Node.js 21+, MozillaBuild,
echo Visual Studio 2022 with C++ workload, 40GB free disk.
echo See README-PHOENIX-AR.md for details.
echo.
where git >nul 2>nul || (echo [ERROR] Git not found & pause & exit /b 1)
where node >nul 2>nul || (echo [ERROR] Node.js not found & pause & exit /b 1)
where python >nul 2>nul || (echo [ERROR] Python not found & pause & exit /b 1)
echo [1/4] Installing npm dependencies...
call npm ci || goto :fail
echo [2/4] Downloading Firefox engine and importing Phoenix patches...
call npm run init || goto :fail
echo [3/4] Building Phoenix (this takes a long time first run)...
call npm run build || goto :fail
echo [4/4] Packaging...
call npm run package || goto :fail
echo.
echo Done. Installer and portable zip are in the dist folder.
pause
exit /b 0
:fail
echo.
echo [ERROR] Build failed. Check the messages above.
pause
exit /b 1
