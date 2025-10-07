# Dockerfile para Gestión de Gastos con Node.js y PostgreSQL
# Usa una imagen base de Node.js
FROM node:18-alpine

# Información del mantenedor
LABEL maintainer="tu-email@ejemplo.com"
LABEL description="Aplicación web para gestión de gastos personales con base de datos"
LABEL version="2.0"

# Crear directorio de la aplicación
WORKDIR /usr/src/app

# Instalar curl para healthcheck
RUN apk add --no-cache curl

# Copiar archivos de dependencias
COPY package*.json ./

# Instalar dependencias
RUN npm install --omit=dev

# Copiar archivos de la aplicación
COPY server.js ./
COPY index.html ./
COPY css/ ./css/
COPY js/ ./js/

# Crear directorio para logs
RUN mkdir -p /var/log/app

# Crear usuario no privilegiado
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

# Cambiar permisos
RUN chown -R nodejs:nodejs /usr/src/app /var/log/app
USER nodejs

# Exponer puerto 3000
EXPOSE 3000

# Healthcheck para verificar que la aplicación esté funcionando
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:3000/health || exit 1

# Comando para iniciar la aplicación
CMD ["npm", "start"]