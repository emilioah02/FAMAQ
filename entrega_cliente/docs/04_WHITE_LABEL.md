# 🎨 WHITE-LABEL & PERSONALIZACIÓN

## Índice

1. [¿Qué es White-Label?](#qué-es-white-label)
2. [Cambiar el Logo](#cambiar-el-logo)
3. [Cambiar Colores](#cambiar-colores)
4. [Cambiar Textos](#cambiar-textos)
5. [Configurar Moneda](#configurar-moneda)
6. [Configurar Impuestos](#configurar-impuestos)
7. [Cambiar Nombre del Sistema](#cambiar-nombre-del-sistema)
8. [Qué NO Tocar](#qué-no-tocar)

---

## ¿Qué es White-Label?

White-Label significa que puede personalizar completamente el sistema para que luzca como propio de su empresa. Sus clientes y empleados nunca verán referencias al desarrollador original.

### Lo que puede personalizar:

```
┌─────────────────────────────────────────────────────────────────┐
│                    SU MARCA, SU SISTEMA                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   ✅ Logo de la empresa              ✅ Colores corporativos    │
│   ✅ Nombre del sistema              ✅ Textos e idioma          │
│   ✅ Moneda local                    ✅ Impuestos locales        │
│   ✅ Términos y condiciones          ✅ Información de contacto  │
│   ✅ Plantillas de documentos        ✅ Mensajes de correo       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## Cambiar el Logo

### Requisitos del logo

| Aspecto | Requisito |
|---------|-----------|
| Formato | PNG (recomendado) o JPG |
| Tamaño mínimo | 200 x 200 píxeles |
| Tamaño recomendado | 500 x 500 píxeles |
| Fondo | Transparente (PNG) o blanco |
| Proporción | Cuadrado o ligeramente horizontal |

### Método 1: Desde la aplicación (más fácil)

1. Abra **Configuración** → **Apariencia**
2. Haga clic en **"Cambiar logo principal"**
3. Seleccione su archivo de imagen
4. Ajuste el recorte si es necesario
5. Haga clic en **"Guardar"**

### Método 2: Reemplazando archivos

1. Prepare su logo en los siguientes tamaños:
   - `logo.png` - 500x500 px (principal)
   - `logo_small.png` - 100x100 px (miniaturas)
   - `logo_dark.png` - 500x500 px (para fondos oscuros, opcional)

2. Copie los archivos a:
   ```
   📁 config/assets/
      ├── logo.png
      ├── logo_small.png
      └── logo_dark.png
   ```

3. Reinicie la aplicación

### Dónde aparece el logo

| Ubicación | Archivo usado |
|-----------|---------------|
| Pantalla de inicio | logo.png |
| Barra superior | logo_small.png |
| PDFs de cotización | logo.png |
| Correos electrónicos | logo.png |
| Ícono de la app | logo_small.png |

---

## Cambiar Colores

### Paleta de colores del sistema

El sistema usa 6 colores principales:

| Color | Uso | Valor por defecto |
|-------|-----|-------------------|
| **Primario** | Botones principales, encabezados | #1E88E5 (azul) |
| **Secundario** | Acentos, botones secundarios | #43A047 (verde) |
| **Fondo** | Color de fondo principal | #FFFFFF (blanco) |
| **Texto** | Color de texto principal | #212121 (casi negro) |
| **Éxito** | Mensajes positivos | #4CAF50 (verde) |
| **Error** | Mensajes de error | #F44336 (rojo) |

### Cambiar colores desde la app

1. Vaya a **Configuración** → **Apariencia** → **Colores**
2. Haga clic en el color que desea cambiar
3. Use el selector de color o ingrese el código hexadecimal
4. Vea la vista previa en tiempo real
5. Haga clic en **"Aplicar"**

### Cambiar colores desde archivo

Edite `config/tema.json`:

```json
{
  "colores": {
    "primario": "#1E88E5",
    "secundario": "#43A047",
    "fondo": "#FFFFFF",
    "texto": "#212121",
    "exito": "#4CAF50",
    "error": "#F44336",
    "advertencia": "#FF9800"
  },
  "modo_oscuro": {
    "fondo": "#121212",
    "texto": "#FFFFFF",
    "superficie": "#1E1E1E"
  }
}
```

### Consejos de diseño

**✅ Buenas prácticas:**
- Use colores de su marca existente
- Asegure suficiente contraste (texto legible)
- Pruebe en diferentes pantallas
- Considere el modo oscuro

**❌ Evite:**
- Colores demasiado similares entre sí
- Texto claro sobre fondo claro
- Colores muy brillantes que cansen la vista

---

## Cambiar Textos

### Textos editables

| Categoría | Ejemplos |
|-----------|----------|
| **Títulos** | "Sistema de Cotizaciones", "Panel de Control" |
| **Botones** | "Crear Cotización", "Guardar", "Enviar" |
| **Mensajes** | "Cotización guardada exitosamente" |
| **Términos legales** | Condiciones de venta, garantías |
| **Correos** | Asunto y cuerpo de emails |

### Archivo de textos personalizables

Ubicación: `config/textos.json`

```json
{
  "app": {
    "nombre": "Sistema de Cotizaciones FAMAQ",
    "titulo_corto": "FAMAQ",
    "slogan": "Soluciones agrícolas de confianza"
  },
  "pantallas": {
    "inicio": {
      "bienvenida": "Bienvenido al Sistema de Cotizaciones",
      "descripcion": "Gestione sus cotizaciones de forma rápida y eficiente"
    },
    "cotizacion": {
      "titulo": "Nueva Cotización",
      "boton_guardar": "Guardar Cotización",
      "boton_enviar": "Enviar al Cliente"
    }
  },
  "mensajes": {
    "exito_guardar": "La cotización se guardó correctamente",
    "error_guardar": "No se pudo guardar la cotización",
    "confirmar_eliminar": "¿Está seguro de eliminar este elemento?"
  },
  "pdf": {
    "titulo_documento": "COTIZACIÓN",
    "subtitulo": "Propuesta comercial",
    "validez": "Esta cotización es válida por {dias} días",
    "agradecimiento": "Gracias por su preferencia"
  }
}
```

### Términos y condiciones

Edite el archivo: `templates/terminos_condiciones.txt`

```
TÉRMINOS Y CONDICIONES DE VENTA

1. VALIDEZ
Esta cotización tiene una validez de {validez_dias} días
a partir de la fecha de emisión.

2. FORMA DE PAGO
{condiciones_pago}

3. ENTREGA
Los plazos de entrega serán confirmados al momento de
la orden de compra.

4. GARANTÍA
Todos nuestros productos cuentan con garantía del fabricante.

[Agregue sus propios términos aquí]
```

---

## Configurar Moneda

### Desde la aplicación

1. Vaya a **Configuración** → **Regional** → **Moneda**
2. Seleccione de la lista o configure manualmente

### Monedas preconfiguradas

| País | Código | Símbolo | Decimales |
|------|--------|---------|-----------|
| Chile | CLP | $ | 0 |
| México | MXN | $ | 2 |
| Argentina | ARS | $ | 2 |
| Colombia | COP | $ | 0 |
| Perú | PEN | S/ | 2 |
| Estados Unidos | USD | US$ | 2 |
| Europa | EUR | € | 2 |

### Configuración manual

Edite `config/sistema.json`:

```json
{
  "moneda": {
    "codigo": "CLP",
    "nombre": "Peso Chileno",
    "simbolo": "$",
    "posicion": "antes",
    "decimales": 0,
    "separador_miles": ".",
    "separador_decimal": ","
  }
}
```

### Opciones de posición del símbolo

| Opción | Ejemplo |
|--------|---------|
| `"antes"` | $1.500.000 |
| `"despues"` | 1.500.000$ |
| `"antes_espacio"` | $ 1.500.000 |
| `"despues_espacio"` | 1.500.000 $ |

---

## Configurar Impuestos

### Desde la aplicación

1. Vaya a **Configuración** → **Impuestos**
2. Configure los campos necesarios

### Configuración en archivo

Edite `config/sistema.json`:

```json
{
  "impuestos": {
    "principal": {
      "nombre": "IVA",
      "nombre_completo": "Impuesto al Valor Agregado",
      "tasa": 19,
      "incluido_en_precios": false
    },
    "adicionales": [
      {
        "nombre": "Impuesto específico",
        "tasa": 5,
        "aplica_a": ["categoria_especial"]
      }
    ]
  }
}
```

### Modos de impuesto

| Modo | Descripción | Ejemplo |
|------|-------------|---------|
| **Excluido** | El impuesto se suma al final | Neto $100 + IVA $19 = Total $119 |
| **Incluido** | El precio ya incluye impuesto | Total $119 (incluye IVA) |

### Impuestos por país (referencia)

| País | Nombre | Tasa estándar |
|------|--------|---------------|
| Chile | IVA | 19% |
| México | IVA | 16% |
| Argentina | IVA | 21% |
| Colombia | IVA | 19% |
| Perú | IGV | 18% |
| España | IVA | 21% |

---

## Cambiar Nombre del Sistema

### Lugares donde aparece el nombre

1. **Barra de título** de la aplicación
2. **Pantalla de inicio**
3. **Encabezado de PDFs**
4. **Asunto de correos**
5. **Pie de página de documentos**

### Cambiar el nombre

Edite `config/textos.json`:

```json
{
  "app": {
    "nombre": "Cotizador Pro FAMAQ",
    "titulo_corto": "FAMAQ",
    "version": "1.0"
  }
}
```

### Cambiar ícono de la aplicación

Para cambiar el ícono que aparece en el escritorio:

1. Prepare su ícono:
   - Formato: ICO (Windows) o ICNS (Mac)
   - Tamaño: múltiples resoluciones (16x16 hasta 256x256)

2. Reemplace el archivo:
   ```
   📁 config/assets/
      └── app_icon.ico    (Windows)
      └── app_icon.icns   (Mac)
   ```

3. Reinstale o actualice el acceso directo

---

## Qué NO Tocar

### ⛔ Archivos del sistema - NO MODIFICAR

```
📁 NO TOCAR/
   ├── 📁 app/core/           ← Motor de la aplicación
   ├── 📁 app/lib/            ← Librerías del sistema
   ├── 📁 n8n/node_modules/   ← Dependencias de n8n
   ├── 📄 *.dll               ← Archivos de sistema Windows
   ├── 📄 *.so                ← Archivos de sistema Linux
   └── 📄 *.dylib             ← Archivos de sistema Mac
```

### ⛔ Archivos de configuración críticos

| Archivo | Por qué no tocarlo |
|---------|-------------------|
| `config/internal.json` | Configuración interna del motor |
| `config/security.json` | Claves de seguridad |
| `n8n/config/credentials.json` | Credenciales encriptadas |
| Cualquier archivo `.lock` | Control de versiones |

### ⚠️ Modificar con precaución

| Archivo/Carpeta | Riesgo | Qué puede pasar |
|-----------------|--------|-----------------|
| `rules/*.json` | Medio | Precios incorrectos, promociones rotas |
| `templates/*.html` | Medio | PDFs mal formateados |
| `config/puertos.json` | Alto | Sistema no accesible |
| `config/conexiones.json` | Alto | Falla de sincronización |

### ✅ Seguro para modificar

| Archivo/Carpeta | Seguridad |
|-----------------|-----------|
| `config/empresa.json` | ✅ Totalmente seguro |
| `config/textos.json` | ✅ Totalmente seguro |
| `config/tema.json` | ✅ Totalmente seguro |
| `config/assets/logo*.png` | ✅ Totalmente seguro |
| `templates/terminos_condiciones.txt` | ✅ Totalmente seguro |
| `rules/precios_base.json` | ⚠️ Con cuidado |

### Cómo recuperarse de un error

Si modificó algo y el sistema dejó de funcionar:

1. **Restaurar desde backup:**
   ```
   📁 backups/
      └── [fecha_mas_reciente]/
          └── Copie los archivos de vuelta
   ```

2. **Usar archivos de ejemplo:**
   ```
   📁 install/ejemplos/
      └── Archivos de configuración originales
   ```

3. **Reinstalar:**
   - Como último recurso, reinstale desde el paquete original
   - Sus datos en `output/` se preservan

---

## Lista de verificación de personalización

Antes de entregar el sistema personalizado, verifique:

- [ ] Logo cargado y visible en todas partes
- [ ] Colores aplicados correctamente
- [ ] Nombre de la empresa en documentos
- [ ] Moneda configurada
- [ ] Impuestos configurados
- [ ] Términos y condiciones actualizados
- [ ] Prueba de generación de PDF
- [ ] Prueba de envío de correo
- [ ] Vista en modo oscuro (si aplica)

---

## Siguiente documento

Continúe con: **Estrategia Costo Cero**
`docs/05_COSTO_CERO.md`
