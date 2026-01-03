# 📥 GUÍA DE INSTALACIÓN PASO A PASO

## Índice
1. [Requisitos previos](#requisitos-previos)
2. [Opción A: Instalación Local](#opción-a-instalación-local-recomendada-para-principiantes)
3. [Opción B: Instalación con Docker](#opción-b-instalación-con-docker-recomendada)
4. [Verificación de instalación](#verificación-de-instalación)
5. [Problemas comunes](#problemas-comunes)

---

## Requisitos Previos

### Lo que necesita su computadora:

| Requisito | Mínimo | Recomendado |
|-----------|--------|-------------|
| Sistema Operativo | Windows 10 / macOS 10.14 / Ubuntu 18 | Windows 11 / macOS 12+ / Ubuntu 22 |
| Memoria RAM | 4 GB | 8 GB o más |
| Espacio en disco | 2 GB libres | 5 GB libres |
| Conexión a Internet | Solo para instalación inicial | No requerida después |

### Checklist antes de comenzar:

- [ ] Tengo acceso de administrador a la computadora
- [ ] Tengo al menos 5 GB de espacio libre
- [ ] Tengo el paquete de instalación completo
- [ ] Tengo 30 minutos disponibles sin interrupciones

---

## Opción A: Instalación Local (Recomendada para principiantes)

### WINDOWS

#### Paso 1: Preparar la computadora (5 minutos)

1. Abra la carpeta `install/windows`
2. Haga doble clic en `preparar_sistema.bat`
3. Aparecerá una ventana negra - esto es normal
4. Espere hasta que diga "PREPARACIÓN COMPLETADA"
5. Cierre la ventana

**¿Apareció un error?** → Vea [Problemas comunes](#problemas-comunes)

#### Paso 2: Instalar n8n (Motor de automatizaciones) (10 minutos)

1. Abra la carpeta `install/windows`
2. Haga doble clic en `instalar_n8n.bat`
3. Siga las instrucciones en pantalla
4. Cuando termine, verá: "n8n instalado correctamente"

**Verificación:**
- Abra su navegador
- Escriba: `http://localhost:5678`
- Debe ver la pantalla de bienvenida de n8n

#### Paso 3: Instalar la Aplicación (5 minutos)

1. Abra la carpeta `app/instaladores`
2. Haga doble clic en `CotizacionesFAMAQ_Setup.exe`
3. Siga el asistente de instalación
4. Aparecerá un ícono en su escritorio

#### Paso 4: Configuración Inicial (10 minutos)

1. Abra la aplicación (ícono en el escritorio)
2. Aparecerá el "Asistente de Configuración Inicial"
3. Complete los datos de su empresa:
   - Nombre de la empresa
   - Logotipo (archivo de imagen)
   - Dirección
   - Teléfono
   - Correo electrónico
4. Haga clic en "Guardar y Continuar"

**¡FELICIDADES! Su sistema está instalado.**

---

### MAC

#### Paso 1: Preparar la computadora (5 minutos)

1. Abra la carpeta `install/mac`
2. Haga doble clic en `preparar_sistema.command`
3. Si aparece "No se puede abrir porque es de un desarrollador no identificado":
   - Vaya a Preferencias del Sistema → Seguridad y Privacidad
   - Haga clic en "Abrir de todos modos"
4. Ingrese su contraseña de administrador cuando se solicite
5. Espere hasta que diga "PREPARACIÓN COMPLETADA"

#### Paso 2: Instalar n8n (10 minutos)

1. Abra la carpeta `install/mac`
2. Haga doble clic en `instalar_n8n.command`
3. Ingrese su contraseña si se solicita
4. Espere hasta que termine

**Verificación:**
- Abra Safari o Chrome
- Escriba: `http://localhost:5678`
- Debe ver la pantalla de n8n

#### Paso 3: Instalar la Aplicación (5 minutos)

1. Abra la carpeta `app/instaladores`
2. Arrastre `CotizacionesFAMAQ.app` a su carpeta de Aplicaciones
3. Abra desde Aplicaciones

#### Paso 4: Configuración Inicial

(Igual que en Windows - vea Paso 4 arriba)

---

### LINUX (Ubuntu/Debian)

#### Paso 1: Preparar el sistema

1. Abra una Terminal (Ctrl + Alt + T)
2. Navegue a la carpeta de instalación:
   ```
   cd /ruta/al/paquete/install/linux
   ```
3. Ejecute:
   ```
   chmod +x preparar_sistema.sh
   ./preparar_sistema.sh
   ```
4. Ingrese su contraseña cuando se solicite

#### Paso 2: Instalar n8n

```
chmod +x instalar_n8n.sh
./instalar_n8n.sh
```

#### Paso 3: Instalar la Aplicación

```
chmod +x instalar_app.sh
./instalar_app.sh
```

#### Paso 4: Configuración Inicial

- Abra la aplicación desde el menú de aplicaciones
- Complete el asistente de configuración

---

## Opción B: Instalación con Docker (RECOMENDADA)

Docker permite una instalación más limpia y fácil de mantener.

### ¿Qué es Docker?
Piense en Docker como una "caja" que contiene todo el sistema ya configurado. Solo necesita abrir la caja.

### Paso 1: Instalar Docker (15 minutos)

#### Windows:
1. Descargue Docker Desktop desde: `https://www.docker.com/products/docker-desktop`
2. Ejecute el instalador
3. Reinicie la computadora
4. Abra Docker Desktop (ícono de ballena en la barra de tareas)
5. Espere hasta que diga "Docker is running"

#### Mac:
1. Descargue Docker Desktop desde: `https://www.docker.com/products/docker-desktop`
2. Arrastre a Aplicaciones
3. Abra Docker
4. Espere hasta que el ícono de la ballena esté estable

#### Linux:
```
cd install/linux
chmod +x instalar_docker.sh
./instalar_docker.sh
```

### Paso 2: Iniciar el Sistema (5 minutos)

1. Abra la carpeta `install/docker`
2. **Windows:** Haga doble clic en `iniciar_sistema.bat`
3. **Mac/Linux:** Ejecute `./iniciar_sistema.sh`
4. Espere 2-3 minutos mientras se configura todo

### Paso 3: Verificar que todo funciona

| Servicio | Dirección | Qué debe ver |
|----------|-----------|--------------|
| Aplicación Web | http://localhost:3000 | Pantalla de inicio de sesión |
| n8n | http://localhost:5678 | Panel de automatizaciones |

### Paso 4: Configuración Inicial

1. Abra `http://localhost:3000` en su navegador
2. Complete el asistente de configuración inicial

---

## Verificación de Instalación

### Checklist de verificación:

- [ ] La aplicación abre sin errores
- [ ] Puedo crear un cliente de prueba
- [ ] Puedo crear una cotización de prueba
- [ ] El PDF se genera correctamente
- [ ] n8n está accesible en http://localhost:5678

### Prueba completa (5 minutos):

1. Abra la aplicación
2. Vaya a "Clientes" → "Nuevo Cliente"
3. Ingrese:
   - Nombre: "Cliente de Prueba"
   - Teléfono: "1234567890"
4. Guarde el cliente
5. Vaya a "Cotizaciones" → "Nueva Cotización"
6. Seleccione "Cliente de Prueba"
7. Agregue un producto cualquiera
8. Haga clic en "Generar PDF"
9. Verifique que el PDF se abre correctamente

**Si todo funcionó: ¡Instalación exitosa!**
**Si algo falló: Vea la siguiente sección**

---

## Problemas Comunes

### ❌ "No se puede ejecutar el instalador"

**Causa:** Windows bloquea archivos descargados de internet
**Solución:**
1. Haga clic derecho en el archivo
2. Seleccione "Propiedades"
3. Marque "Desbloquear" en la parte inferior
4. Haga clic en "Aceptar"
5. Intente de nuevo

---

### ❌ "Puerto 5678 ya está en uso"

**Causa:** Otro programa está usando ese puerto
**Solución:**
1. Abra el archivo `config/puertos.json`
2. Cambie `"n8n_puerto": 5678` a `"n8n_puerto": 5679`
3. Reinicie el sistema
4. Ahora use `http://localhost:5679`

---

### ❌ "Docker no inicia"

**Causa:** Virtualización no habilitada
**Solución Windows:**
1. Reinicie la computadora
2. Entre al BIOS (presione F2 o DEL al encender)
3. Busque "Virtualization" o "VT-x"
4. Habilítelo
5. Guarde y reinicie

**Solución Mac:**
- Los Mac modernos no tienen este problema
- Si persiste, reinicie la computadora

---

### ❌ "La aplicación no encuentra n8n"

**Causa:** n8n no está corriendo
**Solución:**
1. **Windows:** Abra `n8n/iniciar_n8n.bat`
2. **Mac/Linux:** Ejecute `./n8n/iniciar_n8n.sh`
3. Espere 30 segundos
4. Intente de nuevo

---

### ❌ "Error al generar PDF"

**Causa:** Falta la carpeta de salida
**Solución:**
1. Verifique que existe la carpeta `output/cotizaciones`
2. Si no existe, créela manualmente
3. Intente de nuevo

---

### ¿Problema no listado aquí?

1. Revise `docs/06_PROBLEMAS_COMUNES.md` para más soluciones
2. Busque en la carpeta `logs/` el archivo más reciente
3. El archivo de log contiene información técnica que puede compartir con soporte

---

## Siguiente Paso

Una vez instalado, lea el **Manual Operativo**:
`docs/02_MANUAL_OPERATIVO.md`
