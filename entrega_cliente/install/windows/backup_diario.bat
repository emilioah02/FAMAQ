@echo off
REM ============================================
REM SCRIPT DE BACKUP DIARIO
REM Sistema de Cotizaciones FAMAQ
REM ============================================

echo.
echo ========================================
echo    BACKUP DIARIO - Sistema Cotizaciones
echo ========================================
echo.

REM Configuracion
set FECHA=%date:~6,4%-%date:~3,2%-%date:~0,2%
set HORA=%time:~0,2%-%time:~3,2%
set HORA=%HORA: =0%

set ORIGEN=..\..\
set DESTINO=..\..\backups\%FECHA%_%HORA%

echo Fecha: %FECHA%
echo Hora: %HORA%
echo.

REM Crear carpeta de destino
echo Creando carpeta de backup...
mkdir "%DESTINO%" 2>nul

REM Copiar carpetas criticas
echo.
echo Copiando datos...
xcopy "%ORIGEN%data" "%DESTINO%\data" /E /I /Q /Y
if errorlevel 1 (
    echo [ERROR] No se pudo copiar data
    goto :error
)
echo [OK] Carpeta data copiada

echo Copiando configuracion...
xcopy "%ORIGEN%config" "%DESTINO%\config" /E /I /Q /Y
if errorlevel 1 (
    echo [ERROR] No se pudo copiar config
    goto :error
)
echo [OK] Carpeta config copiada

echo Copiando reglas...
xcopy "%ORIGEN%rules" "%DESTINO%\rules" /E /I /Q /Y
if errorlevel 1 (
    echo [ERROR] No se pudo copiar rules
    goto :error
)
echo [OK] Carpeta rules copiada

echo Copiando cotizaciones generadas...
xcopy "%ORIGEN%output" "%DESTINO%\output" /E /I /Q /Y
if errorlevel 1 (
    echo [AVISO] No hay cotizaciones o carpeta vacia
)
echo [OK] Carpeta output copiada

REM Resumen
echo.
echo ========================================
echo    BACKUP COMPLETADO EXITOSAMENTE
echo ========================================
echo.
echo Ubicacion: %DESTINO%
echo.
echo Contenido respaldado:
dir "%DESTINO%" /B
echo.

goto :fin

:error
echo.
echo ========================================
echo    ERROR EN EL BACKUP
echo ========================================
echo.
echo Verifique que:
echo  - La aplicacion esta cerrada
echo  - Tiene permisos de escritura
echo  - Hay espacio en disco
echo.
pause
exit /b 1

:fin
echo Presione cualquier tecla para cerrar...
pause >nul
