@'
@echo off
powershell -ExecutionPolicy Bypass -File "%~dp0start-vm.ps1"
if errorlevel 1 pause
'@ | Set-Content start-vm.bat
