// Motor de Promociones FAMAQ - Casos de Prueba
// Versión: 1.0
//
// Para ejecutar: dart test/promotions/promotion_engine_test.dart
// Requiere: flutter_test o package:test en dev_dependencies

import 'package:flutter_test/flutter_test.dart';
import 'package:famaq/domain/promotions/promotions.dart';

void main() {
  late List<Promotion> testPromotions;

  setUp(() {
    testPromotions = _createTestPromotions();
  });

  group('Motor de Promociones FAMAQ', () {
    // CASO 1: Cliente NUEVO con ticket bajo
    test('Caso 1: Cliente NUEVO con ticket bajo - aplica 5% bienvenida', () {
      final input = PromotionInput(
        client: const PromotionClient(
          id: 'CLI-001',
          name: 'Agricultor Nuevo',
          segment: 'NUEVO',
        ),
        quote: PromotionQuote(
          id: 'QUO-001',
          currency: 'MXN',
          subtotal: 75000,
          tax: 12000,
          total: 87000,
          items: [
            const QuoteItem(
              productId: 'PROD-001',
              name: 'Arado de Discos',
              category: 'preparacion_suelo',
              qty: 1,
              unitPrice: 75000,
              lineTotal: 75000,
            ),
          ],
          createdAt: DateTime(2025, 3, 15),
        ),
      );

      final engine = PromotionEngine(
        promotions: testPromotions,
        evaluationDate: DateTime(2025, 3, 15),
      );

      final result = engine.evaluate(input);

      expect(result.appliedPromotions.length, equals(1));
      expect(result.appliedPromotions[0].promoId, equals('PROMO_NUEVO_001'));
      expect(result.discountTotal, closeTo(3750, 0.01));
      expect(result.nonMonetaryBenefits, isEmpty);
    });

    // CASO 2: Cliente RECURRENTE con 2 categorías
    test('Caso 2: Cliente RECURRENTE - lealtad 3% + envío gratis', () {
      final input = PromotionInput(
        client: const PromotionClient(
          id: 'CLI-002',
          name: 'Productor Frecuente',
          segment: 'RECURRENTE',
        ),
        quote: PromotionQuote(
          id: 'QUO-002',
          currency: 'MXN',
          subtotal: 120000,
          tax: 19200,
          total: 139200,
          items: [
            const QuoteItem(
              productId: 'PROD-010',
              name: 'Fertilizadora Manual',
              category: 'fertilizadoras',
              qty: 2,
              unitPrice: 35000,
              lineTotal: 70000,
            ),
            const QuoteItem(
              productId: 'PROD-020',
              name: 'Kit de Repuestos',
              category: 'repuestos',
              qty: 5,
              unitPrice: 10000,
              lineTotal: 50000,
            ),
          ],
          createdAt: DateTime(2025, 6, 10),
        ),
      );

      final engine = PromotionEngine(
        promotions: testPromotions,
        evaluationDate: DateTime(2025, 6, 10),
      );

      final result = engine.evaluate(input);

      expect(result.appliedPromotions.length, equals(2));
      final promoIds = result.appliedPromotions.map((p) => p.promoId).toList();
      expect(promoIds, contains('PROMO_RECURRENTE_001'));
      expect(promoIds, contains('PROMO_RECURRENTE_002'));
      expect(result.discountTotal, closeTo(3600, 0.01));
      expect(result.nonMonetaryBenefits.length, equals(1));
      expect(result.nonMonetaryBenefits[0].service, equals('envio_gratis'));
    });

    // CASO 3: Cliente MAYORISTA con volumen alto
    test('Caso 3: Cliente MAYORISTA - descuento escalonado 8% + flete', () {
      final input = PromotionInput(
        client: const PromotionClient(
          id: 'CLI-003',
          name: 'Distribuidora Agrícola del Norte',
          segment: 'MAYORISTA',
        ),
        quote: PromotionQuote(
          id: 'QUO-003',
          currency: 'MXN',
          subtotal: 650000,
          tax: 104000,
          total: 754000,
          items: [
            const QuoteItem(
              productId: 'PROD-030',
              name: 'Aspersora Manual 20L',
              category: 'fumigacion',
              qty: 60,
              unitPrice: 8000,
              lineTotal: 480000,
            ),
            const QuoteItem(
              productId: 'PROD-031',
              name: 'Boquillas de Repuesto',
              category: 'repuestos',
              qty: 100,
              unitPrice: 1700,
              lineTotal: 170000,
            ),
          ],
          createdAt: DateTime(2025, 4, 20),
        ),
      );

      final engine = PromotionEngine(
        promotions: testPromotions,
        evaluationDate: DateTime(2025, 4, 20),
      );

      final result = engine.evaluate(input);

      // Mayorista aplica, flete también (stackable)
      expect(result.appliedPromotions.length, greaterThanOrEqualTo(1));
      expect(result.discountTotal, closeTo(52000, 0.01)); // 8% de 650,000
      expect(
        result.nonMonetaryBenefits.any((b) => b.service == 'flete_completo'),
        isTrue,
      );
    });

    // CASO 4: Cliente GOBIERNO (sin descuentos monetarios)
    test('Caso 4: Cliente GOBIERNO - solo beneficios no monetarios', () {
      final input = PromotionInput(
        client: const PromotionClient(
          id: 'CLI-004',
          name: 'Secretaría de Agricultura Estatal',
          segment: 'GOBIERNO',
        ),
        quote: PromotionQuote(
          id: 'QUO-004',
          currency: 'MXN',
          subtotal: 450000,
          tax: 72000,
          total: 522000,
          items: [
            const QuoteItem(
              productId: 'PROD-050',
              name: 'Tractor Compacto 45HP',
              category: 'tractores',
              qty: 1,
              unitPrice: 350000,
              lineTotal: 350000,
            ),
            const QuoteItem(
              productId: 'PROD-051',
              name: 'Implemento de Arrastre',
              category: 'implementos_arrastre',
              qty: 2,
              unitPrice: 50000,
              lineTotal: 100000,
            ),
          ],
          createdAt: DateTime(2025, 7, 5),
        ),
      );

      final engine = PromotionEngine(
        promotions: testPromotions,
        evaluationDate: DateTime(2025, 7, 5),
      );

      final result = engine.evaluate(input);

      // Gobierno: $0 descuento, pero sí servicios
      expect(result.discountTotal, equals(0));
      expect(result.nonMonetaryBenefits.length, greaterThanOrEqualTo(2));

      final services = result.nonMonetaryBenefits.map((b) => b.service).toList();
      expect(services, contains('capacitacion_operadores'));
      expect(services, contains('garantia_extendida'));
      expect(result.nonMonetaryValue, greaterThanOrEqualTo(55000));
    });

    // CASO 5: Cliente DISTRIBUIDOR (non-stackable)
    test('Caso 5: Cliente DISTRIBUIDOR - 12% base, excluye bundle', () {
      final input = PromotionInput(
        client: const PromotionClient(
          id: 'CLI-005',
          name: 'AgroSupply Distribuidora',
          segment: 'DISTRIBUIDOR',
        ),
        quote: PromotionQuote(
          id: 'QUO-005',
          currency: 'MXN',
          subtotal: 320000,
          tax: 51200,
          total: 371200,
          items: [
            const QuoteItem(
              productId: 'PROD-060',
              name: 'Sembradora Manual',
              category: 'sembradoras',
              qty: 5,
              unitPrice: 40000,
              lineTotal: 200000,
            ),
            const QuoteItem(
              productId: 'PROD-061',
              name: 'Fertilizadora 100L',
              category: 'fertilizadoras',
              qty: 3,
              unitPrice: 25000,
              lineTotal: 75000,
            ),
            const QuoteItem(
              productId: 'PROD-062',
              name: 'Herramientas Manuales',
              category: 'herramientas',
              qty: 15,
              unitPrice: 3000,
              lineTotal: 45000,
            ),
          ],
          createdAt: DateTime(2025, 5, 15),
        ),
      );

      final engine = PromotionEngine(
        promotions: testPromotions,
        evaluationDate: DateTime(2025, 5, 15),
      );

      final result = engine.evaluate(input);

      // Solo la promo base (non-stackable)
      final promoIds = result.appliedPromotions.map((p) => p.promoId).toList();
      expect(promoIds, contains('PROMO_DISTRIBUIDOR_001'));
      expect(result.discountTotal, closeTo(38400, 0.01)); // 12% de 320,000
    });

    // CASO 6: Temporada SIEMBRA con múltiples promos
    test('Caso 6: Temporada SIEMBRA - múltiples promos stackables', () {
      final input = PromotionInput(
        client: const PromotionClient(
          id: 'CLI-006',
          name: 'Rancho El Progreso',
          segment: 'RECURRENTE',
        ),
        quote: PromotionQuote(
          id: 'QUO-006',
          currency: 'MXN',
          subtotal: 280000,
          tax: 44800,
          total: 324800,
          items: [
            const QuoteItem(
              productId: 'PROD-070',
              name: 'Sembradora Precision 4 surcos',
              category: 'sembradoras',
              qty: 1,
              unitPrice: 180000,
              lineTotal: 180000,
            ),
            const QuoteItem(
              productId: 'PROD-071',
              name: 'Fertilizadora Granular',
              category: 'fertilizadoras',
              qty: 1,
              unitPrice: 100000,
              lineTotal: 100000,
            ),
          ],
          createdAt: DateTime(2025, 4, 1),
        ),
        context: const PromotionContext(
          season: 'siembra',
          channel: 'in_person',
          paymentMethod: 'transfer',
        ),
      );

      final engine = PromotionEngine(
        promotions: testPromotions,
        evaluationDate: DateTime(2025, 4, 1),
      );

      final result = engine.evaluate(input);

      // Múltiples promos stackables
      expect(result.discountTotal, greaterThan(0));
      expect(
        result.nonMonetaryBenefits.any((b) => b.service == 'calibracion_siembra'),
        isTrue,
      );
      expect(result.discountPercent, greaterThan(5)); // Al menos 5%
    });
  });
}

/// Crea promociones de prueba
List<Promotion> _createTestPromotions() {
  final promotionsJson = [
    {
      "id": "PROMO_NUEVO_001",
      "name": "Bienvenida Cliente Nuevo",
      "description": "Descuento de bienvenida",
      "active": true,
      "priority": 80,
      "stackable": false,
      "stackGroup": "DESC_BIENVENIDA",
      "conditions": {"segments": ["NUEVO"], "minSubtotal": 50000},
      "benefits": {"percentOff": 5},
      "limits": {"maxDiscountAmount": 25000, "maxDiscountPercent": 5},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Descuento bienvenida {percent}% para cliente {segment}"}
    },
    {
      "id": "PROMO_RECURRENTE_001",
      "name": "Lealtad Recurrente 3%",
      "description": "Descuento por lealtad",
      "active": true,
      "priority": 70,
      "stackable": true,
      "stackGroup": "DESC_LEALTAD",
      "conditions": {"segments": ["RECURRENTE"], "minSubtotal": 30000},
      "benefits": {"percentOff": 3},
      "limits": {"maxDiscountAmount": 50000},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Descuento lealtad {percent}% para {segment}"}
    },
    {
      "id": "PROMO_RECURRENTE_002",
      "name": "Envío Gratis Recurrente",
      "description": "Envío sin costo",
      "active": true,
      "priority": 65,
      "stackable": true,
      "conditions": {"segments": ["RECURRENTE"], "minSubtotal": 80000, "categoriesExclude": ["maquinaria_pesada"]},
      "benefits": {"freeServices": [{"service": "envio_gratis", "description": "Envío gratuito", "estimatedValue": 8000}]},
      "limits": {},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Envío gratis para {segment}"}
    },
    {
      "id": "PROMO_MAYORISTA_001",
      "name": "Volumen Mayorista",
      "description": "Descuento por volumen",
      "active": true,
      "priority": 90,
      "stackable": false,
      "stackGroup": "DESC_VOLUMEN",
      "conditions": {"segments": ["MAYORISTA"], "minSubtotal": 200000},
      "benefits": {"volumeDiscount": {"tiers": [{"minQty": 10, "percentOff": 4}, {"minQty": 25, "percentOff": 6}, {"minQty": 50, "percentOff": 8}]}},
      "limits": {"maxDiscountPercent": 8, "maxDiscountAmount": 150000},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Descuento volumen {percent}% para {segment} - {qty} unidades"}
    },
    {
      "id": "PROMO_MAYORISTA_002",
      "name": "Flete Mayorista",
      "description": "Flete gratuito",
      "active": true,
      "priority": 85,
      "stackable": true,
      "conditions": {"segments": ["MAYORISTA"], "minSubtotal": 500000},
      "benefits": {"freeServices": [{"service": "flete_completo", "description": "Flete nacional gratuito", "estimatedValue": 25000}]},
      "limits": {},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Flete gratis para {segment}"}
    },
    {
      "id": "PROMO_GOBIERNO_001",
      "name": "Gobierno - Capacitación",
      "description": "Beneficios para gobierno",
      "active": true,
      "priority": 95,
      "stackable": false,
      "stackGroup": "GOBIERNO_BENEFICIOS",
      "conditions": {"segments": ["GOBIERNO"], "minSubtotal": 100000},
      "benefits": {"freeServices": [{"service": "capacitacion_operadores", "description": "Capacitación", "estimatedValue": 20000}, {"service": "manual_personalizado", "description": "Manual institucional", "estimatedValue": 5000}]},
      "limits": {"maxDiscountAmount": 0, "maxDiscountPercent": 0},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Beneficios no monetarios para {segment}"}
    },
    {
      "id": "PROMO_GOBIERNO_002",
      "name": "Gobierno - Garantía",
      "description": "Garantía extendida",
      "active": true,
      "priority": 93,
      "stackable": true,
      "conditions": {"segments": ["GOBIERNO"], "minSubtotal": 300000, "categoriesInclude": ["tractores", "implementos_arrastre"]},
      "benefits": {"freeServices": [{"service": "garantia_extendida", "description": "Garantía 2 años", "estimatedValue": 35000}]},
      "limits": {},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Garantía extendida para {segment}"}
    },
    {
      "id": "PROMO_DISTRIBUIDOR_001",
      "name": "Precio Distribuidor",
      "description": "Descuento distribuidor",
      "active": true,
      "priority": 92,
      "stackable": false,
      "stackGroup": "DESC_DISTRIBUIDOR",
      "conditions": {"segments": ["DISTRIBUIDOR"], "minSubtotal": 100000, "categoriesExclude": ["promocionales"]},
      "benefits": {"percentOff": 12},
      "limits": {"maxDiscountPercent": 12, "maxDiscountAmount": 200000},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Descuento distribuidor {percent}% para {segment}"}
    },
    {
      "id": "PROMO_SIEMBRA_001",
      "name": "Temporada Siembra",
      "description": "Descuento siembra",
      "active": true,
      "priority": 85,
      "stackable": true,
      "stackGroup": "TEMPORADA",
      "conditions": {"seasons": ["siembra"], "minSubtotal": 80000, "categoriesInclude": ["sembradoras", "fertilizadoras"]},
      "benefits": {"percentOff": 4},
      "limits": {"maxDiscountPercent": 4, "maxDiscountAmount": 60000},
      "validity": {"startDate": "2025-03-01", "endDate": "2025-05-31"},
      "audit": {"reasonTemplate": "Descuento temporada {season}: {percent}%"}
    },
    {
      "id": "PROMO_SIEMBRA_002",
      "name": "Bundle Siembra",
      "description": "Combo siembra",
      "active": true,
      "priority": 82,
      "stackable": true,
      "conditions": {"seasons": ["siembra"], "minSubtotal": 200000, "categoriesRequireAll": ["sembradoras", "fertilizadoras"]},
      "benefits": {"percentOff": 3, "freeServices": [{"service": "calibracion_siembra", "description": "Calibración en campo", "estimatedValue": 12000}]},
      "limits": {"maxDiscountPercent": 3, "maxDiscountAmount": 40000},
      "validity": {"startDate": "2025-02-15", "endDate": "2025-05-15"},
      "audit": {"reasonTemplate": "Bundle siembra: {percent}% + calibración"}
    },
    {
      "id": "PROMO_PAGO_CASH_001",
      "name": "Pago Contado",
      "description": "Descuento contado",
      "active": true,
      "priority": 60,
      "stackable": true,
      "stackGroup": "PAGO",
      "conditions": {"paymentMethods": ["cash", "transfer"], "minSubtotal": 50000, "segmentsExclude": ["GOBIERNO"]},
      "benefits": {"percentOff": 2},
      "limits": {"maxDiscountPercent": 2, "maxDiscountAmount": 20000},
      "validity": {"startDate": "2025-01-01", "endDate": "2025-12-31"},
      "audit": {"reasonTemplate": "Descuento {percent}% por pago {paymentMethod}"}
    }
  ];

  return promotionsJson.map((json) => Promotion.fromJson(json)).toList();
}
