del /s /f /q c:\windows\temp\*.* 
rd /s /q c:\windows\temp 
md c:\windows\temp 

del /s /f /q %temp%\*.* 
rd /s /q %temp% 
md %temp% 

rd /s /q c:\windows\tempor~1 2>nul
rd /s /q c:\windows\temp 2>nul
rd /s /q c:\windows\tmp 2>nul
del /s /f /q c:\windows\ff*.tmp 2>nul
rd /s /q c:\windows\history 2>nul
rd /s /q c:\windows\cookies 2>nul
rd /s /q c:\windows\recent 2>nul
rd /s /q c:\windows\spool\printers 2>nul

powershell -NoProfile -ExecutionPolicy Bypass -Command "& { Get-PnpDevice | Where-Object { $_.Status -eq 'Unknown' } | ForEach-Object { pnputil /remove-device $_.InstanceId } }"