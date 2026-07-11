@echo off

timeout /t 5 /nobreak
taskkill /F /IM Explorer.exe
start explorer

powershell.exe -ExecutionPolicy Bypass -File "C:\Windows\IMOD.ps1"

exit

