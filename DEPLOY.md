# 🐳 Guía de Despliegue con Docker

Esta guía te ayudará a desplegar tu aplicación de Gestión de Gastos usando Docker, tanto localmente como en la nube.

## 📋 Prerrequisitos

- Docker instalado ([Descargar Docker](https://www.docker.com/products/docker-desktop))
- Docker Compose (incluido con Docker Desktop)
- Cuenta en un proveedor de nube (opcional para despliegue en producción)

## 🚀 Despliegue Local

### Opción 1: Docker Build Manual
```bash
# Construir la imagen
docker build -t gestion-gastos .

# Ejecutar el contenedor
docker run -d -p 8080:80 --name gastos-app gestion-gastos

# Abrir en el navegador: http://localhost:8080
```

### Opción 2: Docker Compose (Recomendado)
```bash
# Ejecutar la aplicación
docker-compose up -d

# Ver logs
docker-compose logs -f

# Detener la aplicación
docker-compose down

# Reconstruir y ejecutar
docker-compose up --build -d
```

### Verificar el Despliegue
```bash
# Verificar que el contenedor esté corriendo
docker ps

# Ver logs del contenedor
docker logs gestion-gastos

# Acceder al contenedor (para debugging)
docker exec -it gestion-gastos sh

# Verificar salud de la aplicación
curl http://localhost:8080/health
```

## ☁️ Despliegue en la Nube

### 1. Docker Hub (Registry Público)

#### Subir imagen a Docker Hub:
```bash
# Login en Docker Hub
docker login

# Tagear la imagen
docker tag gestion-gastos tu-usuario/gestion-gastos:latest

# Subir imagen
docker push tu-usuario/gestion-gastos:latest
```

#### Usar la imagen en cualquier servidor:
```bash
docker run -d -p 80:80 tu-usuario/gestion-gastos:latest
```

### 2. Heroku (PaaS)

#### Crear archivo `heroku.yml`:
```yaml
build:
  docker:
    web: Dockerfile
run:
  web: nginx -g "daemon off;"
```

#### Comandos de despliegue:
```bash
# Login en Heroku
heroku login
heroku container:login

# Crear aplicación
heroku create tu-app-gastos

# Desplegar
heroku container:push web -a tu-app-gastos
heroku container:release web -a tu-app-gastos

# Abrir aplicación
heroku open -a tu-app-gastos
```

### 3. DigitalOcean App Platform

#### Crear archivo `.do/app.yaml`:
```yaml
name: gestion-gastos
services:
- name: web
  source_dir: /
  dockerfile_path: Dockerfile
  http_port: 80
  instance_count: 1
  instance_size_slug: basic-xxs
  routes:
  - path: /
```

#### Desplegar:
1. Conectar repositorio de GitHub
2. DigitalOcean detectará automáticamente la configuración
3. La aplicación se desplegará automáticamente

### 4. AWS (Amazon Web Services)

#### Usando AWS App Runner:
```bash
# Crear archivo apprunner.yaml
version: 1.0
runtime: docker
build:
  commands:
    build:
      - echo "No build commands"
run:
  runtime-version: latest
  command: nginx -g "daemon off;"
  network:
    port: 80
    env: PORT
```

#### Usando ECS (Elastic Container Service):
1. Subir imagen a Amazon ECR
2. Crear definición de tarea en ECS
3. Crear servicio y cluster
4. Configurar Load Balancer

### 5. Google Cloud Platform

#### Usando Cloud Run:
```bash
# Configurar gcloud
gcloud auth login
gcloud config set project tu-proyecto

# Subir imagen a Container Registry
docker tag gestion-gastos gcr.io/tu-proyecto/gestion-gastos
docker push gcr.io/tu-proyecto/gestion-gastos

# Desplegar en Cloud Run
gcloud run deploy gestion-gastos \
  --image gcr.io/tu-proyecto/gestion-gastos \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

### 6. Netlify (Solo archivos estáticos)

Para Netlify, no necesitas Docker. Simplemente:
```bash
# Instalar Netlify CLI
npm install -g netlify-cli

# Desplegar directamente los archivos
netlify deploy --prod --dir .
```

## 🔧 Configuraciones Avanzadas

### Variables de Entorno
Crea un archivo `.env` para configuraciones:
```env
# .env
NGINX_HOST=mi-dominio.com
NGINX_PORT=80
SSL_ENABLED=false
```

Usa en docker-compose:
```yaml
services:
  web:
    build: .
    env_file: .env
```

### SSL/HTTPS con Let's Encrypt
Para producción con HTTPS, usa Traefik:

```yaml
# docker-compose.prod.yml
version: '3.8'
services:
  traefik:
    image: traefik:v2.10
    command:
      - --certificatesresolvers.letsencrypt.acme.tlschallenge=true
      - --certificatesresolvers.letsencrypt.acme.email=tu@email.com
      - --certificatesresolvers.letsencrypt.acme.storage=/letsencrypt/acme.json
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - letsencrypt:/letsencrypt
  
  web:
    build: .
    labels:
      - "traefik.http.routers.gastos.tls.certresolver=letsencrypt"

volumes:
  letsencrypt:
```

### Monitoreo y Logs
```bash
# Ver logs en tiempo real
docker-compose logs -f web

# Ver uso de recursos
docker stats gestion-gastos

# Backup de logs
docker cp gestion-gastos:/var/log/nginx ./logs-backup
```

## 🛠️ Troubleshooting

### Problemas Comunes

#### El contenedor no inicia:
```bash
# Ver logs detallados
docker logs gestion-gastos

# Verificar configuración de nginx
docker run -it gestion-gastos nginx -t
```

#### Puerto ya en uso:
```bash
# Cambiar puerto en docker-compose.yml
ports:
  - "8081:80"  # Usar puerto 8081 en lugar de 8080
```

#### Archivos no se actualizan:
```bash
# Forzar rebuild sin caché
docker-compose build --no-cache
docker-compose up -d
```

#### Problemas de permisos:
```bash
# Verificar permisos dentro del contenedor
docker exec -it gestion-gastos ls -la /usr/share/nginx/html
```

### Comandos Útiles

```bash
# Limpiar sistema Docker
docker system prune -a

# Ver imágenes
docker images

# Eliminar imagen específica
docker rmi gestion-gastos

# Ver contenedores activos
docker ps

# Ver todos los contenedores
docker ps -a

# Estadísticas de uso
docker stats
```

## 🚀 Deploy en Producción

### Checklist de Producción

- [ ] Configurar dominio personalizado
- [ ] Habilitar HTTPS/SSL
- [ ] Configurar backup automático
- [ ] Configurar monitoreo
- [ ] Configurar logs centralizados
- [ ] Configurar auto-scaling (si es necesario)
- [ ] Configurar health checks
- [ ] Configurar CI/CD pipeline

### Ejemplo de CI/CD con GitHub Actions

Crea `.github/workflows/deploy.yml`:
```yaml
name: Deploy to Production

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    
    - name: Build and push Docker image
      env:
        DOCKER_HUB_USERNAME: ${{ secrets.DOCKER_HUB_USERNAME }}
        DOCKER_HUB_PASSWORD: ${{ secrets.DOCKER_HUB_PASSWORD }}
      run: |
        docker login -u $DOCKER_HUB_USERNAME -p $DOCKER_HUB_PASSWORD
        docker build -t $DOCKER_HUB_USERNAME/gestion-gastos:latest .
        docker push $DOCKER_HUB_USERNAME/gestion-gastos:latest
    
    - name: Deploy to server
      run: |
        # Comandos específicos de tu proveedor de nube
```

---

¡Con esta configuración, tu aplicación estará lista para desplegarse en cualquier entorno! 🎉