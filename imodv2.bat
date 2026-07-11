@echo off
:: request administrator privileges
DISM >nul 2>&1 || (
    PowerShell Start -Verb RunAs '%0' 2> nul || (
        echo error: right-click on the "%~f0" script and select "Run as administrator"
        pause
    )
    exit /b 1
)

:: start applications
PowerShell C:\XHCI-IMOD-Interval.ps1
