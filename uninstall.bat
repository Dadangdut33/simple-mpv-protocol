@echo off
echo Removing simple-mpv-protocol:// handler...

reg delete "HKCU\Software\Classes\simple-mpv-protocol" /f >nul 2>&1
reg delete "HKCR\simple-mpv-protocol" /f >nul 2>&1

echo [SUCCESS] simple-mpv-protocol:// unregistered!
pause
