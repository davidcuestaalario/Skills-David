# Resumen Ejecutivo para el Humano Decisor — {{NOMBRE_DEL_PLAN}}

> **[!CAUTION] DOCUMENTO EXCLUSIVO PARA LECTURA HUMANA**
> Ningún subagente explorador ni subagente programador tiene permiso para leer este fichero. Su propósito es presentar al humano decisor una síntesis clara de los obstáculos identificados, las decisiones arquitectónicas adoptadas y la estrategia de ejecución antes de autorizar su inicio.

---

## 1. Objetivo General del Plan
- **Qué vamos a construir / mejorar:** <Explicación de 2-3 líneas en lenguaje claro>.
- **Valor aportado:** <Por qué este enfoque resuelve el problema de forma limpia, mantenible y escalable>.

---

## 2. Principales Obstáculos Identificados y Cómo se han Abordado

| # | Obstáculo / Riesgo / Radio de Impacto Detectado | Solución Adoptada en el Plan |
| :- | :--- | :--- |
| **1** | <Ej. Cambio de firma en servicio core que afectaría a 3 tests legados> | <Ej. Sobrecarga retrocompatible + inclusión de los 3 tests consumidores en el Bloque 2> |
| **2** | <Ej. Complejidad algorítmica o riesgo de acoplamiento entre capas> | <Ej. Aislamiento en un módulo puro con contrato inmutable y suite de tests dedicada> |

---

## 3. Decisiones de Diseño Acordadas
- **Decisión 1:** <Resumen de la decisión tomada con el humano>.
- **Decisión 2:** <Resumen de la decisión tomada con el humano>.

---

## 4. Estructura, Volumen y Propuesta de Ejecución
- **Total de Fases:** `<N>` fases modulares.
- **Total de Lotes Paralelos:** `<L>` lotes sin colisión de ficheros.
- **Total de Tareas Atómicas:** `<M>` tareas (`<P>` de implementación + `<T>` de tests unitarios + `<D>` de cierre/verificación), desglosadas en `<X>` tareas `[TIER: MECÁNICA]` y `<Y>` tareas `[TIER: LÓGICA]`.
- **Modo de Ejecución Propuesto:** `<Supervisado Lote a Lote (invoke_subagent) / Automatizado por Bloques (run_workflow)>` | **Uso de modelo rápido (`flash`) en tareas `MECÁNICA`:** `<Sí / No (usar inherit en todo)>`.

> **Estado:** ⏸️ **Esperando aprobación del Humano Decisor para iniciar la Etapa 4 (Ejecución por Lotes).**
