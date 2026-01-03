@echo off
REM ============================================
REM SCRIPT DE INICIO DEL SISTEMA
REM Sistema de Cotizaciones FAMAQ
REM ============================================

echo.
echo ========================================
echo    INICIANDO SISTEMA DE COTIZACIONES
echo ========================================
echo.

REM Verificar n8n
echo Verificando n8n...
where npx >nul 2>&1
if errorlevel 1 (
    echo [AVISO] Node.js no encontrado. n8n podria no funcionar.
    echo         Instale Node.js desde: https://nodejs.org
    echo.
)

REM Iniciar n8n en segundo plano
echo Iniciando motor de automatizaciones (n8n)...
start /B cmd /c "npx n8n start --tunnel" >nul 2>&1

REM Esperar a que n8n inicie
echo Esperando a que n8n este listo...
timeout /t 5 /nobreak >nul

REM Verificar que n8n responde
curl -s http://localhost:5678 >nul 2>&1
if errorlevel 1 (
    echo [AVISO] n8n no responde aun. Puede tardar unos segundos mas.
) else (
    echo [OK] n8n funcionando en http://localhost:5678
)

echo.
echo ========================================
echo    SISTEMA LISTO
echo ========================================
echo.
echo Accesos:
echo  - n8n (automatizaciones): http://localhost:5678
echo  - Aplicacion: Abra el icono en el escritorio
echo.
echo Para detener n8n, cierre esta ventana.
echo.
echo ========================================

REM Mantener ventana abierta
cmd /k
