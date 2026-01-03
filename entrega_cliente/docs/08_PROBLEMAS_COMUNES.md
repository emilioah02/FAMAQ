# 🔧 PROBLEMAS COMUNES Y SOLUCIONES

## Índice

1. [Problemas de Instalación](#problemas-de-instalación)
2. [Problemas de la Aplicación](#problemas-de-la-aplicación)
3. [Problemas con Cotizaciones](#problemas-con-cotizaciones)
4. [Problemas con PDFs](#problemas-con-pdfs)
5. [Problemas con n8n](#problemas-con-n8n)
6. [Problemas de Datos](#problemas-de-datos)
7. [Errores de Configuración](#errores-de-configuración)

---

## Problemas de Instalación

### ❌ "No se puede ejecutar el archivo"

**Síntoma:** Windows bloquea la ejecución del instalador o script.

**Solución:**
1. Haga clic derecho en el archivo
2. Seleccione "Propiedades"
3. En la parte inferior, marque "Desbloquear"
4. Haga clic en "Aplicar" y luego "Aceptar"
5. Intente ejecutar de nuevo

---

### ❌ "Node.js no encontrado"

**Síntoma:** Al instalar n8n aparece error de Node.js.

**Solución:**
1. Descargue Node.js desde: https://nodejs.org
2. Elija la versión "LTS" (recomendada)
3. Instale con las opciones por defecto
4. Reinicie la computadora
5. Intente de nuevo

---

### ❌ "Puerto ya está en uso"

**Síntoma:** El sistema no inicia porque el puerto está ocupado.

**Solución:**
1. Abra `config/puertos.json`
2. Cambie el puerto en conflicto:
   ```json
   "n8n": {
     "puerto": 5679
   }
   ```
3. Guarde el archivo
4. Reinicie el sistema
5. Acceda con el nuevo puerto (ej: http://localhost:5679)

---

### ❌ "Docker no inicia"

**Síntoma:** Docker Desktop no arranca o muestra error.

**Solución Windows:**
1. Verifique que tiene Windows 10/11 Pro o Enterprise
2. Active Hyper-V:
   - Panel de control → Programas → Activar características de Windows
   - Marque "Hyper-V"
   - Reinicie
3. Si usa Windows Home, instale WSL2:
   - Abra PowerShell como administrador
   - Ejecute: `wsl --install`
   - Reinicie
4. Vuelva a instalar Docker Desktop

---

## Problemas de la Aplicación

### ❌ "La aplicación no abre"

**Síntomas:** Nada sucede al hacer clic, o se abre y cierra inmediatamente.

**Soluciones por orden:**

1. **Reinicie la computadora** y pruebe de nuevo

2. **Verifique que no hay otra instancia abierta:**
   - Abra el Administrador de tareas (Ctrl + Shift + Esc)
   - Busque el proceso de la aplicación
   - Si existe, haga clic derecho → "Finalizar tarea"
   - Intente abrir de nuevo

3. **Verifique los archivos de configuración:**
   - Revise que existe `config/sistema.json`
   - Si no existe, copie desde `install/ejemplos/`

4. **Revise el archivo de log:**
   - Abra `logs/app.log`
   - Busque el último error

---

### ❌ "Pantalla en blanco al abrir"

**Síntoma:** La aplicación abre pero muestra pantalla blanca.

**Solución:**
1. Espere 10-15 segundos (puede estar cargando)
2. Si persiste, cierre y vuelva a abrir
3. Verifique que n8n está corriendo
4. Revise `logs/app.log` para errores específicos

---

### ❌ "La aplicación está muy lenta"

**Síntoma:** Las acciones tardan mucho en responder.

**Soluciones:**
1. Cierre otros programas para liberar memoria
2. Verifique espacio en disco (necesita al menos 1 GB libre)
3. Si tiene muchos datos, archive cotizaciones antiguas:
   - Configuración → Datos → Archivar

---

## Problemas con Cotizaciones

### ❌ "No puedo crear una cotización"

**Síntoma:** El botón "Nueva Cotización" no funciona o da error.

**Verificaciones:**
1. ¿Hay al menos un cliente creado?
2. ¿Hay productos en el catálogo?
3. ¿Su usuario tiene permisos de vendedor o administrador?

**Solución:**
- Cree un cliente primero si no existe ninguno
- Verifique `rules/precios_base.json` tiene productos

---

### ❌ "Los precios están incorrectos"

**Síntoma:** La cotización muestra precios diferentes a los esperados.

**Verificaciones en orden:**

1. **Revise el precio base:**
   - Abra `rules/precios_base.json`
   - Busque el producto por código
   - Verifique el campo "precio"

2. **Revise descuentos automáticos:**
   - ¿El cliente tiene descuento por tipo? (`rules/descuentos_cliente.json`)
   - ¿Aplica descuento por volumen? (`rules/descuentos_volumen.json`)

3. **Revise promociones activas:**
   - ¿Hay alguna promoción aplicando? (`rules/promociones_activas.json`)
   - Desactive temporalmente para probar

---

### ❌ "El descuento no se aplica"

**Síntoma:** Una promoción o descuento no aparece en la cotización.

**Verificaciones:**
1. La promoción está activa (`"activa": true`)
2. La fecha actual está dentro del rango de validez
3. El cliente cumple las condiciones (tipo, monto mínimo)
4. El producto está incluido en la promoción

---

### ❌ "No puedo editar una cotización"

**Síntoma:** La cotización está bloqueada.

**Causa:** Las cotizaciones enviadas no se pueden editar.

**Solución:**
- Duplique la cotización y modifique la copia
- O cambie el estado a "Borrador" (si tiene permisos de admin)

---

## Problemas con PDFs

### ❌ "El PDF no se genera"

**Síntoma:** Error al hacer clic en "Generar PDF" o no sucede nada.

**Soluciones:**

1. **Verifique la carpeta de salida:**
   - Debe existir `output/cotizaciones/`
   - Si no existe, créela manualmente

2. **Verifique permisos:**
   - Haga clic derecho en la carpeta `output`
   - Propiedades → Seguridad
   - Verifique que tiene permiso de escritura

3. **Verifique espacio en disco:**
   - Necesita al menos 100 MB libres

---

### ❌ "El PDF no muestra el logo"

**Síntoma:** El PDF se genera pero sin logo.

**Solución:**
1. Verifique que existe `config/assets/logo.png`
2. El archivo debe ser PNG o JPG
3. Tamaño recomendado: 500x500 píxeles
4. Regenere el PDF

---

### ❌ "El PDF tiene caracteres extraños"

**Síntoma:** Aparecen símbolos raros en lugar de acentos.

**Causa:** Problema de codificación de caracteres.

**Solución:**
1. Verifique que los archivos de texto usan UTF-8
2. Al editar JSON o textos, guarde como UTF-8
3. Regenere el PDF

---

## Problemas con n8n

### ❌ "n8n no está accesible"

**Síntoma:** No puede abrir http://localhost:5678

**Soluciones:**

1. **Verifique que n8n está corriendo:**
   - Ejecute `install/windows/iniciar_sistema.bat`
   - Espere 30 segundos
   - Intente de nuevo

2. **Verifique el puerto:**
   - Otro programa puede estar usando el puerto 5678
   - Cambie el puerto en `config/puertos.json`

3. **Reinicie n8n:**
   - Cierre todas las ventanas de comando
   - Ejecute el script de inicio de nuevo

---

### ❌ "Los correos no se envían"

**Síntoma:** La cotización se genera pero no llega el correo.

**Verificaciones:**

1. **¿Está configurado el correo?**
   - Revise `config/conexiones.json`
   - Debe tener los datos SMTP completos

2. **¿Las credenciales son correctas?**
   - Para Gmail, use "Contraseña de aplicación", no su contraseña normal
   - Verifique usuario y contraseña

3. **Revise el flujo en n8n:**
   - Abra http://localhost:5678
   - Busque el flujo de envío de correo
   - Verifique que no hay errores (ícono rojo)

4. **Revise carpeta de spam:**
   - El correo puede estar llegando a spam del destinatario

---

### ❌ "Los flujos de n8n no funcionan"

**Síntoma:** Las automatizaciones no se ejecutan.

**Solución:**
1. Abra n8n (http://localhost:5678)
2. Verifique que los flujos están "Activos" (switch verde)
3. Haga clic en "Execute Workflow" para probar manualmente
4. Revise los errores en rojo si aparecen

---

## Problemas de Datos

### ❌ "Perdí mis datos"

**Síntoma:** Los clientes o cotizaciones desaparecieron.

**Soluciones:**

1. **Verifique que abrió la aplicación correcta:**
   - Puede haber múltiples instalaciones

2. **Restaure desde backup:**
   - Abra la carpeta `backups/`
   - Busque el backup más reciente
   - Copie las carpetas `data`, `config`, `rules` de vuelta

3. **Si no hay backup:**
   - Revise si existe `data/cotizaciones.db`
   - Si existe pero está vacío, los datos se perdieron
   - Si no existe, la aplicación buscó en ubicación incorrecta

---

### ❌ "No puedo importar datos"

**Síntoma:** Error al importar archivo de exportación.

**Verificaciones:**
1. El archivo tiene formato correcto (.json o .zip)
2. No está corrupto (intente abrirlo con bloc de notas)
3. Fue exportado de la misma versión del sistema

---

## Errores de Configuración

### ❌ "Error al leer archivo JSON"

**Síntoma:** La aplicación muestra error de configuración.

**Causa:** El archivo JSON tiene formato incorrecto.

**Solución:**
1. Abra el archivo mencionado en el error
2. Copie el contenido
3. Vaya a: https://jsonlint.com/
4. Pegue y haga clic en "Validate JSON"
5. Corrija el error indicado
6. Guarde el archivo

**Errores comunes en JSON:**
- Falta una coma entre elementos
- Falta cerrar una llave `}` o corchete `]`
- Texto sin comillas
- Coma de más al final de una lista

---

### ❌ "Configuración no se guarda"

**Síntoma:** Los cambios en configuración no persisten.

**Verificaciones:**
1. ¿Tiene permisos de escritura en la carpeta?
2. ¿El archivo no es de solo lectura?
3. ¿Hay espacio en disco?

**Solución:**
- Haga clic derecho en la carpeta `config`
- Propiedades → Seguridad
- Verifique que tiene "Control total"

---

## Contacto de Soporte

Si ninguna solución funciona:

1. **Documente el problema:**
   - Captura de pantalla del error
   - Descripción de qué estaba haciendo
   - Copia del archivo `logs/app.log` más reciente

2. **Información a incluir:**
   - Versión del sistema operativo
   - Versión de la aplicación
   - Pasos para reproducir el problema

3. **Contacte a:**
   - Email de soporte (si aplica)
   - O consulte la documentación adicional

---

## Prevención de Problemas

### Mejores prácticas

1. **Haga backups regularmente**
   - Diario si usa el sistema activamente
   - Semanal como mínimo

2. **No modifique archivos mientras la app está abierta**
   - Cierre primero, edite, luego abra

3. **Actualice gradualmente**
   - Pruebe cambios en pocos datos primero
   - Tenga backup antes de cambios grandes

4. **Documente sus cambios**
   - Anote qué modificó y cuándo
   - Facilita revertir si hay problemas
