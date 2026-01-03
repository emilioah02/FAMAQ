# 📚 ÍNDICE DE DOCUMENTACIÓN

## Sistema de Cotizaciones FAMAQ

---

## Guías de Uso

| # | Documento | Descripción | Audiencia |
|---|-----------|-------------|-----------|
| 01 | [Guía de Instalación](01_GUIA_INSTALACION.md) | Cómo instalar el sistema paso a paso | Técnico/Usuario |
| 02 | [Manual Operativo](02_MANUAL_OPERATIVO.md) | Cómo usar el sistema día a día | Usuario |
| 03 | [Panel de Configuración](03_PANEL_CONFIGURACION.md) | Qué se puede configurar y dónde | Administrador |
| 04 | [White-Label](04_WHITE_LABEL.md) | Cómo personalizar el sistema | Administrador |
| 05 | [Estrategia Costo Cero](05_COSTO_CERO.md) | Cómo operar sin costos recurrentes | Administrador |
| 06 | [Seguridad y Control](06_SEGURIDAD_CONTROL.md) | Backups, accesos, buenas prácticas | Administrador |
| 07 | [Checklist de Entrega](07_CHECKLIST_ENTREGA.md) | Lista de verificación para implementación | Proveedor |
| 08 | [Problemas Comunes](08_PROBLEMAS_COMUNES.md) | Soluciones a problemas frecuentes | Todos |

---

## Acceso Rápido por Tarea

### Primeros pasos
- [Instalar el sistema](01_GUIA_INSTALACION.md#opción-a-instalación-local-recomendada-para-principiantes)
- [Crear mi primer cliente](02_MANUAL_OPERATIVO.md#crear-un-nuevo-cliente)
- [Crear mi primera cotización](02_MANUAL_OPERATIVO.md#nueva-cotización-paso-a-paso)

### Configuración
- [Cambiar logo y colores](04_WHITE_LABEL.md#cambiar-el-logo)
- [Configurar moneda e impuestos](04_WHITE_LABEL.md#configurar-moneda)
- [Agregar usuarios](06_SEGURIDAD_CONTROL.md#crear-usuarios)

### Operación diaria
- [Gestionar promociones](02_MANUAL_OPERATIVO.md#gestión-de-promociones)
- [Editar precios](02_MANUAL_OPERATIVO.md#editar-reglas-de-precios)
- [Generar y enviar PDFs](02_MANUAL_OPERATIVO.md#generar-y-enviar-pdfs)

### Mantenimiento
- [Hacer backup](06_SEGURIDAD_CONTROL.md#backups-respaldo-de-datos)
- [Restaurar datos](06_SEGURIDAD_CONTROL.md#restaurar-un-backup)
- [Resolver problemas](08_PROBLEMAS_COMUNES.md)

---

## Archivos de Configuración

| Archivo | Ubicación | Propósito |
|---------|-----------|-----------|
| `empresa.json` | `config/` | Datos de la empresa |
| `sistema.json` | `config/` | Configuración general |
| `tema.json` | `config/` | Colores y apariencia |
| `textos.json` | `config/` | Textos personalizables |
| `puertos.json` | `config/` | Puertos de red |
| `conexiones.json` | `config/` | Conexiones externas |
| `precios_base.json` | `rules/` | Catálogo y precios |
| `descuentos_volumen.json` | `rules/` | Descuentos por cantidad |
| `descuentos_cliente.json` | `rules/` | Descuentos por tipo cliente |
| `promociones_activas.json` | `rules/` | Promociones vigentes |
| `reglas_negocio.json` | `rules/` | Validaciones del sistema |

---

## Estructura del Paquete

```
📁 entrega_cliente/
│
├── 📁 app/                    ← Aplicación (instaladores)
│   └── 📁 instaladores/
│
├── 📁 config/                 ← Configuración
│   ├── 📁 assets/             ← Logo e imágenes
│   ├── empresa.json
│   ├── sistema.json
│   ├── tema.json
│   ├── textos.json
│   ├── puertos.json
│   └── conexiones.json
│
├── 📁 data/                   ← Base de datos (se crea automáticamente)
│
├── 📁 docs/                   ← Esta documentación
│   ├── INDICE.md
│   ├── 01_GUIA_INSTALACION.md
│   ├── 02_MANUAL_OPERATIVO.md
│   ├── 03_PANEL_CONFIGURACION.md
│   ├── 04_WHITE_LABEL.md
│   ├── 05_COSTO_CERO.md
│   ├── 06_SEGURIDAD_CONTROL.md
│   ├── 07_CHECKLIST_ENTREGA.md
│   └── 08_PROBLEMAS_COMUNES.md
│
├── 📁 install/                ← Scripts de instalación
│   ├── 📁 windows/
│   ├── 📁 mac/
│   ├── 📁 linux/
│   └── 📁 docker/
│
├── 📁 n8n/                    ← Automatizaciones
│   └── 📁 flujos/
│
├── 📁 output/                 ← Documentos generados
│   └── 📁 cotizaciones/
│
├── 📁 rules/                  ← Reglas de negocio
│   ├── precios_base.json
│   ├── descuentos_volumen.json
│   ├── descuentos_cliente.json
│   ├── promociones_activas.json
│   └── reglas_negocio.json
│
├── 📁 templates/              ← Plantillas
│   ├── cotizacion.html
│   ├── email_cotizacion.html
│   └── terminos_condiciones.txt
│
├── 📁 backups/                ← Respaldos (crear manualmente)
│
├── 📁 logs/                   ← Registros del sistema
│
└── README.md                  ← Inicio aquí
```

---

## Versiones del Documento

| Versión | Fecha | Cambios |
|---------|-------|---------|
| 1.0 | 2024-01-15 | Versión inicial |

---

## Contacto

Para soporte técnico o dudas sobre la documentación:

- **Email:** [Configurar]
- **Teléfono:** [Configurar]
- **Horario:** [Configurar]
