@echo off
cd /d "%~dp0"
python -m pip install -q -r requirements.txt
echo.
echo Offene Fenster (zum Finden des Spiel-Namens):
python spielanalyse.py windows
echo.
set /p FENSTER=Teil des Fenstertitels vom Spiel eingeben (z.B. Car For Sale), leer = ganzer Bildschirm: 
if "%FENSTER%"=="" (
  python spielanalyse.py record --out sessions
) else (
  python spielanalyse.py record --out sessions --window "%FENSTER%"
)
echo.
echo Aufnahme beendet. Jetzt den Bericht bauen (Ordnername aus der Zeile "Fertig:" oben):
echo   python spielanalyse.py report sessions\ORDNERNAME
pause
