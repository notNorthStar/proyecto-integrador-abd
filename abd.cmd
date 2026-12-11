@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0harness\abd.ps1" %*
exit /b %ERRORLEVEL%
