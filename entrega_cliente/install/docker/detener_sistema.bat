@echo off
REM ============================================
REM DETENER SISTEMA CON DOCKER
REM ============================================

echo.
echo ========================================
echo    DETENIENDO SISTEMA
echo ========================================
echo.

docker-compose down

echo.
echo [OK] Sistema detenido
echo.
pause
