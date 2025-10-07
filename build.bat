@echo off
REM Script de build simple para Gestión de Gastos (Batch)
setlocal enabledelayedexpansion

echo.
echo 🏗️  Gestión de Gastos - Script de Build
echo =====================================
echo.

if "%1"=="" goto help
if "%1"=="help" goto help
if "%1"=="open" goto open
if "%1"=="build" goto build
if "%1"=="deploy" goto deploy
if "%1"=="clean" goto clean
goto invalid

:help
echo Uso: build.bat [ACCION]
echo.
echo Acciones disponibles:
echo   open      Abrir aplicación en el navegador
echo   build     Construir imagen Docker
echo   deploy    Desplegar con docker-compose
echo   clean     Limpiar contenedores Docker
echo   help      Mostrar esta ayuda
echo.
echo Ejemplos:
echo   build.bat open
echo   build.bat deploy
echo.
goto end

:open
echo 🚀 Abriendo aplicación en el navegador...
if exist "index.html" (
    start "" "index.html"
    echo ✅ Aplicación abierta exitosamente
) else (
    echo ❌ Error: No se encontró index.html
    echo Asegúrate de estar en la carpeta correcta del proyecto
)
goto end

:build
echo 📦 Construyendo imagen Docker...
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Error: Docker no está instalado
    echo Instala Docker Desktop desde: https://www.docker.com/products/docker-desktop
    goto end
)
docker build -t gestion-gastos .
if errorlevel 1 (
    echo ❌ Error al construir la imagen
) else (
    echo ✅ Imagen construida exitosamente
)
goto end

:deploy
echo 🐳 Desplegando con Docker Compose...
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Error: Docker Compose no está disponible
    goto end
)
docker-compose up -d
if errorlevel 1 (
    echo ❌ Error al desplegar
) else (
    echo ✅ Aplicación desplegada en http://localhost:8080
    echo Para ver logs: docker-compose logs -f
    echo Para detener: docker-compose down
)
goto end

:clean
echo 🧹 Limpiando contenedores Docker...
docker-compose down 2>nul
docker stop gestion-gastos-local 2>nul
docker rm gestion-gastos-local 2>nul
docker rmi gestion-gastos:latest 2>nul
echo ✅ Limpieza completada
goto end

:invalid
echo ❌ Acción no válida: %1
echo.
goto help

:end
echo.
pause