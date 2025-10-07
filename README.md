# 📊 Gestión de Gastos

Una aplicación web moderna y responsive para gestionar gastos personales. Permite agregar gastos, establecer fechas de vencimiento, marcar como pagados y filtrar por estado.

## ✨ Características

- **Responsive Design**: Funciona perfectamente en móviles, tablets y PCs
- **Gestión de Gastos**: Agregar, editar y eliminar gastos fácilmente
- **Estados de Pago**: Marcar gastos como pagados o pendientes
- **Fechas de Vencimiento**: Control de fechas y alertas de vencimiento
- **Filtros**: Ver todos, pendientes, pagados o vencidos
- **Resumen Financiero**: Visualización de totales y estadísticas
- **Persistencia Local**: Los datos se guardan en el navegador
- **Interfaz Moderna**: Diseño limpio y profesional
- **Notificaciones**: Feedback visual para las acciones del usuario

## 🚀 Funcionalidades

### Gestión de Gastos
- ➕ Agregar nuevos gastos con descripción, monto y fecha de vencimiento
- ✅ Marcar gastos como pagados o pendientes
- 🗑️ Eliminar gastos con confirmación
- 📅 Control automático de fechas vencidas

### Filtros y Organización
- 📋 **Todos**: Ver todos los gastos
- ⏰ **Pendientes**: Solo gastos no pagados y no vencidos
- ✅ **Pagados**: Solo gastos marcados como pagados
- ⚠️ **Vencidos**: Solo gastos no pagados y vencidos

### Resumen Financiero
- 💰 **Total**: Suma de todos los gastos
- ⏳ **Pendientes**: Total de gastos por pagar
- ✅ **Pagados**: Total de gastos ya pagados

## 🛠️ Tecnologías Utilizadas

- **HTML5**: Estructura semántica y accesible
- **CSS3**: Diseño moderno con CSS Grid y Flexbox
- **JavaScript ES6+**: Lógica de aplicación con clases y módulos
- **LocalStorage**: Persistencia de datos en el navegador
- **Font Awesome**: Iconografía moderna
- **CSS Variables**: Sistema de diseño consistente

## 📱 Compatibilidad

- ✅ Chrome/Edge 80+
- ✅ Firefox 75+
- ✅ Safari 13+
- ✅ Dispositivos móviles iOS/Android
- ✅ Tablets y escritorio

## ⚡ Inicio Rápido (Windows)

La forma más fácil de empezar en Windows:

1. **Método Simple**: Hacer doble clic en `index.html`
2. **Método VS Code**: 
   - Abrir la carpeta en VS Code
   - Instalar extensión "Live Server"
   - Clic derecho en `index.html` → "Open with Live Server"
3. **Método PowerShell**:
   ```powershell
   # Abrir PowerShell en la carpeta del proyecto
   Start-Process index.html
   ```

## 🚀 Cómo usar

### Opción 1: Abrir directamente en el navegador
```powershell
# Simplemente hacer doble clic en index.html
# o abrir desde PowerShell:
Start-Process index.html  # PowerShell
# O simplemente:
.\index.html
```

### Opción 2: Usar Live Server (VS Code) - Recomendado
1. Instalar la extensión "Live Server" en VS Code
2. Hacer clic derecho en `index.html`
3. Seleccionar "Open with Live Server"

### Opción 3: Docker (Para despliegue)
```powershell
# Construir y ejecutar con Docker Compose
docker-compose up -d

# Abrir en el navegador: http://localhost:8080
```

### Opción 4: Script de PowerShell (Windows)
```powershell
# Habilitar ejecución de scripts (solo la primera vez)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Ejecutar script de build
.\build.ps1 help      # Ver opciones disponibles
.\build.ps1 deploy    # Desplegar con Docker
.\build.ps1 status    # Ver estado actual
```

### Opción 5: Servidor Local con Python
```powershell
# Navegar a la carpeta del proyecto
Set-Location gestion-gastos

# Si tienes Python instalado:
python -m http.server 8000

# Abrir en el navegador: http://localhost:8000
```

## 🐳 Despliegue con Docker

Esta aplicación está completamente containerizada y lista para desplegarse en cualquier entorno que soporte Docker.

### Despliegue Local
```powershell
# Usando Docker Compose (recomendado)
docker-compose up -d

# O construir manualmente
docker build -t gestion-gastos .
docker run -d -p 8080:80 gestion-gastos

# Para Windows sin Docker, usar el script de PowerShell:
# Primero habilitar ejecución de scripts:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
# Luego ejecutar:
.\build.ps1 deploy
```

### Despliegue en la Nube
Consulta el archivo `DEPLOY.md` para instrucciones detalladas de despliegue en:
- 🌊 **Heroku**
- ☁️ **DigitalOcean**
- 🚀 **AWS**
- 🌐 **Google Cloud**
- 📡 **Netlify**

### Características de la Imagen Docker
- ⚡ **Ligera**: Basada en nginx:alpine (~10MB)
- 🔒 **Segura**: Configuración de seguridad integrada
- 📊 **Monitoreada**: Health checks incluidos
- 🔧 **Optimizada**: Compresión gzip y cache headers

## 💡 Guía de Uso

### Agregar un Gasto
1. Completa el formulario con la descripción del gasto
2. Ingresa el monto (acepta decimales)
3. Selecciona la fecha de vencimiento
4. Haz clic en "Agregar Gasto"

### Gestionar Gastos
- **Marcar como Pagado**: Haz clic en el botón "Marcar pagado"
- **Eliminar**: Haz clic en "Eliminar" y confirma la acción
- **Filtrar**: Usa los botones de filtro para ver diferentes estados

### Atajos de Teclado
- `Ctrl/Cmd + N`: Enfocar formulario para nuevo gasto
- `Ctrl/Cmd + E`: Exportar datos
- `Escape`: Cerrar modal activo

## 🎨 Personalización

### Colores
Puedes personalizar los colores editando las variables CSS en `css/styles.css`:

```css
:root {
    --primary-color: #2563eb;
    --success-color: #059669;
    --warning-color: #d97706;
    --danger-color: #dc2626;
}
```

### Moneda
Para cambiar la moneda, edita la función `formatCurrency` en `js/app.js`:

```javascript
formatCurrency(amount) {
    return new Intl.NumberFormat('es-ES', {
        style: 'currency',
        currency: 'USD', // Cambiar aquí
        minimumFractionDigits: 2
    }).format(amount);
}
```

## 📊 Estructura del Proyecto

```
gestion-gastos/
├── index.html          # Página principal
├── css/
│   └── styles.css      # Estilos principales
├── js/
│   └── app.js          # Lógica de la aplicación
├── Dockerfile          # Configuración de Docker
├── docker-compose.yml  # Orquestación con Docker Compose
├── nginx.conf          # Configuración de nginx
├── .dockerignore       # Archivos ignorados por Docker
├── DEPLOY.md           # Guía de despliegue
└── README.md           # Documentación
```

## 🔧 Desarrollo

### Características Técnicas
- **Arquitectura**: Patrón de clases ES6
- **Estado**: Gestión centralizada en la clase ExpenseManager
- **Persistencia**: LocalStorage para datos del navegador
- **Eventos**: Event delegation y manejo centralizado
- **Responsive**: Mobile-first design con breakpoints

### APIs del Navegador Utilizadas
- `localStorage`: Persistencia de datos
- `Intl.NumberFormat`: Formateo de moneda
- `Date`: Manejo de fechas
- `FileReader`: Importación de datos (funcionalidad futura)

## 🌟 Próximas Características

- [ ] Exportar/Importar datos en JSON
- [ ] Categorías de gastos
- [ ] Gráficos y estadísticas
- [ ] Recordatorios por email
- [ ] PWA (Progressive Web App)
- [ ] Modo oscuro automático
- [ ] Backup en la nube

## 🐛 Solución de Problemas

### Los datos no se guardan
- Verifica que el navegador permita localStorage
- Asegúrate de que no estés en modo incógnito

### La página no se ve bien en móvil
- Verifica que el viewport meta tag esté presente
- Comprueba que CSS esté cargando correctamente

### JavaScript no funciona
- Abre las herramientas de desarrollador (F12)
- Revisa la consola por errores
- Asegúrate de que los archivos JS se carguen correctamente

### Problemas específicos de Windows/PowerShell

#### Error: "La ejecución de scripts está deshabilitada"
```powershell
# Solución: Habilitar ejecución de scripts
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

#### Error: "Docker no se reconoce como comando"
```powershell
# Instalar Docker Desktop desde: https://www.docker.com/products/docker-desktop
# Reiniciar PowerShell después de la instalación
# Verificar instalación:
docker --version
```

#### Error: "Python no se reconoce como comando"
```powershell
# Opción 1: Instalar Python desde Microsoft Store
# Opción 2: Descargar desde https://www.python.org/downloads/
# Opción 3: Usar la extensión Python de VS Code
```

#### No puedo abrir la aplicación
```powershell
# Método más simple - doble clic en index.html
# O desde PowerShell:
Invoke-Item index.html
# O:
Start-Process chrome.exe index.html  # Para Chrome específicamente
```

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Para cambios mayores:

1. Fork el proyecto
2. Crea una rama para tu feature
3. Commit tus cambios
4. Push a la rama
5. Abre un Pull Request

## 📧 Contacto

Para preguntas o sugerencias, puedes crear un issue en el repositorio.

---

**¡Disfruta gestionando tus gastos de manera eficiente! 💰✨**