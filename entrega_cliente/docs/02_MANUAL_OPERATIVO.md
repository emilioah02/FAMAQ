# 📘 MANUAL OPERATIVO PARA USUARIOS DE NEGOCIO

## Índice

1. [Conceptos Básicos](#conceptos-básicos)
2. [Gestión de Clientes](#gestión-de-clientes)
3. [Crear Cotizaciones](#crear-cotizaciones)
4. [Gestión de Promociones](#gestión-de-promociones)
5. [Editar Reglas de Precios](#editar-reglas-de-precios)
6. [Usar IA Local](#usar-ia-local-opcional)
7. [Generar y Enviar PDFs](#generar-y-enviar-pdfs)
8. [Flujo Completo de Venta](#flujo-completo-de-venta)

---

## Conceptos Básicos

### ¿Cómo funciona el sistema?

```
┌─────────────────────────────────────────────────────────────────┐
│                        SU FLUJO DE TRABAJO                       │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│   1. CLIENTE        2. COTIZACIÓN       3. ENVÍO                │
│   ┌─────────┐       ┌─────────────┐     ┌─────────────┐         │
│   │ Crear o │  ───► │ Agregar     │ ──► │ Generar PDF │         │
│   │ Buscar  │       │ productos y │     │ y enviar    │         │
│   │ cliente │       │ aplicar     │     │ por correo  │         │
│   └─────────┘       │ promociones │     │ o WhatsApp  │         │
│                     └─────────────┘     └─────────────┘         │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Pantalla Principal

Al abrir la aplicación verá:

| Elemento | Descripción |
|----------|-------------|
| **Menú lateral** | Acceso a todas las secciones |
| **Panel central** | Área de trabajo principal |
| **Barra superior** | Búsqueda rápida y notificaciones |
| **Indicadores** | Estado del sistema (conectado/desconectado) |

---

## Gestión de Clientes

### Crear un nuevo cliente

1. Haga clic en **"Clientes"** en el menú lateral
2. Haga clic en el botón **"+ Nuevo Cliente"**
3. Complete los campos:

| Campo | Obligatorio | Ejemplo |
|-------|-------------|---------|
| Nombre/Razón Social | ✅ Sí | "Agrícola El Roble S.A." |
| RUT/RFC/NIT | ✅ Sí | "76.XXX.XXX-X" |
| Teléfono | ✅ Sí | "+56 9 1234 5678" |
| Correo electrónico | No | "compras@elroble.cl" |
| Dirección | No | "Camino Rural Km 5" |
| Comuna/Ciudad | No | "Talca" |
| Tipo de cliente | ✅ Sí | Agricultor / Distribuidor / Otro |
| Condición de pago | No | Contado / 30 días / 60 días |

4. Haga clic en **"Guardar"**

### Buscar un cliente existente

**Método 1: Búsqueda rápida**
- Use la barra de búsqueda en la parte superior
- Escriba nombre, RUT o teléfono
- Seleccione de los resultados

**Método 2: Lista de clientes**
- Vaya a "Clientes"
- Use los filtros disponibles:
  - Por tipo de cliente
  - Por comuna
  - Por fecha de última compra
  - Ordenar por nombre/fecha

### Editar un cliente

1. Busque el cliente
2. Haga clic en su nombre
3. Haga clic en **"Editar"**
4. Modifique los campos necesarios
5. Haga clic en **"Guardar cambios"**

### Historial del cliente

En la ficha de cada cliente puede ver:
- Cotizaciones anteriores
- Productos más comprados
- Total histórico de compras
- Última interacción

---

## Crear Cotizaciones

### Nueva cotización paso a paso

#### Paso 1: Iniciar cotización

1. Haga clic en **"Cotizaciones"** → **"+ Nueva Cotización"**
2. Seleccione o busque el cliente
3. El sistema cargará automáticamente:
   - Datos del cliente
   - Condiciones de pago habituales
   - Historial de precios previos

#### Paso 2: Agregar productos

**Método A: Búsqueda directa**
1. En el campo "Agregar producto", escriba el nombre o código
2. Seleccione el producto de la lista
3. Ingrese la cantidad
4. El precio se calcula automáticamente

**Método B: Catálogo visual**
1. Haga clic en **"Ver Catálogo"**
2. Navegue por categorías
3. Haga clic en **"Agregar"** en cada producto deseado

#### Paso 3: Revisar precios y promociones

El sistema automáticamente:
- ✅ Aplica precios según tipo de cliente
- ✅ Detecta promociones vigentes
- ✅ Calcula descuentos por volumen
- ✅ Muestra el ahorro total

**Verá indicadores visuales:**
- 🏷️ **Etiqueta verde:** Promoción aplicada
- 💰 **Texto tachado:** Precio original vs. precio con descuento
- ⚠️ **Advertencia amarilla:** Stock bajo

#### Paso 4: Ajustes manuales (si es necesario)

| Acción | Cómo hacerlo |
|--------|--------------|
| Cambiar cantidad | Haga clic en el número y edítelo |
| Descuento adicional | Haga clic en "% Desc." junto al producto |
| Eliminar producto | Haga clic en el ícono de basura |
| Agregar nota | Haga clic en "Agregar nota" bajo el producto |

#### Paso 5: Revisar totales

Antes de finalizar, verifique:

```
┌─────────────────────────────────────┐
│          RESUMEN DE COTIZACIÓN      │
├─────────────────────────────────────┤
│ Subtotal:              $ 1,500,000  │
│ Descuentos:            $  -150,000  │
│ ─────────────────────────────────── │
│ Neto:                  $ 1,350,000  │
│ IVA (19%):             $   256,500  │
│ ═══════════════════════════════════ │
│ TOTAL:                 $ 1,606,500  │
└─────────────────────────────────────┘
```

#### Paso 6: Finalizar

- **"Guardar borrador"**: Guarda para continuar después
- **"Generar cotización"**: Crea el documento final
- **"Generar y enviar"**: Crea y envía automáticamente

### Estados de una cotización

| Estado | Significado | Color |
|--------|-------------|-------|
| Borrador | En proceso de creación | ⚪ Gris |
| Enviada | Entregada al cliente | 🔵 Azul |
| Aceptada | Cliente confirmó | 🟢 Verde |
| Rechazada | Cliente no aceptó | 🔴 Rojo |
| Vencida | Pasó fecha de validez | 🟡 Amarillo |

### Duplicar una cotización

Útil para clientes que repiten pedidos:
1. Busque la cotización anterior
2. Haga clic en **"Duplicar"**
3. Ajuste productos y cantidades
4. Los precios se actualizan automáticamente

---

## Gestión de Promociones

### Ver promociones activas

1. Vaya a **"Promociones"** en el menú
2. Verá una lista con:
   - Nombre de la promoción
   - Fecha de inicio y fin
   - Productos incluidos
   - Tipo de descuento
   - Estado (Activa/Inactiva)

### Tipos de promociones disponibles

| Tipo | Descripción | Ejemplo |
|------|-------------|---------|
| **Porcentaje** | Descuento % sobre precio | 15% en fertilizantes |
| **Monto fijo** | Resta una cantidad fija | $10,000 menos en compras sobre $100,000 |
| **2x1** | Lleva 2, paga 1 | En productos seleccionados |
| **Por volumen** | Descuento según cantidad | 5% si compra 10+, 10% si compra 50+ |
| **Combo** | Precio especial al combinar | Tractor + implemento = 20% dto. |

### Activar una promoción

1. Vaya a **"Promociones"**
2. Busque la promoción deseada
3. Haga clic en el interruptor para cambiar a **"Activa"**
4. La promoción se aplicará inmediatamente en nuevas cotizaciones

### Desactivar una promoción

1. Vaya a **"Promociones"**
2. Busque la promoción activa
3. Haga clic en el interruptor para cambiar a **"Inactiva"**
4. Las cotizaciones existentes NO se modifican

### Crear una promoción nueva

1. Vaya a **"Promociones"** → **"+ Nueva Promoción"**
2. Complete:

| Campo | Qué ingresar |
|-------|--------------|
| Nombre | Nombre descriptivo (ej: "Temporada de Siembra 2024") |
| Fecha inicio | Cuándo comienza a aplicar |
| Fecha fin | Cuándo deja de aplicar (puede ser indefinido) |
| Tipo | Seleccione de la lista |
| Valor | Porcentaje o monto según el tipo |
| Productos | Seleccione a cuáles aplica |
| Condiciones | Mínimo de compra, tipo de cliente, etc. |

3. Haga clic en **"Guardar"**

### Prioridad de promociones

Si un producto tiene varias promociones aplicables:
- El sistema aplica **la más beneficiosa para el cliente**
- Puede cambiar esto en Configuración → Reglas de promoción

---

## Editar Reglas de Precios

### ¿Dónde están las reglas?

Las reglas de precios se guardan en archivos JSON en la carpeta:
```
📁 rules/
   ├── precios_base.json
   ├── descuentos_volumen.json
   ├── descuentos_cliente.json
   └── promociones_activas.json
```

### Editar precios base

**Opción 1: Desde la aplicación (recomendado)**
1. Vaya a **"Configuración"** → **"Precios"**
2. Busque el producto
3. Modifique el precio
4. Guarde

**Opción 2: Editando el archivo directamente**
1. Abra `rules/precios_base.json` con el Bloc de Notas
2. Busque el producto por código
3. Modifique el valor de "precio"
4. Guarde el archivo

**Ejemplo del archivo:**
```json
{
  "productos": [
    {
      "codigo": "FERT-001",
      "nombre": "Fertilizante NPK 20-20-20",
      "precio": 45000,
      "unidad": "saco 25kg"
    },
    {
      "codigo": "FERT-002",
      "nombre": "Urea Granulada",
      "precio": 38000,
      "unidad": "saco 25kg"
    }
  ]
}
```

### Editar descuentos por volumen

Archivo: `rules/descuentos_volumen.json`

```json
{
  "reglas_volumen": [
    {
      "cantidad_minima": 10,
      "cantidad_maxima": 49,
      "descuento_porcentaje": 5
    },
    {
      "cantidad_minima": 50,
      "cantidad_maxima": 99,
      "descuento_porcentaje": 10
    },
    {
      "cantidad_minima": 100,
      "cantidad_maxima": null,
      "descuento_porcentaje": 15
    }
  ]
}
```

**Cómo leerlo:**
- De 10 a 49 unidades → 5% de descuento
- De 50 a 99 unidades → 10% de descuento
- 100 o más unidades → 15% de descuento

### Editar descuentos por tipo de cliente

Archivo: `rules/descuentos_cliente.json`

```json
{
  "tipos_cliente": {
    "agricultor": {
      "descuento_base": 0
    },
    "distribuidor": {
      "descuento_base": 10
    },
    "cooperativa": {
      "descuento_base": 15
    }
  }
}
```

### ⚠️ IMPORTANTE: Reglas al editar archivos JSON

1. **NO elimine las comillas** alrededor de los textos
2. **NO elimine las comas** entre elementos
3. **Los números NO llevan comillas**
4. **Haga una copia de respaldo** antes de editar
5. **Si algo falla**, restaure la copia de respaldo

---

## Usar IA Local (Opcional)

### ¿Qué puede hacer la IA?

| Función | Descripción |
|---------|-------------|
| **Sugerencias de productos** | Recomienda productos complementarios |
| **Optimización de descuentos** | Sugiere la mejor combinación de ofertas |
| **Redacción de correos** | Genera textos personalizados |
| **Análisis de cliente** | Resume historial y preferencias |

### Activar la IA local

1. Vaya a **"Configuración"** → **"IA Local"**
2. Asegúrese de que GPT4All está instalado (ver guía de instalación)
3. Active el interruptor **"Usar IA local"**
4. Seleccione el modelo a usar
5. Haga clic en **"Probar conexión"**

### Usar IA en cotizaciones

1. Mientras crea una cotización, busque el botón **"💡 Sugerencias IA"**
2. La IA analizará:
   - Productos seleccionados
   - Historial del cliente
   - Temporada actual
3. Mostrará recomendaciones que puede aceptar o ignorar

### IA sin conexión a Internet

La IA funciona **100% en su computadora**:
- ✅ No envía datos a Internet
- ✅ Funciona sin conexión
- ✅ Sus datos permanecen privados

### Desactivar la IA

Si no desea usar esta función:
1. Vaya a **"Configuración"** → **"IA Local"**
2. Desactive el interruptor
3. El sistema funcionará normalmente sin sugerencias automáticas

---

## Generar y Enviar PDFs

### Generar un PDF

1. Abra la cotización
2. Haga clic en **"Generar PDF"**
3. El PDF se guardará en: `output/cotizaciones/`
4. Se abrirá automáticamente para vista previa

### Personalizar el PDF

Antes de generar, puede elegir:

| Opción | Descripción |
|--------|-------------|
| **Con membrete** | Incluye logo y datos de empresa |
| **Sin precios** | Solo lista de productos (para aprobación interna) |
| **Detallado** | Incluye especificaciones técnicas |
| **Compacto** | Solo productos, cantidades y totales |

### Enviar por correo electrónico

**Requisito:** n8n debe estar activo

1. Genere el PDF
2. Haga clic en **"Enviar por correo"**
3. Verifique:
   - Destinatario (se autocompleta del cliente)
   - Asunto (se genera automáticamente)
   - Mensaje (puede editar)
4. Haga clic en **"Enviar"**

**Estado del envío:**
- ⏳ Enviando...
- ✅ Enviado correctamente
- ❌ Error (ver detalles)

### Enviar por WhatsApp

1. Genere el PDF
2. Haga clic en **"Compartir"** → **"WhatsApp"**
3. Se abrirá WhatsApp Web o la aplicación
4. Seleccione el contacto
5. El PDF se adjuntará automáticamente

### Historial de envíos

En cada cotización puede ver:
- Fecha y hora de cada envío
- Método utilizado (correo/WhatsApp)
- Estado de lectura (si está disponible)

---

## Flujo Completo de Venta

### Escenario típico: Visita a cliente en terreno

```
┌────────────────────────────────────────────────────────────────────┐
│                    FLUJO DE VENTA END-TO-END                       │
└────────────────────────────────────────────────────────────────────┘

   ANTES DE LA VISITA
   ─────────────────────────────────────────────────────────────────

   1. Revise el historial del cliente
      → Menú: Clientes → [Buscar cliente] → Ver historial

   2. Verifique promociones vigentes
      → Menú: Promociones → Ver activas

   3. Prepare cotización borrador (opcional)
      → Menú: Cotizaciones → Nueva → Guardar borrador

   DURANTE LA VISITA
   ─────────────────────────────────────────────────────────────────

   4. Abra la app en su tablet/celular
      → Funciona sin Internet

   5. Muestre catálogo al cliente
      → Cotizaciones → Nueva → Ver catálogo

   6. Agregue productos según necesidad
      → El sistema calcula precios y descuentos en tiempo real

   7. Aplique promociones especiales si corresponde
      → Los descuentos se muestran automáticamente

   8. Revise el total con el cliente
      → Muestre el resumen en pantalla

   9. Genere la cotización
      → "Generar PDF"

   10. Comparta inmediatamente
       → Por correo, WhatsApp, o muestre en pantalla

   DESPUÉS DE LA VISITA
   ─────────────────────────────────────────────────────────────────

   11. Actualice el estado de la cotización
       → Enviada / Aceptada / Rechazada

   12. Si el cliente aceptó:
       → Genere orden de pedido
       → Coordine despacho

   13. Registre notas de seguimiento
       → En la ficha del cliente
```

### Tiempos estimados

| Acción | Tiempo |
|--------|--------|
| Buscar cliente existente | 10 segundos |
| Crear cliente nuevo | 2 minutos |
| Agregar 5 productos | 1 minuto |
| Revisar y ajustar | 2 minutos |
| Generar PDF | 5 segundos |
| Enviar por correo | 10 segundos |
| **TOTAL cotización típica** | **5-7 minutos** |

### Consejos para mayor eficiencia

1. **Use la búsqueda rápida** - Escriba las primeras letras
2. **Duplique cotizaciones anteriores** - Para clientes recurrentes
3. **Configure productos favoritos** - Los más vendidos aparecen primero
4. **Use el modo offline** - Prepare todo antes de la visita

---

## Siguiente documento

Continúe con: **Panel de Configuración**
`docs/03_PANEL_CONFIGURACION.md`
