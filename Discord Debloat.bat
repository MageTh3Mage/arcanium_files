@echo off
setlocal enabledelayedexpansion
title Discord Cleaner by Mage

net session >nul 2>&1
if errorlevel 1 (
    echo [!] Please right-click and run as Administrator.
    pause
    exit /b 1
)

reg add "HKCU\Console" /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul 2>&1
for /f "tokens=*" %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set "WHITE=%ESC%[37m"
set "RED=%ESC%[31m"
set "GREEN=%ESC%[32m"
set "YELLOW=%ESC%[33m"
set "CYAN=%ESC%[36m"
set "RESET=%ESC%[0m"

set "KEEP_LANGUAGE=en-US.pak"
set "ALLOWED_BASES=discord_desktop_core discord_media discord_modules discord_utils discord_voice_filters discord_voice discord_desktop_overlay discord_krisp"

set "MODULES_REMOVED=0"
set "LANGUAGES_REMOVED=0"
set "LOGS_REMOVED=0"
set "VERSIONS_REMOVED=0"
set "CACHE_REMOVED=0"

echo %YELLOW%[*] Closing Discord processes...%RESET%
taskkill /F /IM Discord.exe >nul 2>&1
taskkill /F /IM Update.exe  >nul 2>&1
echo %YELLOW%[*] Waiting 3 seconds for file locks to release...%RESET%
timeout /t 3 /nobreak >nul

set "BASE_PATH=%LOCALAPPDATA%\Discord"
if not exist "%BASE_PATH%" (
    echo %RED%[!] Discord not found at %BASE_PATH%%RESET%
    goto :end
)

set "LATEST_APP="
for /f "delims=" %%d in ('dir /b /ad /o-n "%BASE_PATH%\app-*" 2^>nul') do (
    if not defined LATEST_APP set "LATEST_APP=%%d"
)
if not defined LATEST_APP (
    echo %RED%[!] No app-* folders found.%RESET%
    goto :end
)
set "LATEST_APP_PATH=%BASE_PATH%\%LATEST_APP%"
echo %YELLOW%[*] Using latest app folder: %LATEST_APP%%RESET%

set "MODULES_PATH=%LATEST_APP_PATH%\modules"
if exist "%MODULES_PATH%" (
    for /f "delims=" %%m in ('dir /b /ad "%MODULES_PATH%" 2^>nul') do (
        call :is_allowed "%%m"
        if errorlevel 1 (
            rd /s /q "%MODULES_PATH%\%%m" 2>nul
            echo %GREEN%[-] Removed module: %%m%RESET%
            set /a MODULES_REMOVED+=1
        )
    )
) else (
    echo %RED%[!] No modules folder found.%RESET%
)

set "LOCALES_PATH=%LATEST_APP_PATH%\locales"
if exist "%LOCALES_PATH%" (
    for /f "delims=" %%f in ('dir /b "%LOCALES_PATH%" 2^>nul') do (
        if /i not "%%f"=="%KEEP_LANGUAGE%" (
            del /q "%LOCALES_PATH%\%%f" 2>nul
            echo %GREEN%[-] Removed language: %%f%RESET%
            set /a LANGUAGES_REMOVED+=1
        )
    )
)

for /r "%BASE_PATH%" %%f in (*.log *.dmp *.nupkg) do (
    del /q "%%f" 2>nul
    echo %GREEN%[-] Removed: %%f%RESET%
    set /a LOGS_REMOVED+=1
)

for /f "delims=" %%d in ('dir /b /ad "%BASE_PATH%\app-*" 2^>nul') do (
    if /i not "%%d"=="%LATEST_APP%" (
        rd /s /q "%BASE_PATH%\%%d" 2>nul
        echo %GREEN%[-] Removed old version: %%d%RESET%
        set /a VERSIONS_REMOVED+=1
    )
)

for %%c in ("Cache" "GPUCache" "Code Cache") do (
    set "CACHE_DIR=!BASE_PATH!\%%~c"
    if exist "!CACHE_DIR!" (
        for /r "!CACHE_DIR!" %%f in (*) do (
            del /q "%%f" 2>nul
            echo %GREEN%[-] Removed cache: %%f%RESET%
            set /a CACHE_REMOVED+=1
        )
    )
)

echo.
echo %CYAN%[*] ===== Cleanup Summary =====%RESET%
echo %WHITE%[*] Modules removed:       %MODULES_REMOVED%%RESET%
echo %WHITE%[*] Languages removed:     %LANGUAGES_REMOVED%%RESET%
echo %WHITE%[*] Logs/dumps removed:    %LOGS_REMOVED%%RESET%
echo %WHITE%[*] Old versions removed:  %VERSIONS_REMOVED%%RESET%
echo %WHITE%[*] Cache files removed:   %CACHE_REMOVED%%RESET%
echo %CYAN%[*] Mage successfully cleaned your discord ^<3%RESET%

echo.
set /p "RELAUNCH=%YELLOW%[?] Relaunch Discord? (Y/N): %RESET%"
if /i "!RELAUNCH!"=="Y" (
    start "" "%LOCALAPPDATA%\Discord\Update.exe" --processStart Discord.exe
    echo %CYAN%[*] Launching Discord...%RESET%
)

goto :end

:is_allowed
set "_name=%~1"
set "_allowed=0"
for %%b in (%ALLOWED_BASES%) do (
    if /i "!_name!"=="%%b" set "_allowed=1"
    if "!_allowed!"=="0" (
        set "_suffix=!_name:%%b-=!"
        if /i not "!_suffix!"=="!_name!" (
            echo !_suffix!| findstr /r /c:"^[0-9][0-9]*$" >nul 2>&1
            if not errorlevel 1 set "_allowed=1"
        )
    )
)
if "!_allowed!"=="1" ( exit /b 0 ) else ( exit /b 1 )

:end
echo.
pause