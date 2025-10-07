#!/bin/bash
# Script de build y despliegue para Gestión de Gastos

set -e  # Salir si hay algún error

echo "🏗️  Construyendo aplicación Gestión de Gastos..."

# Función para mostrar ayuda
show_help() {
    echo "Uso: ./build.sh [OPCION]"
    echo ""
    echo "Opciones:"
    echo "  build     Construir imagen Docker"
    echo "  run       Ejecutar aplicación localmente"
    echo "  push      Subir imagen a Docker Hub"
    echo "  deploy    Desplegar con docker-compose"
    echo "  clean     Limpiar imágenes y contenedores"
    echo "  help      Mostrar esta ayuda"
    echo ""
}

# Función para construir imagen
build_image() {
    echo "📦 Construyendo imagen Docker..."
    docker build -t gestion-gastos:latest .
    echo "✅ Imagen construida exitosamente"
}

# Función para ejecutar localmente
run_local() {
    echo "🚀 Ejecutando aplicación localmente..."
    docker run -d -p 8080:80 --name gestion-gastos-local gestion-gastos:latest
    echo "✅ Aplicación ejecutándose en http://localhost:8080"
}

# Función para subir a Docker Hub
push_image() {
    echo "📤 Subiendo imagen a Docker Hub..."
    if [ -z "$DOCKER_USERNAME" ]; then
        read -p "Ingresa tu usuario de Docker Hub: " DOCKER_USERNAME
    fi
    
    docker tag gestion-gastos:latest $DOCKER_USERNAME/gestion-gastos:latest
    docker push $DOCKER_USERNAME/gestion-gastos:latest
    echo "✅ Imagen subida exitosamente"
}

# Función para desplegar con compose
deploy_compose() {
    echo "🐳 Desplegando con Docker Compose..."
    docker-compose up -d
    echo "✅ Aplicación desplegada en http://localhost:8080"
}

# Función para limpiar
clean_docker() {
    echo "🧹 Limpiando contenedores e imágenes..."
    docker stop gestion-gastos-local 2>/dev/null || true
    docker rm gestion-gastos-local 2>/dev/null || true
    docker-compose down 2>/dev/null || true
    docker rmi gestion-gastos:latest 2>/dev/null || true
    echo "✅ Limpieza completada"
}

# Verificar que Docker esté corriendo
check_docker() {
    if ! docker info >/dev/null 2>&1; then
        echo "❌ Error: Docker no está corriendo"
        echo "Por favor, inicia Docker Desktop y vuelve a intentar"
        exit 1
    fi
}

# Script principal
case "$1" in
    "build")
        check_docker
        build_image
        ;;
    "run")
        check_docker
        build_image
        run_local
        ;;
    "push")
        check_docker
        build_image
        push_image
        ;;
    "deploy")
        check_docker
        deploy_compose
        ;;
    "clean")
        check_docker
        clean_docker
        ;;
    "help"|"")
        show_help
        ;;
    *)
        echo "❌ Opción no válida: $1"
        show_help
        exit 1
        ;;
esac