@echo off
title Home Diagnostic Center Local Server
echo Starting Home Diagnostic Center local server...
start http://localhost:5500/
powershell -ExecutionPolicy Bypass -File "%~dp0server.ps1" -Port 5500
pause
