@echo off
setlocal EnableDelayedExpansion

cd /d "%~dp0"

REM Stop Flutter (user should Ctrl+C manually)
echo [INFO] Stopping Docker compose stacks...
docker compose down

if exist ai\docker-compose.ai.yml (
  pushd ai
  docker compose -f docker-compose.ai.yml down
  popd
)

echo [INFO] Stop complete.
