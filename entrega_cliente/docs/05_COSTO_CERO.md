# 💰 ESTRATEGIA COSTO CERO

## Índice

1. [Filosofía de Costo Cero](#filosofía-de-costo-cero)
2. [Operar sin Firebase](#operar-sin-firebase)
3. [Operar sin Notion](#operar-sin-notion)
4. [Operar sin Correo Externo](#operar-sin-correo-externo)
5. [Modo 100% Offline](#modo-100-offline)
6. [Comparativa de Modos](#comparativa-de-modos)
7. [Guía de Decisión](#guía-de-decisión)

---

## Filosofía de Costo Cero

### El problema de los costos recurrentes

```
┌─────────────────────────────────────────────────────────────────┐
│             COSTOS TÍPICOS DE SOFTWARE EN LA NUBE               │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   Firebase/Supabase         $25 - $100/mes                      │
│   Servidor de correo        $10 - $50/mes                       │
│   Almacenamiento cloud      $10 - $30/mes                       │
│   APIs de IA                $20 - $200/mes                      │
│   Herramientas de gestión   $10 - $30/mes                       │
│   ─────────────────────────────────────────                     │
│   TOTAL MENSUAL:            $75 - $410/mes                      │
│   TOTAL ANUAL:              $900 - $4,920/año                   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Nuestra solución

```
┌─────────────────────────────────────────────────────────────────┐
│                   SISTEMA LOCAL-FIRST                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   Base de datos local       $0                                  │
│   Automatizaciones n8n      $0 (self-hosted)                    │
│   Almacenamiento local      $0 (su disco)                       │
│   IA local (GPT4All)        $0                                  │
│   ─────────────────────────────────────────                     │
│   TOTAL MENSUAL:            $0                                  │
│   TOTAL ANUAL:              $0                                  │
│                                                                  │
│   Único costo: Su computadora (que ya tiene)                    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Operar sin Firebase

### ¿Qué es Firebase?

Firebase es un servicio de Google que proporciona base de datos en la nube, autenticación de usuarios y sincronización en tiempo real. Tiene costo mensual.

### Alternativa local: SQLite

El sistema incluye una base de datos local que:
- ✅ Funciona sin Internet
- ✅ No tiene costo
- ✅ Sus datos quedan en su computadora
- ✅ Es rápida y confiable

### Cómo activar modo local (sin Firebase)

1. Abra `config/conexiones.json`
2. Cambie la configuración:

```json
{
  "base_datos": {
    "tipo": "local",
    "archivo": "data/cotizaciones.db",
    "firebase": {
      "habilitado": false
    }
  }
}
```

3. Reinicie la aplicación

### Comparativa Firebase vs Local

| Característica | Firebase | Local |
|----------------|----------|-------|
| Costo mensual | $25-100 | $0 |
| Requiere Internet | Sí | No |
| Sincronización múltiples dispositivos | Sí | No* |
| Velocidad | Depende de Internet | Muy rápida |
| Privacidad de datos | En servidores Google | En su computadora |
| Backup automático | Sí | Manual |

*Puede sincronizar manualmente copiando archivos

### ¿Qué se pierde sin Firebase?

| Función | Sin Firebase | Alternativa |
|---------|--------------|-------------|
| Sync en tiempo real | ❌ No disponible | Exportar/importar manual |
| Acceso desde cualquier lugar | ❌ No disponible | VPN o acceso remoto |
| Múltiples usuarios simultáneos | ⚠️ Limitado | Un usuario a la vez |
| Backup automático en nube | ❌ No disponible | Backup local |

### Migrar datos de Firebase a Local

Si ya tiene datos en Firebase y desea migrar:

1. Abra la aplicación con Firebase activo
2. Vaya a **Configuración** → **Datos** → **Exportar todo**
3. Guarde el archivo de exportación
4. Cambie a modo local (pasos anteriores)
5. Vaya a **Configuración** → **Datos** → **Importar**
6. Seleccione el archivo exportado

---

## Operar sin Notion

### ¿Qué es Notion?

Notion es una herramienta de gestión de documentos y bases de datos. Algunos sistemas la usan para gestionar catálogos o inventarios. Tiene costo en planes empresariales.

### Alternativa: Archivos JSON locales

El catálogo de productos y configuraciones se gestionan con archivos JSON editables:

```
📁 rules/
   ├── catalogo_productos.json    ← Su catálogo completo
   ├── categorias.json            ← Categorías de productos
   └── inventario.json            ← Stock (opcional)
```

### Cómo gestionar el catálogo sin Notion

**Agregar un producto:**

1. Abra `rules/catalogo_productos.json`
2. Agregue un nuevo elemento:

```json
{
  "productos": [
    {
      "codigo": "TRAC-001",
      "nombre": "Tractor Modelo X",
      "categoria": "maquinaria",
      "precio": 25000000,
      "unidad": "unidad",
      "descripcion": "Tractor de 80 HP",
      "activo": true
    }
  ]
}
```

3. Guarde el archivo
4. El producto aparece inmediatamente en la app

**Desde la aplicación (más fácil):**

1. Vaya a **Productos** → **+ Nuevo Producto**
2. Complete los campos
3. Guarde

### Comparativa Notion vs Local

| Característica | Notion | Local |
|----------------|--------|-------|
| Costo | $8-15/usuario/mes | $0 |
| Interfaz visual | Muy buena | Básica |
| Curva de aprendizaje | Media | Baja |
| Dependencia de Internet | Sí | No |
| Control de datos | En servidores Notion | Total |

### ¿Qué se pierde sin Notion?

| Función | Sin Notion | Alternativa |
|---------|------------|-------------|
| Edición visual de tablas | ❌ | Editar JSON o usar la app |
| Colaboración en tiempo real | ❌ | Un editor a la vez |
| Historial de cambios | ❌ | Backups manuales |
| Vistas personalizadas | ❌ | Filtros en la app |

---

## Operar sin Correo Externo

### Servicios de correo típicos

- Gmail/Google Workspace ($6-18/usuario/mes)
- Microsoft 365 ($6-22/usuario/mes)
- SendGrid, Mailgun ($15-50/mes)

### Alternativas de costo cero

#### Opción 1: Usar Gmail personal (gratis)

Configure n8n para enviar desde su Gmail personal:

1. Active "Acceso de apps menos seguras" en Gmail, o mejor:
2. Cree una "Contraseña de aplicación":
   - Vaya a su cuenta Google → Seguridad
   - Active verificación en 2 pasos
   - Cree contraseña de aplicación para "Correo"
   - Use esa contraseña en n8n

**Limitación:** 500 correos/día

#### Opción 2: Sin correo automático

Genere PDFs y envíe manualmente:

1. Desactive envío automático en n8n
2. Al crear cotización, haga clic en **"Descargar PDF"**
3. Adjunte manualmente a su correo o WhatsApp

**Configuración:**
```json
{
  "correo": {
    "envio_automatico": false,
    "guardar_pdf_local": true,
    "carpeta_pdfs": "output/cotizaciones"
  }
}
```

#### Opción 3: WhatsApp directo

1. Genere el PDF
2. Haga clic en **"Compartir por WhatsApp"**
3. Se abre WhatsApp con el PDF adjunto

**Ventajas:**
- Sin costo
- El cliente lo recibe inmediatamente
- Confirmación de lectura
- Puede iniciar conversación

### Comparativa de opciones de envío

| Método | Costo | Automatización | Profesionalismo |
|--------|-------|----------------|-----------------|
| Servicio de email | $15-50/mes | Total | Alto |
| Gmail personal | $0 | Parcial | Medio |
| Manual + WhatsApp | $0 | Ninguna | Medio |
| Solo PDF local | $0 | Ninguna | Básico |

---

## Modo 100% Offline

### ¿Cuándo usar modo offline?

- Zonas rurales sin Internet confiable
- Visitas a campo
- Ahorro total de costos
- Máxima privacidad de datos

### Activar modo offline completo

Edite `config/sistema.json`:

```json
{
  "modo_operacion": "offline",
  "sincronizacion": {
    "habilitada": false
  },
  "ia": {
    "tipo": "local",
    "modelo": "gpt4all"
  },
  "correo": {
    "envio_automatico": false
  }
}
```

### Qué funciona offline

| Función | Estado | Notas |
|---------|--------|-------|
| ✅ Crear clientes | Funciona | Guardado local |
| ✅ Crear cotizaciones | Funciona | Guardado local |
| ✅ Ver catálogo | Funciona | Desde archivos locales |
| ✅ Aplicar promociones | Funciona | Desde rules/*.json |
| ✅ Generar PDF | Funciona | Se guarda en output/ |
| ✅ IA local | Funciona | Con GPT4All instalado |
| ✅ Ver historial | Funciona | Base de datos local |
| ✅ Reportes básicos | Funciona | Datos locales |
| ❌ Enviar correos | No funciona | Requiere Internet |
| ❌ Sincronizar dispositivos | No funciona | Requiere Internet |
| ❌ Actualizaciones automáticas | No funciona | Requiere Internet |

### Flujo de trabajo offline

```
┌─────────────────────────────────────────────────────────────────┐
│                    FLUJO DE TRABAJO OFFLINE                     │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   EN TERRENO (sin Internet)                                     │
│   ─────────────────────────                                     │
│   1. Abra la app en su dispositivo                              │
│   2. Cree/busque el cliente                                     │
│   3. Cree la cotización                                         │
│   4. Genere el PDF                                              │
│   5. Muestre el PDF al cliente en pantalla                      │
│   6. Guarde como "Pendiente de envío"                           │
│                                                                  │
│   DE VUELTA EN OFICINA (con Internet)                           │
│   ───────────────────────────────────                           │
│   7. Revise cotizaciones pendientes                             │
│   8. Envíe por correo o WhatsApp                                │
│   9. Actualice estados                                          │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Sincronización manual entre dispositivos

Si usa múltiples computadoras sin conexión:

1. **Exportar datos:**
   - Aplicación → Configuración → Datos → Exportar
   - Se crea archivo `export_FECHA.zip`

2. **Transferir:**
   - Copie a USB, disco externo, o similar

3. **Importar en otro dispositivo:**
   - Aplicación → Configuración → Datos → Importar
   - Seleccione el archivo

4. **Resolución de conflictos:**
   - Si hay datos duplicados, el sistema preguntará
   - Elija: "Mantener local", "Usar importado", o "Combinar"

---

## Comparativa de Modos

### Tabla resumen

| Modo | Costo mensual | Internet | Funcionalidad |
|------|---------------|----------|---------------|
| **Completo (cloud)** | $75-200 | Requerido siempre | 100% |
| **Híbrido** | $0-25 | Ocasional | 90% |
| **Local con n8n** | $0 | Ocasional | 85% |
| **100% Offline** | $0 | Nunca | 75% |

### Funcionalidades por modo

| Función | Cloud | Híbrido | Local+n8n | Offline |
|---------|-------|---------|-----------|---------|
| Cotizaciones | ✅ | ✅ | ✅ | ✅ |
| Clientes | ✅ | ✅ | ✅ | ✅ |
| PDFs | ✅ | ✅ | ✅ | ✅ |
| Promociones | ✅ | ✅ | ✅ | ✅ |
| Envío email automático | ✅ | ✅ | ⚠️ | ❌ |
| Sync multi-dispositivo | ✅ | ⚠️ | ❌ | ❌ |
| IA | ✅ Cloud | ✅ Local | ✅ Local | ✅ Local |
| Backup automático cloud | ✅ | ⚠️ | ❌ | ❌ |
| Acceso remoto | ✅ | ⚠️ | ❌ | ❌ |

**Leyenda:** ✅ Completo | ⚠️ Parcial/Manual | ❌ No disponible

---

## Guía de Decisión

### ¿Qué modo elegir?

```
┌─────────────────────────────────────────────────────────────────┐
│                    ¿QUÉ MODO ES PARA MÍ?                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   ¿Tiene presupuesto mensual para software?                     │
│   ├── SÍ → Modo Cloud (máxima funcionalidad)                    │
│   └── NO ↓                                                      │
│                                                                  │
│   ¿Tiene Internet confiable en su ubicación?                    │
│   ├── SÍ → Modo Híbrido (mejor balance)                         │
│   └── NO ↓                                                      │
│                                                                  │
│   ¿Necesita enviar correos automáticos?                         │
│   ├── SÍ → Modo Local + n8n + Gmail gratis                      │
│   └── NO ↓                                                      │
│                                                                  │
│   ¿Trabaja mayormente en terreno sin señal?                     │
│   ├── SÍ → Modo 100% Offline                                    │
│   └── NO → Modo Local + n8n                                     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Recomendación según tipo de empresa

| Tipo de empresa | Modo recomendado | Razón |
|-----------------|------------------|-------|
| Empresa pequeña, 1-3 vendedores | Local + n8n | Costo cero, funcional |
| Vendedores en terreno rural | Offline | Sin dependencia de Internet |
| Múltiples sucursales | Híbrido | Balance costo/funcionalidad |
| Empresa con IT interno | Cloud | Máximas funciones |

### Cómo cambiar de modo

Puede cambiar de modo en cualquier momento:

1. Exporte sus datos actuales
2. Modifique `config/sistema.json`
3. Reinicie la aplicación
4. Verifique que todo funciona

**Nota:** Cambiar de modo NO elimina sus datos. Siempre puede volver al modo anterior.

---

## Siguiente documento

Continúe con: **Seguridad y Control Operativo**
`docs/06_SEGURIDAD_CONTROL.md`
