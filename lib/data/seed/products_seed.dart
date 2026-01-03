/// Catálogo de productos FAMAQ para inicialización
/// Datos seed basados en las categorías reales de la empresa
library;

const List<Map<String, dynamic>> productsSeed = [
  // === PREPARACIÓN DEL TERRENO ===
  {
    'id': 'prod-001',
    'sku': 'FAM-PT-001',
    'name': 'Arado de Discos Reversible',
    'description':
        'Arado de discos para preparación primaria del suelo. Ideal para volteo y enterrado de residuos.',
    'category': 'preparacionTerreno',
    'basePrice': 85000.00,
    'features': [
      'Discos de alta resistencia',
      'Sistema reversible',
      'Ajuste hidráulico'
    ],
  },
  {
    'id': 'prod-002',
    'sku': 'FAM-PT-002',
    'name': 'Subsuelo de 5 Puntas',
    'description':
        'Subsuelo profundo para romper capas compactadas. Mejora la infiltración del agua.',
    'category': 'preparacionTerreno',
    'basePrice': 42000.00,
    'features': [
      'Puntas intercambiables',
      'Profundidad hasta 60cm',
      'Estructura reforzada'
    ],
  },
  {
    'id': 'prod-003',
    'sku': 'FAM-PT-003',
    'name': 'Rastra de Discos 24"',
    'description':
        'Rastra para desmenuzar terrones y preparar cama de siembra uniforme.',
    'category': 'preparacionTerreno',
    'basePrice': 65000.00,
    'features': [
      'Discos de 24 pulgadas',
      'Configuración en tándem',
      'Nivelación automática'
    ],
  },

  // === SIEMBRA ===
  {
    'id': 'prod-004',
    'sku': 'FAM-SI-001',
    'name': 'Sembradora de Precisión 6 Surcos',
    'description':
        'Sembradora neumática de precisión para granos. Siembra uniforme y dosificación exacta.',
    'category': 'siembra',
    'basePrice': 320000.00,
    'features': [
      'Dosificación neumática',
      '6 unidades de siembra',
      'Monitor de siembra incluido'
    ],
  },
  {
    'id': 'prod-005',
    'sku': 'FAM-SI-002',
    'name': 'Sembradora para Labranza Mínima',
    'description':
        'Sembradora directa sobre rastrojo. Conserva humedad y estructura del suelo.',
    'category': 'siembra',
    'basePrice': 285000.00,
    'features': [
      'Cuchillas cortarrastrojo',
      'Ruedas limitadoras',
      'Tolva de gran capacidad'
    ],
  },
  {
    'id': 'prod-006',
    'sku': 'FAM-SI-003',
    'name': 'Transplantadora Manual 2 Líneas',
    'description':
        'Transplantadora para hortalizas. Operación manual con alta eficiencia.',
    'category': 'siembra',
    'basePrice': 28000.00,
    'features': [
      'Ajuste de espaciamiento',
      'Bajo mantenimiento',
      'Operación con 2 personas'
    ],
  },

  // === FERTILIZACIÓN Y ASPERSIÓN ===
  {
    'id': 'prod-007',
    'sku': 'FAM-FA-001',
    'name': 'Aspersora de Tres Puntos 600L',
    'description':
        'Aspersora montada para aplicación de agroquímicos. Tanque de 600 litros.',
    'category': 'fertilizacionAspersion',
    'basePrice': 48000.00,
    'features': [
      'Bomba de pistones',
      'Barra de 12 metros',
      'Filtros de succión y línea'
    ],
  },
  {
    'id': 'prod-008',
    'sku': 'FAM-FA-002',
    'name': 'Fertilizadora Centrífuga 800kg',
    'description':
        'Fertilizadora de voleo para aplicación de granulados. Capacidad 800 kg.',
    'category': 'fertilizacionAspersion',
    'basePrice': 35000.00,
    'features': [
      'Distribución uniforme',
      'Ancho de trabajo 18m',
      'Accionamiento por TDF'
    ],
  },
  {
    'id': 'prod-009',
    'sku': 'FAM-FA-003',
    'name': 'Nebulizadora para Huertos',
    'description':
        'Nebulizador de alto volumen para frutales y viñedos. Cobertura total.',
    'category': 'fertilizacionAspersion',
    'basePrice': 72000.00,
    'features': [
      'Ventilador axial',
      'Tanque 1000L',
      'Boquillas antideriva'
    ],
  },

  // === COSECHA ===
  {
    'id': 'prod-010',
    'sku': 'FAM-CO-001',
    'name': 'Cosechadora de Forraje',
    'description':
        'Picadora de forraje para ensilaje. Corte fino y uniforme.',
    'category': 'cosecha',
    'basePrice': 180000.00,
    'features': [
      'Cuchillas de acero',
      'Regulación de largo de corte',
      'Tolva de descarga alta'
    ],
  },
  {
    'id': 'prod-011',
    'sku': 'FAM-CO-002',
    'name': 'Desgranadora de Maíz Estacionaria',
    'description':
        'Desgranadora eléctrica para maíz. Alta capacidad de procesamiento.',
    'category': 'cosecha',
    'basePrice': 45000.00,
    'features': [
      'Motor eléctrico 5HP',
      'Capacidad 2 ton/hora',
      'Bajo porcentaje de grano quebrado'
    ],
  },
  {
    'id': 'prod-012',
    'sku': 'FAM-CO-003',
    'name': 'Cabezal Maicero 4 Surcos',
    'description':
        'Cabezal para cosechadora. Corte y recolección eficiente de maíz.',
    'category': 'cosecha',
    'basePrice': 250000.00,
    'features': [
      'Cadenas reforzadas',
      'Rolos espigadores',
      'Adaptable a varias marcas'
    ],
  },

  // === POSTCOSECHA ===
  {
    'id': 'prod-013',
    'sku': 'FAM-PC-001',
    'name': 'Remolque Agrícola 8 Toneladas',
    'description':
        'Remolque basculante para transporte de granos y productos agrícolas.',
    'category': 'postcosecha',
    'basePrice': 95000.00,
    'features': [
      'Volteo hidráulico',
      'Piso reforzado',
      'Frenos neumáticos'
    ],
  },
  {
    'id': 'prod-014',
    'sku': 'FAM-PC-002',
    'name': 'Elevador de Cangilones',
    'description':
        'Elevador vertical para manejo de granos. Instalación en silos.',
    'category': 'postcosecha',
    'basePrice': 68000.00,
    'features': [
      'Capacidad 20 ton/hora',
      'Cangilones de plástico',
      'Motor incluido'
    ],
  },
  {
    'id': 'prod-015',
    'sku': 'FAM-PC-003',
    'name': 'Secadora de Granos Portátil',
    'description':
        'Secadora móvil para reducción de humedad en granos almacenados.',
    'category': 'postcosecha',
    'basePrice': 125000.00,
    'features': [
      'Quemador a gas LP',
      'Control de temperatura',
      'Capacidad 5 ton/batch'
    ],
  },
];
