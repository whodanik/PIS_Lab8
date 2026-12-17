@echo off
setlocal
cd /d "%~dp0"
if not defined STRUCTURIZR_PORT set "STRUCTURIZR_PORT=8080"
docker compose config -q || goto error
docker compose run --rm --no-deps structurizr validate -workspace /usr/local/structurizr/workspace.dsl || goto error
docker compose up -d || goto error
echo http://127.0.0.1:%STRUCTURIZR_PORT%/
powershell -NoProfile -Command "for ($i=0; $i -lt 90; $i++) {try {Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 'http://127.0.0.1:%STRUCTURIZR_PORT%/' -ErrorAction Stop | Out-Null; exit 0} catch {Start-Sleep -Seconds 1}}; exit 1"
if errorlevel 1 goto logs
start "" "http://127.0.0.1:%STRUCTURIZR_PORT%/"
exit /b 0
:logs
docker compose logs --tail=40 structurizr
:error
echo Check Docker Desktop and the port, then retry.
pause
exit /b 1
