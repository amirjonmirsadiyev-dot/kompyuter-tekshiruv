@echo off
chcp 65001 >nul
echo Kompyuter tekshiruvi boshlandi...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check_pc.ps1"
echo.
echo Batareya hisoboti tayyorlanmoqda (noutbuk uchun)...
powercfg /batteryreport /output "%~dp0BATAREYA_%COMPUTERNAME%.html" >nul 2>&1
echo Tayyor. Fayllar shu papkada.
pause
