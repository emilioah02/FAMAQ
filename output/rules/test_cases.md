# Motor de Promociones FAMAQ - Casos de Prueba

## Resumen de Casos

| # | Caso | Segmento | Escenario | Resultado Esperado |
|---|------|----------|-----------|-------------------|
| 1 | Ticket bajo | NUEVO | $75,000 subtotal | 5% descuento, sin demo |
| 2 | Multi-categoría | RECURRENTE | $120,000, 2 categorías | 3% + envío gratis |
| 3 | Volumen alto | MAYORISTA | $650,000, 60 unidades | 8% escalonado + flete |
| 4 | Solo servicios | GOBIERNO | $450,000, maquinaria | $0 descuento, capacitación + garantía |
| 5 | Bundle exclusión | DISTRIBUIDOR | $320,000, 3 categorías | 12% base (non-stackable) |
| 6 | Temporada siembra | RECURRENTE | $280,000, siembra | Múltiples promos + calibración |

---

## CASO 1: Cliente NUEVO con ticket bajo

### Entrada
```json
{
  "client": {
    "id": "CLI-001",
    "name": "Agricultor Nuevo",
    "segment": "NUEVO"
  },
  "quote": {
    "id": "QUO-001",
    "currency": "MXN",
    "subtotal": 75000,
    "tax": 12000,
    "total": 87000,
    "items": [
      {
        "productId": "PROD-001",
        "name": "Arado de Discos",
        "category": "preparacion_suelo",
        "qty": 1,
        "unitPrice": 75000,
        "lineTotal": 75000
      }
    ],
    "createdAt": "2025-03-15T10:00:00Z"
  },
  "context": {}
}
```

### Salida Esperada
```json
{
  "appliedPromotions": [
    {
      "promoId": "PROMO_NUEVO_001",
      "name": "Bienvenida Cliente Nuevo",
      "discountAmount": 3750,
      "discountPercent": 5.0,
      "reason": "Descuento bienvenida 5.0% para cliente NUEVO - Primera compra con subtotal $75000.00"
    }
  ],
  "discountTotal": 3750,
  "discountPercent": 5.0,
  "nonMonetaryBenefits": [],
  "nonMonetaryValue": 0,
  "finalSubtotal": 71250,
  "finalTax": 11400,
  "finalTotal": 82650,
  "originalTotal": 87000,
  "savings": 4350,
  "reasons": [
    "Descuento bienvenida 5.0% para cliente NUEVO - Primera compra con subtotal $75000.00"
  ]
}
```

### Explicación
- **Promo aplicada**: PROMO_NUEVO_001 (Bienvenida Cliente Nuevo)
- **Por qué aplica**:
  - Segmento = NUEVO ✓
  - Subtotal $75,000 >= mínimo $50,000 ✓
- **Por qué NO aplica demo gratuita (PROMO_NUEVO_002)**:
  - Requiere minSubtotal $150,000 ✗ (solo tiene $75,000)
- **Cálculo**: 5% × $75,000 = $3,750

---

## CASO 2: Cliente RECURRENTE con 2 categorías

### Entrada
```json
{
  "client": {
    "id": "CLI-002",
    "name": "Productor Frecuente",
    "segment": "RECURRENTE"
  },
  "quote": {
    "id": "QUO-002",
    "currency": "MXN",
    "subtotal": 120000,
    "tax": 19200,
    "total": 139200,
    "items": [
      {
        "productId": "PROD-010",
        "name": "Fertilizadora Manual",
        "category": "fertilizadoras",
        "qty": 2,
        "unitPrice": 35000,
        "lineTotal": 70000
      },
      {
        "productId": "PROD-020",
        "name": "Kit de Repuestos",
        "category": "repuestos",
        "qty": 5,
        "unitPrice": 10000,
        "lineTotal": 50000
      }
    ],
    "createdAt": "2025-06-10T14:00:00Z"
  },
  "context": {}
}
```

### Salida Esperada
```json
{
  "appliedPromotions": [
    {
      "promoId": "PROMO_RECURRENTE_001",
      "name": "Lealtad Recurrente 3%",
      "discountAmount": 3600,
      "discountPercent": 3.0
    },
    {
      "promoId": "PROMO_RECURRENTE_002",
      "name": "Envío Gratis Recurrente",
      "discountAmount": 0,
      "discountPercent": 0
    }
  ],
  "discountTotal": 3600,
  "discountPercent": 3.0,
  "nonMonetaryBenefits": [
    {
      "service": "envio_gratis",
      "description": "Envío gratuito a su domicilio o campo (zona metropolitana y hasta 100km)",
      "estimatedValue": 8000
    }
  ],
  "nonMonetaryValue": 8000,
  "finalSubtotal": 116400,
  "finalTotal": 135072,
  "savings": 11600
}
```

### Explicación
- **Promos aplicadas**:
  1. PROMO_RECURRENTE_001 (Lealtad 3%) - stackable ✓
  2. PROMO_RECURRENTE_002 (Envío gratis) - stackable ✓
- **Por qué aplican ambas**:
  - Segmento = RECURRENTE ✓
  - Subtotal $120,000 >= $30,000 (lealtad) ✓
  - Subtotal $120,000 >= $80,000 (envío) ✓
  - No incluye "maquinaria_pesada" ✓
  - Ambas son stackable = true ✓
- **Cálculo**: 3% × $120,000 = $3,600 + envío valorado en $8,000

---

## CASO 3: Cliente MAYORISTA con volumen alto

### Entrada
```json
{
  "client": {
    "id": "CLI-003",
    "name": "Distribuidora Agrícola del Norte",
    "segment": "MAYORISTA"
  },
  "quote": {
    "id": "QUO-003",
    "currency": "MXN",
    "subtotal": 650000,
    "tax": 104000,
    "total": 754000,
    "items": [
      {
        "productId": "PROD-030",
        "name": "Aspersora Manual 20L",
        "category": "fumigacion",
        "qty": 60,
        "unitPrice": 8000,
        "lineTotal": 480000
      },
      {
        "productId": "PROD-031",
        "name": "Boquillas de Repuesto",
        "category": "repuestos",
        "qty": 100,
        "unitPrice": 1700,
        "lineTotal": 170000
      }
    ],
    "createdAt": "2025-04-20T09:00:00Z"
  },
  "context": {}
}
```

### Salida Esperada
```json
{
  "appliedPromotions": [
    {
      "promoId": "PROMO_MAYORISTA_001",
      "name": "Volumen Mayorista Escalonado",
      "discountAmount": 52000,
      "discountPercent": 8.0,
      "reason": "Descuento volumen 8.0% para MAYORISTA - 160 unidades. Tope 8% para proteger margen."
    }
  ],
  "discountTotal": 52000,
  "nonMonetaryBenefits": [
    {
      "service": "flete_completo",
      "description": "Flete gratuito a cualquier destino nacional",
      "estimatedValue": 25000
    }
  ],
  "nonMonetaryValue": 25000,
  "finalSubtotal": 598000,
  "finalTotal": 693680,
  "savings": 85320
}
```

### Explicación
- **Promos aplicadas**:
  1. PROMO_MAYORISTA_001 (Volumen escalonado) - NON-stackable
  2. PROMO_MAYORISTA_002 (Flete) - stackable (aplica después de non-stackable)
- **Selección de tier**:
  - 160 unidades totales >= 50 → tier 8%
- **Por qué 8% y no más**:
  - Tope maxDiscountPercent: 8% (protección de margen)
  - Tope maxDiscountAmount: $150,000 (no alcanzado: $52,000 < $150,000)
- **Cálculo**: 8% × $650,000 = $52,000

---

## CASO 4: Cliente GOBIERNO (sin descuentos, solo servicios)

### Entrada
```json
{
  "client": {
    "id": "CLI-004",
    "name": "Secretaría de Agricultura Estatal",
    "segment": "GOBIERNO"
  },
  "quote": {
    "id": "QUO-004",
    "currency": "MXN",
    "subtotal": 450000,
    "tax": 72000,
    "total": 522000,
    "items": [
      {
        "productId": "PROD-050",
        "name": "Tractor Compacto 45HP",
        "category": "tractores",
        "qty": 1,
        "unitPrice": 350000,
        "lineTotal": 350000
      },
      {
        "productId": "PROD-051",
        "name": "Implemento de Arrastre",
        "category": "implementos_arrastre",
        "qty": 2,
        "unitPrice": 50000,
        "lineTotal": 100000
      }
    ],
    "createdAt": "2025-07-05T11:00:00Z"
  },
  "context": {}
}
```

### Salida Esperada
```json
{
  "appliedPromotions": [
    {
      "promoId": "PROMO_GOBIERNO_001",
      "name": "Gobierno - Capacitación Incluida",
      "discountAmount": 0,
      "discountPercent": 0
    },
    {
      "promoId": "PROMO_GOBIERNO_002",
      "name": "Gobierno - Garantía Extendida",
      "discountAmount": 0,
      "discountPercent": 0
    }
  ],
  "discountTotal": 0,
  "discountPercent": 0,
  "nonMonetaryBenefits": [
    {
      "service": "capacitacion_operadores",
      "description": "Capacitación para operadores (hasta 8 horas, máximo 10 personas)",
      "estimatedValue": 20000
    },
    {
      "service": "manual_personalizado",
      "description": "Manual de operación y mantenimiento personalizado con logos institucionales",
      "estimatedValue": 5000
    },
    {
      "service": "garantia_extendida",
      "description": "Extensión de garantía de 1 a 2 años en maquinaria principal",
      "estimatedValue": 35000
    }
  ],
  "nonMonetaryValue": 60000,
  "finalSubtotal": 450000,
  "finalTotal": 522000,
  "savings": 60000
}
```

### Explicación
- **Por qué $0 descuento monetario**:
  - PROMO_GOBIERNO_001 tiene `limits.maxDiscountAmount: 0`
  - Esto es **intencional** para cumplir normativas de licitaciones
- **Beneficios no monetarios**:
  - Capacitación: $20,000 valor estimado
  - Manual personalizado: $5,000 valor estimado
  - Garantía extendida: $35,000 valor estimado
  - **Total valor agregado**: $60,000
- **Razón de negocio**: Gobierno no puede recibir "descuentos" por normativa, pero sí servicios de valor agregado

---

## CASO 5: Cliente DISTRIBUIDOR con bundle y exclusión

### Entrada
```json
{
  "client": {
    "id": "CLI-005",
    "name": "AgroSupply Distribuidora",
    "segment": "DISTRIBUIDOR"
  },
  "quote": {
    "id": "QUO-005",
    "currency": "MXN",
    "subtotal": 320000,
    "tax": 51200,
    "total": 371200,
    "items": [
      {
        "productId": "PROD-060",
        "name": "Sembradora Manual",
        "category": "sembradoras",
        "qty": 5,
        "unitPrice": 40000,
        "lineTotal": 200000
      },
      {
        "productId": "PROD-061",
        "name": "Fertilizadora 100L",
        "category": "fertilizadoras",
        "qty": 3,
        "unitPrice": 25000,
        "lineTotal": 75000
      },
      {
        "productId": "PROD-062",
        "name": "Herramientas Manuales",
        "category": "herramientas",
        "qty": 15,
        "unitPrice": 3000,
        "lineTotal": 45000
      }
    ],
    "createdAt": "2025-05-15T16:00:00Z"
  },
  "context": {}
}
```

### Salida Esperada
```json
{
  "appliedPromotions": [
    {
      "promoId": "PROMO_DISTRIBUIDOR_001",
      "name": "Precio Distribuidor Base",
      "discountAmount": 38400,
      "discountPercent": 12.0,
      "reason": "Descuento distribuidor 12.0% para DISTRIBUIDOR. Excluye productos promocionales."
    }
  ],
  "discountTotal": 38400,
  "discountPercent": 12.0,
  "nonMonetaryBenefits": [],
  "nonMonetaryValue": 0,
  "finalSubtotal": 281600,
  "finalTotal": 326656,
  "savings": 44544
}
```

### Explicación
- **Solo aplica PROMO_DISTRIBUIDOR_001**:
  - Es `stackable: false` → excluye otras promos stackable
  - Prioridad 92 (alta)
- **Por qué NO aplica el bundle (PROMO_DISTRIBUIDOR_002)**:
  - Aunque tiene 3 categorías y cumple minSubtotal
  - PROMO_DISTRIBUIDOR_001 es NON-stackable
  - Las promos stackable se eliminan cuando hay non-stackable
- **Exclusiones verificadas**:
  - No hay categorías "promocionales" ni "liquidacion" ✓
- **Cálculo**: 12% × $320,000 = $38,400

---

## CASO 6: Temporada SIEMBRA con categorías relevantes

### Entrada
```json
{
  "client": {
    "id": "CLI-006",
    "name": "Rancho El Progreso",
    "segment": "RECURRENTE"
  },
  "quote": {
    "id": "QUO-006",
    "currency": "MXN",
    "subtotal": 280000,
    "tax": 44800,
    "total": 324800,
    "items": [
      {
        "productId": "PROD-070",
        "name": "Sembradora Precision 4 surcos",
        "category": "sembradoras",
        "qty": 1,
        "unitPrice": 180000,
        "lineTotal": 180000
      },
      {
        "productId": "PROD-071",
        "name": "Fertilizadora Granular",
        "category": "fertilizadoras",
        "qty": 1,
        "unitPrice": 100000,
        "lineTotal": 100000
      }
    ],
    "createdAt": "2025-04-01T08:00:00Z"
  },
  "context": {
    "season": "siembra",
    "channel": "in_person",
    "paymentMethod": "transfer"
  }
}
```

### Salida Esperada
```json
{
  "appliedPromotions": [
    {
      "promoId": "PROMO_RECURRENTE_001",
      "name": "Lealtad Recurrente 3%",
      "discountAmount": 8400,
      "discountPercent": 3.0
    },
    {
      "promoId": "PROMO_SIEMBRA_001",
      "name": "Temporada Siembra - Sembradoras",
      "discountAmount": 11200,
      "discountPercent": 4.0
    },
    {
      "promoId": "PROMO_SIEMBRA_002",
      "name": "Bundle Siembra Completo",
      "discountAmount": 8400,
      "discountPercent": 3.0
    },
    {
      "promoId": "PROMO_PAGO_CASH_001",
      "name": "Descuento Pago Contado",
      "discountAmount": 5600,
      "discountPercent": 2.0
    }
  ],
  "discountTotal": 33600,
  "discountPercent": 12.0,
  "nonMonetaryBenefits": [
    {
      "service": "calibracion_siembra",
      "description": "Calibración de sembradora y fertilizadora en campo (incluye técnico)",
      "estimatedValue": 12000
    }
  ],
  "nonMonetaryValue": 12000,
  "finalSubtotal": 246400,
  "finalTotal": 285824,
  "savings": 51176
}
```

### Explicación
- **Múltiples promos stackables se acumulan**:
  1. Lealtad 3% ($8,400) - stackGroup: DESC_LEALTAD
  2. Temporada siembra 4% ($11,200) - stackGroup: TEMPORADA
  3. Bundle siembra 3% ($8,400) - sin stackGroup
  4. Pago contado 2% ($5,600) - stackGroup: PAGO
- **Por qué aplican todas**:
  - Todas son `stackable: true`
  - Están en diferentes stackGroups (o sin grupo)
  - Cumplen todas sus condiciones
- **Bundle siembra requiere**:
  - `categoriesRequireAll: ["sembradoras", "fertilizadoras"]` ✓
  - `minCategoriesCount: 2` ✓
  - `seasons: ["siembra"]` ✓ (contexto indica siembra)
- **Beneficio adicional**: Calibración en campo ($12,000 valor)
- **Descuento total**: 12% = $33,600
- **Ahorro total** (monetario + no monetario): $45,600

---

## Matriz de Validación

| Regla | Caso 1 | Caso 2 | Caso 3 | Caso 4 | Caso 5 | Caso 6 |
|-------|--------|--------|--------|--------|--------|--------|
| PROMO_NUEVO_001 | ✓ | - | - | - | - | - |
| PROMO_NUEVO_002 | ✗ | - | - | - | - | - |
| PROMO_RECURRENTE_001 | - | ✓ | - | - | - | ✓ |
| PROMO_RECURRENTE_002 | - | ✓ | - | - | - | ✗ |
| PROMO_MAYORISTA_001 | - | - | ✓ | - | - | - |
| PROMO_MAYORISTA_002 | - | - | ✓ | - | - | - |
| PROMO_GOBIERNO_001 | - | - | - | ✓ | - | - |
| PROMO_GOBIERNO_002 | - | - | - | ✓ | - | - |
| PROMO_DISTRIBUIDOR_001 | - | - | - | - | ✓ | - |
| PROMO_DISTRIBUIDOR_002 | - | - | - | - | ✗ | - |
| PROMO_SIEMBRA_001 | - | - | - | - | - | ✓ |
| PROMO_SIEMBRA_002 | - | - | - | - | - | ✓ |
| PROMO_PAGO_CASH_001 | - | - | - | - | - | ✓ |

Leyenda: ✓ = Aplica | ✗ = No aplica (condición no cumplida) | - = No evaluada (segmento diferente)

---

## Notas de Implementación

### Orden de Evaluación
1. Filtrar promociones activas y dentro de vigencia
2. Ordenar por prioridad descendente
3. Evaluar condiciones (AND lógico)
4. Resolver stackability:
   - Non-stackable excluye a stackables
   - Mismo stackGroup = mutuamente excluyentes
5. Calcular descuentos con topes
6. Generar razones de auditoría

### Protección de Margen
- Mayorista: tope 8% máximo
- Distribuidor: tope 12% máximo
- Gobierno: 0% descuento (solo servicios)
- Bienvenida: tope $25,000

### Trazabilidad
Cada promoción aplicada genera una razón interpolada que explica:
- Qué promoción se aplicó
- Por qué (condiciones cumplidas)
- Cuánto descuento (porcentaje y monto)
- Topes aplicados si corresponde
