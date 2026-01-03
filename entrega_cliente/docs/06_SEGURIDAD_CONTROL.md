# 🔒 SEGURIDAD Y CONTROL OPERATIVO

## Índice

1. [Principios de Seguridad Simple](#principios-de-seguridad-simple)
2. [Backups: Respaldo de Datos](#backups-respaldo-de-datos)
3. [Control de Accesos](#control-de-accesos)
4. [Buenas Prácticas Operativas](#buenas-prácticas-operativas)
5. [Qué Hacer en Caso de Problemas](#qué-hacer-en-caso-de-problemas)
6. [Mantenimiento Preventivo](#mantenimiento-preventivo)

---

## Principios de Seguridad Simple

### Filosofía: Seguridad sin complicaciones

Este sistema está diseñado para empresas pequeñas y medianas que necesitan seguridad práctica, no sistemas corporativos complejos.

```
┌─────────────────────────────────────────────────────────────────┐
│                   REGLAS DE ORO DE SEGURIDAD                    │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   1. RESPALDAR: Copie sus datos regularmente                    │
│                                                                  │
│   2. PROTEGER: Use contraseñas en cada cuenta                   │
│                                                                  │
│   3. LIMITAR: Cada persona solo accede a lo que necesita        │
│                                                                  │
│   4. VERIFICAR: Revise los cambios importantes                  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Sus datos están seguros porque:

- ✅ **Todo es local**: Sus datos no viajan por Internet
- ✅ **Usted tiene el control**: Nadie más puede acceder
- ✅ **Formato estándar**: Puede abrir sus datos sin el sistema
- ✅ **Sin dependencias**: Funciona sin servicios externos

---

## Backups: Respaldo de Datos

### ¿Qué carpetas respaldar?

**Carpetas CRÍTICAS (respaldar siempre):**

```
📁 data/                  ← Base de datos de clientes y cotizaciones
📁 config/                ← Configuración de su empresa
📁 rules/                 ← Precios y promociones
📁 output/cotizaciones/   ← PDFs generados
```

**Carpetas IMPORTANTES (respaldar ocasionalmente):**

```
📁 templates/             ← Plantillas personalizadas
📁 n8n/data/              ← Flujos de automatización
```

**Carpetas que NO necesitan respaldo:**

```
📁 app/                   ← Se reinstala del paquete original
📁 install/               ← Archivos de instalación
📁 logs/                  ← Solo para diagnóstico
```

### Método 1: Backup manual (más simple)

**Frecuencia recomendada:** Diario o después de cambios importantes

**Pasos:**

1. Cierre la aplicación
2. Abra la carpeta del sistema
3. Copie las carpetas críticas a:
   - USB externo
   - Disco duro externo
   - Otra computadora
   - Servicio de nube (Google Drive, Dropbox, OneDrive)

**Estructura de backup recomendada:**

```
📁 Backups_Cotizaciones/
   ├── 📁 2024-01-15/
   │   ├── data/
   │   ├── config/
   │   └── rules/
   ├── 📁 2024-01-16/
   │   ├── data/
   │   ├── config/
   │   └── rules/
   └── 📁 2024-01-17/
       └── ...
```

### Método 2: Script automático (Windows)

Use el script incluido para automatizar:

1. Haga doble clic en `install/scripts/backup_diario.bat`
2. Se creará una copia en `backups/` con la fecha actual

**Programar backup automático:**

1. Abra "Programador de tareas" de Windows
2. Cree nueva tarea básica
3. Nombre: "Backup Cotizaciones"
4. Trigger: Diariamente a las 20:00 (o la hora que prefiera)
5. Acción: Iniciar programa → `backup_diario.bat`
6. Finalizar

### Método 3: Backup automático con n8n

Si n8n está activo, puede configurar backup automático:

1. En n8n, importe el flujo `n8n/flujos/backup_automatico.json`
2. Configure la hora de ejecución
3. Configure el destino (carpeta local o nube)
4. Active el flujo

### ¿Cuántos backups mantener?

| Tipo | Cantidad | Retención |
|------|----------|-----------|
| Diarios | 7 | Última semana |
| Semanales | 4 | Último mes |
| Mensuales | 3 | Últimos 3 meses |

**Total:** ~14 backups es suficiente para la mayoría de casos

### Restaurar un backup

**Si necesita recuperar datos:**

1. Cierre la aplicación
2. Renombre la carpeta actual (ej: `data` → `data_antiguo`)
3. Copie la carpeta del backup a su ubicación original
4. Abra la aplicación
5. Verifique que los datos están correctos
6. Si todo está bien, puede eliminar `data_antiguo`

---

## Control de Accesos

### Niveles de acceso del sistema

| Rol | Qué puede hacer | Qué NO puede hacer |
|-----|-----------------|-------------------|
| **Administrador** | Todo | - |
| **Supervisor** | Ver reportes, aprobar descuentos | Cambiar configuración |
| **Vendedor** | Crear cotizaciones, ver clientes | Ver reportes, cambiar precios |
| **Visualizador** | Solo ver información | Crear o modificar datos |

### Crear usuarios

1. Vaya a **Configuración** → **Usuarios**
2. Haga clic en **"+ Nuevo Usuario"**
3. Complete:

| Campo | Descripción |
|-------|-------------|
| Nombre | Nombre completo del usuario |
| Usuario | Nombre para iniciar sesión (sin espacios) |
| Contraseña | Mínimo 8 caracteres |
| Rol | Seleccione de la lista |
| Activo | Sí/No |

4. Guarde

### Políticas de contraseñas recomendadas

**Contraseñas seguras pero fáciles de recordar:**

- Mínimo 8 caracteres
- Combinar palabras con números
- Evitar información personal obvia

**Ejemplos buenos:**
- `Tractor2024Rojo`
- `Cosecha#Feliz99`
- `Campo.Verde.123`

**Ejemplos malos:**
- `123456` (muy simple)
- `juan1985` (información personal)
- `password` (muy común)

### Desactivar un usuario

Cuando un empleado deja la empresa:

1. **Inmediatamente:** Vaya a Configuración → Usuarios
2. Busque el usuario
3. Cambie "Activo" a "No"
4. El usuario ya no podrá ingresar

**No elimine usuarios**, solo desactívelos. Así mantiene el historial de quién hizo cada acción.

### Registro de actividad

El sistema guarda automáticamente:
- Quién inició sesión y cuándo
- Quién creó cada cotización
- Quién modificó precios
- Cambios en configuración

**Ver el registro:**
- Configuración → Auditoría → Ver registro

---

## Buenas Prácticas Operativas

### Para evitar errores humanos

#### ✅ Antes de hacer cambios importantes

```
┌─────────────────────────────────────────────────────────────────┐
│              CHECKLIST ANTES DE CAMBIOS                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   □ ¿Hice backup de los datos actuales?                         │
│   □ ¿Entiendo qué va a cambiar?                                 │
│   □ ¿Sé cómo revertir si algo sale mal?                        │
│   □ ¿Es un buen momento? (no viernes a las 6pm)                │
│   □ ¿Alguien más sabe lo que voy a hacer?                       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

#### ✅ Al modificar precios

1. Exporte la lista de precios actual (como respaldo)
2. Haga los cambios
3. Revise una cotización de prueba
4. Verifique que los totales son correctos
5. Si hay error, restaure el respaldo

#### ✅ Al crear promociones

1. Defina claramente: qué productos, qué descuento, hasta cuándo
2. Cree la promoción como "Inactiva" primero
3. Revise todos los campos
4. Pruebe con una cotización de ejemplo
5. Active cuando esté seguro

#### ✅ Al editar archivos JSON

1. **SIEMPRE** haga una copia antes de editar
2. Use un editor de texto simple (Bloc de notas, Notepad++)
3. No use Word ni procesadores de texto
4. Guarde con la misma extensión (.json)
5. Si el sistema no arranca, restaure la copia

### Errores comunes y cómo evitarlos

| Error | Cómo evitarlo |
|-------|---------------|
| Borrar un cliente con cotizaciones | El sistema pide confirmación - léala |
| Precio incorrecto en producción | Siempre pruebe con cotización de ejemplo |
| Perder datos por no respaldar | Configure backup automático |
| Olvidar desactivar promoción vencida | Use fechas de fin automáticas |
| Editar JSON y romper el formato | Use validador JSON online antes de guardar |

### Validar archivos JSON

Antes de guardar un archivo JSON editado:

1. Copie el contenido
2. Vaya a: https://jsonlint.com/
3. Pegue el contenido
4. Haga clic en "Validate JSON"
5. Si dice "Valid JSON", está correcto
6. Si hay error, le indicará la línea

---

## Qué Hacer en Caso de Problemas

### Problema: La aplicación no abre

**Pasos a seguir:**

1. Reinicie la computadora
2. Intente abrir de nuevo
3. Si no funciona:
   - Verifique que n8n está corriendo (http://localhost:5678)
   - Revise la carpeta `logs/` para el error más reciente
   - Restaure la configuración desde backup

### Problema: Los datos desaparecieron

**Pasos a seguir:**

1. NO ENTRE EN PÁNICO
2. Verifique que está abriendo la aplicación correcta
3. Revise si hay un backup reciente en `backups/`
4. Restaure el backup más reciente
5. Verifique cuántos datos se perdieron

### Problema: Una cotización tiene precios incorrectos

**Pasos a seguir:**

1. No envíe esa cotización al cliente
2. Verifique los precios en `rules/precios_base.json`
3. Verifique las promociones activas
4. Corrija el error
5. Cree una nueva cotización

### Problema: No puedo iniciar sesión

**Pasos a seguir:**

1. Verifique que está escribiendo bien usuario y contraseña
2. Pruebe con mayúsculas/minúsculas
3. Si olvidó la contraseña, pida a un administrador que la resetee
4. Si usted es el único administrador:
   - Abra `data/usuarios.db` con un editor SQLite
   - O reinstale el sistema y restaure datos

### Problema: El PDF no se genera

**Pasos a seguir:**

1. Verifique que existe la carpeta `output/cotizaciones`
2. Verifique permisos de escritura en esa carpeta
3. Revise `logs/` para errores específicos
4. Reinicie la aplicación

### Contacto de emergencia

Si ninguna solución funciona:

1. Documente el error (captura de pantalla)
2. Copie el archivo de log más reciente
3. Anote qué estaba haciendo cuando ocurrió
4. Contacte a su proveedor con esta información

---

## Mantenimiento Preventivo

### Tareas diarias (2 minutos)

- [ ] Verificar que el backup del día anterior existe
- [ ] Revisar si hay cotizaciones pendientes de envío

### Tareas semanales (15 minutos)

- [ ] Revisar promociones próximas a vencer
- [ ] Limpiar cotizaciones en borrador muy antiguas
- [ ] Verificar espacio en disco disponible
- [ ] Revisar registro de actividad por anomalías

### Tareas mensuales (30 minutos)

- [ ] Revisar y actualizar lista de precios si es necesario
- [ ] Verificar que todos los usuarios activos son correctos
- [ ] Eliminar backups antiguos (mantener últimos 3 meses)
- [ ] Actualizar la aplicación si hay nueva versión
- [ ] Revisar reportes de ventas

### Tareas trimestrales (1 hora)

- [ ] Revisar configuración general del sistema
- [ ] Actualizar información de la empresa si cambió
- [ ] Capacitar nuevos usuarios si los hay
- [ ] Probar restauración de backup (simulacro)
- [ ] Revisar y limpiar carpeta de logs

### Calendario de mantenimiento

| Tarea | Lun | Mar | Mié | Jue | Vie | Sáb | Dom |
|-------|-----|-----|-----|-----|-----|-----|-----|
| Verificar backup | ✓ | ✓ | ✓ | ✓ | ✓ | | |
| Revisión semanal | | | | | ✓ | | |
| Revisión mensual | | | | | | | Día 1 |

---

## Lista de verificación de seguridad

### Verificación inicial (al instalar)

- [ ] Contraseña de administrador cambiada del valor por defecto
- [ ] Backup configurado
- [ ] Usuarios creados con roles apropiados
- [ ] Carpetas de respaldo en ubicación segura

### Verificación periódica (mensual)

- [ ] Backups se están ejecutando correctamente
- [ ] No hay usuarios que deberían estar desactivados
- [ ] Espacio en disco suficiente
- [ ] Logs no muestran errores repetitivos

---

## Siguiente documento

Continúe con: **Checklist de Entrega al Cliente**
`docs/07_CHECKLIST_ENTREGA.md`
