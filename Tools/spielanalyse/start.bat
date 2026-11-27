@echo off
cd /d "%~dp0"
python -m pip install -q -r requirements.txt
python spielanalyse.py record --out sessions
echo.
echo Aufnahme beendet. Jetzt den Bericht bauen (Ordnername aus der Zeile "Fertig:" oben):
echo   python spielanalyse.py report sessions\ORDNERNAME
pause
