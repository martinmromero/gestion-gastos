# Script de build y despliegue para Gestión de Gastos (PowerShell)
# Configuración para bypass de ExecutionPolicy
[CmdletBinding()]
param(
    [Parameter(Position=0)]
    [string]$Action = "help"
)

# Configurar ErrorActionPreference
$ErrorActionPreference = "Stop"

# Función para mostrar ayuda
function Show-Help {
    Write-Host "🔧 Script de build para Gestión de Gastos" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Uso: .\build.ps1 [ACCION]" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Acciones disponibles:" -ForegroundColor Green
    Write-Host "  open      Abrir aplicación en el navegador (sin Docker)" -ForegroundColor White
    Write-Host "  build     Construir imagen Docker" -ForegroundColor White
    Write-Host "  run       Ejecutar aplicación localmente con Docker" -ForegroundColor White
    Write-Host "  push      Subir imagen a Docker Hub" -ForegroundColor White
    Write-Host "  deploy    Desplegar con docker-compose" -ForegroundColor White
    Write-Host "  clean     Limpiar imágenes y contenedores" -ForegroundColor White
    Write-Host "  status    Mostrar estado actual" -ForegroundColor White
    Write-Host "  help      Mostrar esta ayuda" -ForegroundColor White
    Write-Host ""
    Write-Host "Ejemplos:" -ForegroundColor Magenta
    Write-Host "  .\build.ps1 open       # Abrir sin Docker" -ForegroundColor Gray
    Write-Host "  .\build.ps1 build      # Construir imagen" -ForegroundColor Gray
    Write-Host "  .\build.ps1 deploy     # Desplegar con Docker" -ForegroundColor Gray
    Write-Host ""
}

# Función para verificar Docker
function Test-Docker {
    try {
        docker info 2>$null | Out-Null
        return $true
    }
    catch {
        Write-Host "❌ Error: Docker no está corriendo" -ForegroundColor Red
        Write-Host "Por favor, inicia Docker Desktop y vuelve a intentar" -ForegroundColor Yellow
        return $false
    }
}

# Función para abrir aplicación sin Docker
function Open-Application {
    Write-Host "🚀 Abriendo aplicación en el navegador..." -ForegroundColor Blue
    
    $indexPath = Join-Path $PWD "index.html"
    
    if (Test-Path $indexPath) {
        try {
            Start-Process $indexPath
            Write-Host "✅ Aplicación abierta en el navegador" -ForegroundColor Green
            Write-Host "📁 Ubicación: $indexPath" -ForegroundColor Yellow
        }
        catch {
            Write-Host "❌ Error al abrir el navegador" -ForegroundColor Red
            Write-Host "Intenta abrir manualmente: $indexPath" -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "❌ Error: No se encontró index.html" -ForegroundColor Red
        Write-Host "Asegúrate de estar en la carpeta correcta del proyecto" -ForegroundColor Yellow
    }
}

# Función para construir imagen
function Build-Image {
    Write-Host "📦 Construyendo imagen Docker..." -ForegroundColor Blue
    docker build -t gestion-gastos:latest .
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Imagen construida exitosamente" -ForegroundColor Green
    } else {
        Write-Host "❌ Error al construir la imagen" -ForegroundColor Red
        exit 1
    }
}

# Función para ejecutar localmente
function Start-Local {
    Write-Host "🚀 Ejecutando aplicación localmente..." -ForegroundColor Blue
    
    # Detener contenedor existente si existe
    docker stop gestion-gastos-local 2>$null | Out-Null
    docker rm gestion-gastos-local 2>$null | Out-Null
    
    docker run -d -p 8080:80 --name gestion-gastos-local gestion-gastos:latest
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Aplicación ejecutándose en http://localhost:8080" -ForegroundColor Green
        Write-Host "Para detener: docker stop gestion-gastos-local" -ForegroundColor Yellow
    } else {
        Write-Host "❌ Error al ejecutar la aplicación" -ForegroundColor Red
    }
}

# Función para subir a Docker Hub
function Push-Image {
    Write-Host "📤 Subiendo imagen a Docker Hub..." -ForegroundColor Blue
    
    $dockerUsername = $env:DOCKER_USERNAME
    if (-not $dockerUsername) {
        $dockerUsername = Read-Host "Ingresa tu usuario de Docker Hub"
    }
    
    docker tag gestion-gastos:latest "$dockerUsername/gestion-gastos:latest"
    docker push "$dockerUsername/gestion-gastos:latest"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Imagen subida exitosamente" -ForegroundColor Green
    } else {
        Write-Host "❌ Error al subir la imagen" -ForegroundColor Red
    }
}

# Función para desplegar con compose
function Deploy-Compose {
    Write-Host "🐳 Desplegando con Docker Compose..." -ForegroundColor Blue
    docker-compose up -d
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Aplicación desplegada en http://localhost:8080" -ForegroundColor Green
        Write-Host "Para ver logs: docker-compose logs -f" -ForegroundColor Yellow
        Write-Host "Para detener: docker-compose down" -ForegroundColor Yellow
    } else {
        Write-Host "❌ Error al desplegar con Docker Compose" -ForegroundColor Red
    }
}

# Función para limpiar
function Clear-Docker {
    Write-Host "🧹 Limpiando contenedores e imágenes..." -ForegroundColor Blue
    
    # Detener y remover contenedores
    docker stop gestion-gastos-local 2>$null | Out-Null
    docker rm gestion-gastos-local 2>$null | Out-Null
    docker-compose down 2>$null | Out-Null
    
    # Remover imágenes
    docker rmi gestion-gastos:latest 2>$null | Out-Null
    
    # Limpiar sistema
    docker system prune -f | Out-Null
    
    Write-Host "✅ Limpieza completada" -ForegroundColor Green
}

# Función para mostrar estado
function Show-Status {
    Write-Host "📊 Estado de la aplicación:" -ForegroundColor Cyan
    Write-Host ""
    
    # Verificar contenedores
    $containers = docker ps --filter "name=gestion-gastos" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    if ($containers) {
        Write-Host "Contenedores activos:" -ForegroundColor Green
        Write-Host $containers
    } else {
        Write-Host "No hay contenedores activos" -ForegroundColor Yellow
    }
    
    Write-Host ""
    
    # Verificar imágenes
    $images = docker images gestion-gastos --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"
    if ($images) {
        Write-Host "Imágenes disponibles:" -ForegroundColor Green
        Write-Host $images
    } else {
        Write-Host "No hay imágenes construidas" -ForegroundColor Yellow
    }
}

# Script principal
Write-Host "🏗️  Gestión de Gastos - Script de Build" -ForegroundColor Cyan
Write-Host "===========================================" -ForegroundColor Gray
Write-Host ""

switch ($Action.ToLower()) {
    "open" {
        Open-Application
    }
    "build" {
        if (Test-Docker) {
            Build-Image
        }
    }
    "run" {
        if (Test-Docker) {
            Build-Image
            Start-Local
        }
    }
    "push" {
        if (Test-Docker) {
            Build-Image
            Push-Image
        }
    }
    "deploy" {
        if (Test-Docker) {
            Deploy-Compose
        }
    }
    "clean" {
        if (Test-Docker) {
            Clear-Docker
        }
    }
    "status" {
        if (Test-Docker) {
            Show-Status
        }
    }
    "help" {
        Show-Help
    }
    default {
        Write-Host "❌ Acción no válida: $Action" -ForegroundColor Red
        Write-Host ""
        Show-Help
        exit 1
    }
}