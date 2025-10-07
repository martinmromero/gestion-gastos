# 🚀 Instrucciones para desplegar en Render.com

Sigue estos pasos para desplegar tu aplicación en Render.com

## 📁 Archivos necesarios para el despliegue

Ya tienes todos los archivos preparados:
- ✅ `server.js` - Servidor Node.js con soporte para DATABASE_URL
- ✅ `package.json` - Dependencias y scripts
- ✅ `database-setup.sql` - Script para inicializar la base de datos
- ✅ `.env.example` - Variables de entorno de ejemplo

## 🔧 Paso a paso

### 1. Subir código a GitHub

```bash
# En la carpeta del proyecto
cd c:\Users\Public\gestion-gastos

# Inicializar Git si no está
git init

# Agregar todos los archivos
git add .

# Hacer commit
git commit -m "Deploy to Render - Full stack app with PostgreSQL"

# Agregar tu repositorio de GitHub
git remote add origin https://github.com/TU-USUARIO/gestion-gastos.git

# Subir código
git push -u origin main
```

### 2. Crear base de datos PostgreSQL en Render

1. Ve a https://dashboard.render.com
2. Clic en **"New +"** → **"PostgreSQL"**
3. Configuración:
   - **Name**: `gestion-gastos-db`
   - **Database Name**: `gastos`
   - **User**: `gastos_user` 
   - **Plan**: Free
4. Clic **"Create Database"**
5. **GUARDA** la "Internal Database URL" (la necesitarás)

### 3. Configurar la base de datos

1. En tu base de datos Render, ve a **"Connect"**
2. Usa la conexión externa para ejecutar:

```sql
-- Copia y pega el contenido completo de database-setup.sql
-- O conéctate y ejecuta el archivo
```

### 4. Crear Web Service

1. En Render Dashboard: **"New +"** → **"Web Service"**
2. Conecta tu repositorio GitHub
3. Configuración:
   - **Name**: `gestion-gastos`
   - **Environment**: `Node`
   - **Build Command**: `npm install`
   - **Start Command**: `npm start`
   - **Plan**: Free

### 5. Variables de entorno

En la sección **Environment Variables**, agrega:

```
NODE_ENV=production
DATABASE_URL=[Pega aquí tu Internal Database URL]
```

### 6. Deploy!

Clic en **"Create Web Service"** y espera el despliegue.

## 🔗 URLs importantes

- Tu app: `https://gestion-gastos-[random].onrender.com`
- Health check: `https://tu-app.onrender.com/health`
- API: `https://tu-app.onrender.com/api/expenses`

## ✅ Verificación

1. ✅ La aplicación carga sin errores
2. ✅ Puedes agregar gastos
3. ✅ Los gastos aparecen después de refrescar
4. ✅ Puedes marcar como pagado/pendiente
5. ✅ Puedes eliminar gastos
6. ✅ Las estadísticas se actualizan

## 🎉 ¡Listo!

Tu aplicación está ahora en la nube con base de datos real y persistente.

**Ventajas de esta implementación:**
- 🗄️ Base de datos PostgreSQL real
- 🔄 Datos persisten entre sesiones
- 🌐 Accesible desde cualquier dispositivo
- 📱 Totalmente funcional en móviles
- 🆓 Plan gratuito disponible