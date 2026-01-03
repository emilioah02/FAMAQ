/**
 * Motor de Promociones FAMAQ - Implementación n8n Function Node
 * Versión: 1.0
 *
 * Este script evalúa reglas de promoción de forma determinística.
 * Diseñado para ejecutarse en un Function Node de n8n.
 *
 * ENTRADA ESPERADA (en $input.all()[0].json):
 * - promotionsJson: string JSON con las reglas (o ya parseado)
 * - client: { id, name, segment, location?, tags[]? }
 * - quote: { id, currency, subtotal, tax, total, items[], createdAt }
 * - context?: { season?, channel?, paymentMethod? }
 *
 * SALIDA:
 * - Objeto PromotionResult con descuentos, beneficios y razones
 */

// ============================================================================
// FUNCIÓN PRINCIPAL - COPIAR DESDE AQUÍ PARA n8n FUNCTION NODE
// ============================================================================

/**
 * Evalúa promociones para un input dado
 * @param {Object} input - Entrada con client, quote, context
 * @param {Array} promotions - Lista de reglas de promoción
 * @param {Date} evaluationDate - Fecha para evaluar vigencias
 * @returns {Object} Resultado con descuentos y beneficios
 */
function evaluatePromotions(input, promotions, evaluationDate = new Date()) {
  const { client, quote, context = {} } = input;

  // 1. Preparar datos derivados
  const derivedData = prepareDerivedData(quote);

  // 2. Filtrar promociones activas y vigentes
  const activePromos = filterActiveAndValid(promotions, evaluationDate);

  // 3. Evaluar condiciones y obtener elegibles
  const eligiblePromos = activePromos.filter(p =>
    checkConditions(p.conditions, client, quote, context, derivedData)
  );

  if (eligiblePromos.length === 0) {
    return createEmptyResult(quote);
  }

  // 4. Resolver conflictos de stackability
  const applicablePromos = resolveStackability(eligiblePromos, input, derivedData);

  // 5. Calcular descuentos y beneficios
  return calculateResults(applicablePromos, input, derivedData);
}

/**
 * Prepara datos derivados de la cotización
 */
function prepareDerivedData(quote) {
  const categoriesMix = {};
  let totalQty = 0;

  for (const item of quote.items) {
    categoriesMix[item.category] = (categoriesMix[item.category] || 0) + item.lineTotal;
    totalQty += item.qty;
  }

  return {
    categoriesMix,
    categoriesPresent: Object.keys(categoriesMix),
    totalQty
  };
}

/**
 * Filtra promociones activas y dentro de vigencia
 */
function filterActiveAndValid(promotions, evaluationDate) {
  return promotions
    .filter(p => p.active)
    .filter(p => isValidOn(p.validity, evaluationDate))
    .sort((a, b) => b.priority - a.priority); // Mayor prioridad primero
}

/**
 * Verifica si una promoción está vigente en una fecha
 */
function isValidOn(validity, date) {
  if (!validity) return true;

  if (validity.startDate) {
    const start = new Date(validity.startDate);
    if (date < start) return false;
  }

  if (validity.endDate) {
    const end = new Date(validity.endDate);
    end.setDate(end.getDate() + 1); // Incluir el día completo
    if (date > end) return false;
  }

  if (validity.daysOfWeek && validity.daysOfWeek.length > 0) {
    const dayOfWeek = date.getDay();
    if (!validity.daysOfWeek.includes(dayOfWeek)) return false;
  }

  return true;
}

/**
 * Verifica todas las condiciones de una promoción (AND lógico)
 */
function checkConditions(cond, client, quote, context, derived) {
  if (!cond) return true;

  // --- Condiciones de segmento ---
  if (cond.segments && cond.segments.length > 0) {
    if (!cond.segments.includes(client.segment)) return false;
  }

  if (cond.segmentsExclude && cond.segmentsExclude.length > 0) {
    if (cond.segmentsExclude.includes(client.segment)) return false;
  }

  // --- Condiciones de tags ---
  const clientTags = client.tags || [];

  if (cond.tagsInclude && cond.tagsInclude.length > 0) {
    if (!cond.tagsInclude.some(tag => clientTags.includes(tag))) return false;
  }

  if (cond.tagsRequireAll && cond.tagsRequireAll.length > 0) {
    if (!cond.tagsRequireAll.every(tag => clientTags.includes(tag))) return false;
  }

  // --- Condiciones de monto ---
  if (cond.minSubtotal != null && quote.subtotal < cond.minSubtotal) return false;
  if (cond.maxSubtotal != null && quote.subtotal > cond.maxSubtotal) return false;
  if (cond.minTotal != null && quote.total < cond.minTotal) return false;

  // --- Condiciones de cantidad ---
  if (cond.minQty != null && derived.totalQty < cond.minQty) return false;
  if (cond.minLineItems != null && quote.items.length < cond.minLineItems) return false;

  // --- Condiciones de categorías ---
  if (cond.categoriesInclude && cond.categoriesInclude.length > 0) {
    if (!cond.categoriesInclude.some(cat => derived.categoriesPresent.includes(cat))) {
      return false;
    }
  }

  if (cond.categoriesRequireAll && cond.categoriesRequireAll.length > 0) {
    if (!cond.categoriesRequireAll.every(cat => derived.categoriesPresent.includes(cat))) {
      return false;
    }
  }

  if (cond.categoriesExclude && cond.categoriesExclude.length > 0) {
    if (cond.categoriesExclude.some(cat => derived.categoriesPresent.includes(cat))) {
      return false;
    }
  }

  if (cond.minCategoriesCount != null) {
    if (derived.categoriesPresent.length < cond.minCategoriesCount) return false;
  }

  // --- Condiciones de productos ---
  if (cond.productsInclude && cond.productsInclude.length > 0) {
    const productIds = quote.items.map(i => i.productId);
    if (!cond.productsInclude.some(pid => productIds.includes(pid))) return false;
  }

  if (cond.productsExclude && cond.productsExclude.length > 0) {
    const productIds = quote.items.map(i => i.productId);
    if (cond.productsExclude.some(pid => productIds.includes(pid))) return false;
  }

  // --- Condiciones de contexto ---
  if (cond.seasons && cond.seasons.length > 0) {
    if (context.season && !cond.seasons.includes(context.season)) return false;
  }

  if (cond.channels && cond.channels.length > 0) {
    if (context.channel && !cond.channels.includes(context.channel)) return false;
  }

  if (cond.paymentMethods && cond.paymentMethods.length > 0) {
    if (context.paymentMethod && !cond.paymentMethods.includes(context.paymentMethod)) {
      return false;
    }
  }

  // --- Condiciones de ubicación ---
  if (cond.locationsInclude && cond.locationsInclude.length > 0) {
    if (client.location && !cond.locationsInclude.includes(client.location)) return false;
  }

  if (cond.locationsExclude && cond.locationsExclude.length > 0) {
    if (client.location && cond.locationsExclude.includes(client.location)) return false;
  }

  return true;
}

/**
 * Resuelve conflictos de stackability entre promociones
 */
function resolveStackability(eligiblePromos, input, derived) {
  const result = [];
  const usedStackGroups = new Set();
  let hasNonStackable = false;
  let bestNonStackable = null;

  for (const promo of eligiblePromos) {
    // Caso 1: Ya hay una non-stackable aplicada
    if (hasNonStackable) {
      if (!promo.stackable) {
        const currentBenefit = estimateBenefit(promo, input, derived);
        const bestBenefit = estimateBenefit(bestNonStackable, input, derived);

        if (currentBenefit > bestBenefit) {
          const idx = result.indexOf(bestNonStackable);
          if (idx > -1) result.splice(idx, 1);
          bestNonStackable = promo;
          result.push(promo);
        }
      }
      continue;
    }

    // Caso 2: Verificar grupo de exclusión mutua
    if (promo.stackGroup) {
      if (usedStackGroups.has(promo.stackGroup)) continue;
      usedStackGroups.add(promo.stackGroup);
    }

    // Caso 3: Esta es non-stackable
    if (!promo.stackable) {
      hasNonStackable = true;
      bestNonStackable = promo;
      // Limpiar promos stackables previas
      for (let i = result.length - 1; i >= 0; i--) {
        if (result[i].stackable) result.splice(i, 1);
      }
    }

    result.push(promo);
  }

  return result;
}

/**
 * Estima el beneficio monetario de una promoción
 */
function estimateBenefit(promo, input, derived) {
  let benefit = 0;
  const benefits = promo.benefits || {};

  if (benefits.percentOff != null) {
    let base = input.quote.subtotal;
    if (benefits.percentOffCategories && benefits.percentOffCategories.length > 0) {
      base = calculateCategoryTotal(benefits.percentOffCategories, derived.categoriesMix);
    }
    benefit = base * (benefits.percentOff / 100);
  }

  if (benefits.amountOff != null) {
    benefit += benefits.amountOff;
  }

  if (benefits.volumeDiscount && benefits.volumeDiscount.tiers) {
    const tier = getApplicableTier(benefits.volumeDiscount.tiers, derived.totalQty);
    if (tier) {
      benefit = input.quote.subtotal * (tier.percentOff / 100);
    }
  }

  // Aplicar topes
  const limits = promo.limits || {};
  if (limits.maxDiscountAmount != null && benefit > limits.maxDiscountAmount) {
    benefit = limits.maxDiscountAmount;
  }
  if (limits.maxDiscountPercent != null) {
    const maxByPercent = input.quote.subtotal * (limits.maxDiscountPercent / 100);
    if (benefit > maxByPercent) benefit = maxByPercent;
  }

  return benefit;
}

/**
 * Obtiene el tier aplicable para una cantidad
 */
function getApplicableTier(tiers, qty) {
  const sorted = [...tiers].sort((a, b) => b.minQty - a.minQty);
  for (const tier of sorted) {
    if (qty >= tier.minQty) return tier;
  }
  return null;
}

/**
 * Calcula el total para un conjunto de categorías
 */
function calculateCategoryTotal(categories, categoriesMix) {
  let total = 0;
  for (const cat of categories) {
    total += categoriesMix[cat] || 0;
  }
  return total;
}

/**
 * Calcula los resultados finales
 */
function calculateResults(applicablePromos, input, derived) {
  let discountTotal = 0;
  const appliedDetails = [];
  const nonMonetaryBenefits = [];
  const reasons = [];

  for (const promo of applicablePromos) {
    let promoDiscount = 0;
    let appliedPercent = null;

    const benefits = promo.benefits || {};

    // Calcular descuento porcentual
    if (benefits.percentOff != null) {
      let baseForPercent = input.quote.subtotal;
      if (benefits.percentOffCategories && benefits.percentOffCategories.length > 0) {
        baseForPercent = calculateCategoryTotal(
          benefits.percentOffCategories,
          derived.categoriesMix
        );
      }
      promoDiscount = baseForPercent * (benefits.percentOff / 100);
      appliedPercent = benefits.percentOff;
    }

    // Calcular descuento fijo
    if (benefits.amountOff != null) {
      promoDiscount += benefits.amountOff;
    }

    // Calcular descuento por volumen
    if (benefits.volumeDiscount && benefits.volumeDiscount.tiers) {
      const tier = getApplicableTier(benefits.volumeDiscount.tiers, derived.totalQty);
      if (tier) {
        promoDiscount = input.quote.subtotal * (tier.percentOff / 100);
        appliedPercent = tier.percentOff;
      }
    }

    // Aplicar topes
    const limits = promo.limits || {};
    if (limits.maxDiscountAmount != null && promoDiscount > limits.maxDiscountAmount) {
      promoDiscount = limits.maxDiscountAmount;
    }
    if (limits.maxDiscountPercent != null) {
      const maxByPercent = input.quote.subtotal * (limits.maxDiscountPercent / 100);
      if (promoDiscount > maxByPercent) promoDiscount = maxByPercent;
    }

    discountTotal += promoDiscount;

    // Procesar beneficios no monetarios
    if (benefits.freeServices && benefits.freeServices.length > 0) {
      nonMonetaryBenefits.push(...benefits.freeServices);
    }

    // Generar razón de auditoría
    const reason = interpolateTemplate(
      promo.audit?.reasonTemplate || promo.name,
      input,
      derived,
      promoDiscount,
      appliedPercent
    );
    reasons.push(reason);

    appliedDetails.push({
      promoId: promo.id,
      name: promo.name,
      discountAmount: promoDiscount,
      discountPercent: input.quote.subtotal > 0
        ? (promoDiscount / input.quote.subtotal) * 100
        : 0,
      reason,
      messageTemplate: benefits.messageTemplate || null
    });
  }

  // Calcular totales finales
  const finalSubtotal = input.quote.subtotal - discountTotal;
  const taxRate = input.quote.subtotal > 0
    ? input.quote.tax / input.quote.subtotal
    : 0;
  const finalTax = finalSubtotal * taxRate;
  const finalTotal = finalSubtotal + finalTax;

  const nonMonetaryValue = nonMonetaryBenefits.reduce(
    (sum, b) => sum + (b.estimatedValue || 0),
    0
  );

  return {
    appliedPromotions: appliedDetails,
    discountTotal,
    discountPercent: input.quote.subtotal > 0
      ? (discountTotal / input.quote.subtotal) * 100
      : 0,
    nonMonetaryBenefits,
    nonMonetaryValue,
    finalSubtotal,
    finalTax,
    finalTotal,
    originalTotal: input.quote.total,
    savings: (input.quote.total - finalTotal) + nonMonetaryValue,
    reasons,
    breakdown: {
      byPromo: appliedDetails,
      summary: {
        monetaryDiscount: discountTotal,
        nonMonetaryValue,
        totalBenefit: discountTotal + nonMonetaryValue
      }
    },
    evaluatedAt: new Date().toISOString()
  };
}

/**
 * Crea resultado vacío cuando no hay promociones aplicables
 */
function createEmptyResult(quote) {
  return {
    appliedPromotions: [],
    discountTotal: 0,
    discountPercent: 0,
    nonMonetaryBenefits: [],
    nonMonetaryValue: 0,
    finalSubtotal: quote.subtotal,
    finalTax: quote.tax,
    finalTotal: quote.total,
    originalTotal: quote.total,
    savings: 0,
    reasons: ['No se encontraron promociones aplicables'],
    breakdown: {
      byPromo: [],
      summary: {
        monetaryDiscount: 0,
        nonMonetaryValue: 0,
        totalBenefit: 0
      }
    },
    evaluatedAt: new Date().toISOString()
  };
}

/**
 * Interpola variables en el template de razón
 */
function interpolateTemplate(template, input, derived, discountAmount, percentOff) {
  const replacements = {
    '{segment}': input.client.segment,
    '{subtotal}': input.quote.subtotal.toFixed(2),
    '{total}': input.quote.total.toFixed(2),
    '{qty}': derived.totalQty.toString(),
    '{categoriesCount}': derived.categoriesPresent.length.toString(),
    '{percent}': (percentOff || 0).toFixed(1),
    '{amount}': discountAmount.toFixed(2),
    '{season}': input.context?.season || 'N/A',
    '{channel}': input.context?.channel || 'N/A',
    '{paymentMethod}': input.context?.paymentMethod || 'N/A'
  };

  let result = template;
  for (const [key, value] of Object.entries(replacements)) {
    result = result.split(key).join(value);
  }
  return result;
}

// ============================================================================
// CÓDIGO PARA n8n FUNCTION NODE
// ============================================================================

/**
 * INSTRUCCIONES PARA n8n:
 *
 * 1. Crear un workflow con los siguientes nodos:
 *    - Trigger (Webhook, Schedule, etc.)
 *    - Read Binary File (lee promotions.json)
 *    - Function Node (con este código)
 *
 * 2. En el nodo "Read Binary File":
 *    - File Path: ./output/rules/promotions.json
 *
 * 3. En el nodo previo al Function, asegurarse de pasar:
 *    - promotionsJson: contenido del archivo JSON
 *    - client: datos del cliente
 *    - quote: datos de la cotización
 *    - context: contexto opcional
 *
 * 4. Copiar TODO el código de las funciones arriba + el código abajo
 *    en el Function Node.
 */

// Para n8n Function Node, usar este código:
// (Descomenta las líneas siguientes cuando copies a n8n)

/*
// Obtener datos de entrada
const inputData = $input.all()[0].json;

// Parsear promociones si vienen como string
let promotions;
if (typeof inputData.promotionsJson === 'string') {
  const parsed = JSON.parse(inputData.promotionsJson);
  promotions = parsed.promotions;
} else if (Array.isArray(inputData.promotionsJson)) {
  promotions = inputData.promotionsJson;
} else if (inputData.promotionsJson?.promotions) {
  promotions = inputData.promotionsJson.promotions;
} else {
  throw new Error('No se encontraron promociones válidas en la entrada');
}

// Preparar input para el motor
const promotionInput = {
  client: inputData.client,
  quote: inputData.quote,
  context: inputData.context || {}
};

// Evaluar promociones
const result = evaluatePromotions(promotionInput, promotions);

// Retornar resultado
return [{ json: result }];
*/

// ============================================================================
// EXPORTACIONES PARA USO COMO MÓDULO (Node.js)
// ============================================================================

// Si se usa como módulo Node.js (no en n8n)
if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    evaluatePromotions,
    prepareDerivedData,
    checkConditions,
    resolveStackability,
    calculateResults
  };
}
