# ⚙️ PANEL DE CONFIGURACIÓN

## Índice

1. [Resumen de configuración](#resumen-de-configuración)
2. [Configuración desde la App](#configuración-desde-la-app)
3. [Configuración desde Archivos](#configuración-desde-archivos)
4. [Configuración desde n8n](#configuración-desde-n8n)
5. [Tabla Maestra de Parámetros](#tabla-maestra-de-parámetros)

---

## Resumen de Configuración

El sistema tiene **3 lugares** donde se puede configurar:

```
┌─────────────────────────────────────────────────────────────────┐
│              ¿DÓNDE CONFIGURO CADA COSA?                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   🖥️ DESDE LA APP           📁 DESDE ARCHIVOS    🔄 DESDE N8N  │
│   (Fácil - visual)          (Intermedio)         (Avanzado)     │
│                                                                  │
│   • Datos de empresa        • Reglas de precios   • Envío correo│
│   • Logo y colores          • Promociones         • Automatiza- │
│   • Usuarios                • Textos legales        ciones      │
│   • Preferencias            • Plantillas PDF      • Conexiones  │
│   • Moneda/impuestos        • Configuración         externas    │
│                               avanzada                          │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Configuración desde la App

### Acceder al panel de configuración

1. Abra la aplicación
2. Haga clic en **"Configuración"** (ícono de engranaje) o vaya al **Menú → Configuración**

### Secciones disponibles:

#### 1. Datos de la Empresa

| Campo | Descripción | Ejemplo |
|-------|-------------|---------|
| Nombre comercial | Nombre que aparece en documentos | "FAMAQ Agrícola" |
| Razón social | Nombre legal completo | "FAMAQ Soluciones Agrícolas SpA" |
| RUT/RFC | Identificación tributaria | "76.XXX.XXX-X" |
| Dirección | Dirección principal | "Av. Principal 123" |
| Ciudad | Ciudad/Comuna | "Santiago" |
| Teléfono | Número principal | "+56 2 2345 6789" |
| Correo | Email de contacto | "ventas@famaq.cl" |
| Sitio web | URL (opcional) | "www.famaq.cl" |

#### 2. Apariencia

| Opción | Qué controla |
|--------|--------------|
| Logo principal | Imagen que aparece en la app y PDFs |
| Logo secundario | Para fondos oscuros (opcional) |
| Color primario | Color principal de la interfaz |
| Color secundario | Color de acentos |
| Tema | Claro / Oscuro / Automático |

**Cómo cambiar el logo:**
1. Vaya a Configuración → Apariencia
2. Haga clic en "Cambiar logo"
3. Seleccione una imagen (PNG o JPG, mínimo 200x200 px)
4. Ajuste el recorte si es necesario
5. Guarde

#### 3. Moneda e Impuestos

| Configuración | Opciones |
|---------------|----------|
| Moneda | CLP / USD / EUR / Otra |
| Símbolo | $, US$, €, etc. |
| Posición del símbolo | Antes / Después del número |
| Separador de miles | Punto / Coma / Espacio |
| Decimales | 0, 2, o más |
| Impuesto principal | Nombre (ej: "IVA") |
| Tasa de impuesto | Porcentaje (ej: 19) |
| Impuesto incluido en precios | Sí / No |

#### 4. Usuarios y Accesos

| Tipo de usuario | Permisos |
|-----------------|----------|
| **Administrador** | Todo: configuración, usuarios, precios, reportes |
| **Vendedor** | Crear cotizaciones, ver clientes, ver precios |
| **Visualizador** | Solo ver: cotizaciones, clientes, reportes |

**Crear un usuario:**
1. Configuración → Usuarios → "+ Nuevo usuario"
2. Ingrese nombre, correo, contraseña temporal
3. Asigne un rol
4. El usuario recibirá instrucciones por correo

#### 5. Preferencias Generales

| Preferencia | Opciones |
|-------------|----------|
| Idioma | Español / English |
| Formato de fecha | DD/MM/AAAA o MM/DD/AAAA |
| Cotización válida por | X días (por defecto: 15) |
| Numeración cotizaciones | COT-0001, FAMAQ-001, personalizado |
| Mostrar stock | Sí / No |
| Permitir precios negativos | Sí / No (no recomendado) |

---

## Configuración desde Archivos

### Ubicación de archivos de configuración

```
📁 config/
   ├── empresa.json          ← Datos de la empresa
   ├── sistema.json          ← Configuración del sistema
   ├── puertos.json          ← Puertos de red
   └── conexiones.json       ← Conexiones externas

📁 rules/
   ├── precios_base.json     ← Lista de precios
   ├── descuentos_volumen.json
   ├── descuentos_cliente.json
   ├── promociones_activas.json
   └── reglas_negocio.json   ← Reglas de validación

📁 templates/
   ├── cotizacion.html       ← Plantilla del PDF
   ├── email_cotizacion.html ← Plantilla de correo
   └── terminos_condiciones.txt
```

### Archivo: empresa.json

```json
{
  "nombre_comercial": "FAMAQ Agrícola",
  "razon_social": "FAMAQ Soluciones Agrícolas SpA",
  "rut": "76.123.456-7",
  "direccion": "Av. Principal 123",
  "ciudad": "Santiago",
  "pais": "Chile",
  "telefono": "+56 2 2345 6789",
  "email": "ventas@famaq.cl",
  "sitio_web": "www.famaq.cl"
}
```

### Archivo: sistema.json

```json
{
  "moneda": {
    "codigo": "CLP",
    "simbolo": "$",
    "posicion": "antes",
    "decimales": 0,
    "separador_miles": "."
  },
  "impuestos": {
    "nombre": "IVA",
    "tasa": 19,
    "incluido_en_precios": false
  },
  "cotizaciones": {
    "validez_dias": 15,
    "prefijo": "COT",
    "proximo_numero": 1
  },
  "formato_fecha": "DD/MM/YYYY",
  "idioma": "es"
}
```

### Archivo: puertos.json

```json
{
  "aplicacion_puerto": 3000,
  "n8n_puerto": 5678,
  "ia_local_puerto": 4891
}
```

**¿Cuándo modificar puertos?**
- Solo si otro programa ya usa ese puerto
- Cambie el número y reinicie los servicios

### Archivo: reglas_negocio.json

```json
{
  "cotizacion": {
    "minimo_items": 1,
    "maximo_items": 100,
    "monto_minimo": 0,
    "requiere_cliente": true,
    "permitir_precio_cero": false,
    "permitir_descuento_mayor_precio": false
  },
  "cliente": {
    "campos_obligatorios": ["nombre", "rut", "telefono"],
    "validar_rut": true,
    "permitir_duplicados": false
  },
  "descuentos": {
    "maximo_porcentaje": 50,
    "requiere_autorizacion_desde": 30,
    "autorizado_por": ["admin"]
  }
}
```

---

## Configuración desde n8n

### Acceder a n8n

1. Abra su navegador
2. Vaya a: `http://localhost:5678`
3. Inicie sesión (credenciales configuradas en instalación)

### Flujos configurables en n8n

| Flujo | Función | Cuándo modificar |
|-------|---------|------------------|
| **Envío de correos** | Envía cotizaciones por email | Cambiar servidor de correo |
| **Generación PDF** | Convierte cotización a PDF | Cambiar formato |
| **Backup automático** | Respalda datos diariamente | Cambiar frecuencia/destino |
| **Sincronización** | Sincroniza con sistemas externos | Agregar/quitar conexiones |
| **Notificaciones** | Alertas del sistema | Personalizar mensajes |

### Configurar envío de correos

1. En n8n, abra el flujo **"Enviar Cotización por Email"**
2. Haga clic en el nodo **"Email"**
3. Configure:

| Campo | Valor |
|-------|-------|
| Host SMTP | smtp.gmail.com (ejemplo) |
| Puerto | 587 |
| Usuario | tucorreo@gmail.com |
| Contraseña | contraseña de aplicación |
| SSL/TLS | Sí |

4. Guarde el flujo

### Configurar backup automático

1. Abra el flujo **"Backup Diario"**
2. Modifique:
   - **Hora de ejecución**: Cron expression o interfaz visual
   - **Destino**: Carpeta local o servicio externo
   - **Retención**: Cuántos backups mantener

---

## Tabla Maestra de Parámetros

### Referencia rápida: ¿Dónde cambio qué?

| Parámetro | Dónde se cambia | Archivo/Sección | Impacto |
|-----------|-----------------|-----------------|---------|
| **EMPRESA** | | | |
| Nombre de empresa | App ó archivo | `config/empresa.json` | Aparece en todos los documentos |
| Logo | App | Configuración → Apariencia | Visual en app y PDFs |
| Dirección | App ó archivo | `config/empresa.json` | Pie de página en documentos |
| Teléfono | App ó archivo | `config/empresa.json` | Contacto en documentos |
| **VISUAL** | | | |
| Color primario | App | Configuración → Apariencia | Toda la interfaz |
| Color secundario | App | Configuración → Apariencia | Botones y acentos |
| Tema (claro/oscuro) | App | Configuración → Apariencia | Interfaz completa |
| **MONEDA** | | | |
| Tipo de moneda | App ó archivo | `config/sistema.json` | Todos los precios |
| Símbolo ($, €) | App ó archivo | `config/sistema.json` | Visualización precios |
| Decimales | App ó archivo | `config/sistema.json` | Precisión de precios |
| **IMPUESTOS** | | | |
| Nombre del impuesto | App ó archivo | `config/sistema.json` | Etiqueta en cotizaciones |
| Tasa (%) | App ó archivo | `config/sistema.json` | Cálculo de totales |
| Incluido en precios | App ó archivo | `config/sistema.json` | Forma de mostrar precios |
| **PRECIOS** | | | |
| Precio de producto | App ó archivo | `rules/precios_base.json` | Cálculo de cotizaciones |
| Descuento por volumen | Archivo | `rules/descuentos_volumen.json` | Descuentos automáticos |
| Descuento por cliente | Archivo | `rules/descuentos_cliente.json` | Precios especiales |
| **PROMOCIONES** | | | |
| Crear promoción | App | Promociones → Nueva | Ofertas disponibles |
| Activar/desactivar | App | Promociones → [promo] → switch | Aplicación inmediata |
| Reglas de promoción | Archivo | `rules/promociones_activas.json` | Lógica de descuentos |
| **DOCUMENTOS** | | | |
| Plantilla PDF | Archivo | `templates/cotizacion.html` | Diseño del PDF |
| Términos y condiciones | Archivo | `templates/terminos_condiciones.txt` | Texto legal |
| Plantilla email | Archivo | `templates/email_cotizacion.html` | Correo enviado |
| **AUTOMATIZACIONES** | | | |
| Servidor de correo | n8n | Flujo "Envío Email" | Envío de correos |
| Hora de backup | n8n | Flujo "Backup Diario" | Respaldos automáticos |
| **SISTEMA** | | | |
| Puerto de la app | Archivo | `config/puertos.json` | Dirección de acceso |
| Puerto de n8n | Archivo | `config/puertos.json` | Acceso a automatizaciones |
| Idioma | App | Configuración → General | Textos de la interfaz |
| Formato de fecha | App ó archivo | `config/sistema.json` | Fechas mostradas |

### Impacto de los cambios

| Nivel de impacto | Descripción | Ejemplos |
|------------------|-------------|----------|
| 🟢 **Bajo** | Solo visual, sin riesgo | Colores, logo, textos |
| 🟡 **Medio** | Afecta documentos | Precios, impuestos, plantillas |
| 🔴 **Alto** | Afecta funcionamiento | Puertos, reglas de negocio |

### ⚠️ Cambios que requieren reinicio

Después de modificar estos parámetros, debe reiniciar:

| Cambio | Reiniciar |
|--------|-----------|
| Puertos | Todo el sistema |
| Configuración n8n | Solo n8n |
| Plantillas PDF | Solo la app |
| Reglas de negocio | Solo la app |

### ✅ Cambios en tiempo real (sin reinicio)

| Cambio | Efecto |
|--------|--------|
| Precios de productos | Inmediato en nuevas cotizaciones |
| Activar/desactivar promociones | Inmediato |
| Datos de empresa | Inmediato en nuevos documentos |
| Colores y logo | Inmediato |

---

## Siguiente documento

Continúe con: **White-Label & Personalización**
`docs/04_WHITE_LABEL.md`
