@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

set "PS_SCRIPT=%SCRIPT_DIR%\mpv-protocol.ps1"

if not exist "%PS_SCRIPT%" (
    echo [ERROR] Could not find mpv-protocol.ps1 in "%SCRIPT_DIR%"
    pause
    exit /b 1
)

echo Registering simple-mpv-protocol:// handler...
reg add "HKCU\Software\Classes\simple-mpv-protocol" /ve /d "URL:simple-mpv-protocol" /f >nul
reg add "HKCU\Software\Classes\simple-mpv-protocol" /v "URL Protocol" /d "" /f >nul
reg add "HKCU\Software\Classes\simple-mpv-protocol\shell\open\command" /ve /d "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"%PS_SCRIPT%\" \"%%1\"" /f >nul

if %errorlevel% equ 0 (
    echo [SUCCESS] simple-mpv-protocol:// registered!
    echo Target script: %PS_SCRIPT%
) else (
    echo [ERROR] Failed to write registry keys.
)

pause
