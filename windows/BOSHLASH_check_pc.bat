@echo off
chcp 65001 >nul
echo Kompyuter tekshiruvi boshlandi...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check_pc.ps1"
echo.
echo Batareya hisoboti tayyorlanmoqda (noutbuk uchun)...
powercfg /batteryreport /output "%~dp0BATAREYA_%COMPUTERNAME%.html" >nul 2>&1
echo Tayyor. Fayllar shu papkada.
echo.
if exist "%~dp0..\ekran_test.html" (
  choice /c HY /m "Ekran testini (o'lik piksellar) ochaymi? H - ha, Y - yo'q"
  if not errorlevel 2 start "" "%~dp0..\ekran_test.html"
)
pause
