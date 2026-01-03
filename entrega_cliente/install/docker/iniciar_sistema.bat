@echo off
REM ============================================
REM INICIAR SISTEMA CON DOCKER
REM ============================================

echo.
echo ========================================
echo    INICIANDO SISTEMA (Docker)
echo ========================================
echo.

REM Verificar Docker
docker --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker no esta instalado o no esta corriendo.
    echo.
    echo Por favor:
    echo  1. Instale Docker Desktop desde: https://docker.com
    echo  2. Inicie Docker Desktop
    echo  3. Ejecute este script de nuevo
    echo.
    pause
    exit /b 1
)

echo [OK] Docker encontrado
echo.

REM Iniciar servicios
echo Iniciando servicios...
docker-compose up -d

if errorlevel 1 (
    echo.
    echo [ERROR] No se pudo iniciar el sistema.
    echo Verifique que Docker Desktop este corriendo.
    pause
    exit /b 1
)

echo.
echo Esperando a que los servicios esten listos...
timeout /t 10 /nobreak >nul

echo.
echo ========================================
echo    SISTEMA INICIADO
echo ========================================
echo.
echo Accesos:
echo  - n8n: http://localhost:5678
echo    Usuario: admin
echo    Contrasena: admin123
echo.
echo Para detener: docker-compose down
echo.
pause
