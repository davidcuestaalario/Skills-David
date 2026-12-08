# Informe de Fallos y Pendientes — {{NOMBRE_DEL_PLAN}}

> **[!WARNING] POLÍTICA ZERO-AUTO-FIX (SIN CORRECCIÓN AUTOMÁTICA EN CALIENTE)**
> Este documento ha sido generado por el Product Manager OpenSpec al finalizar la codificación de todos los lotes y ejecutar la verificación global única. Siguiendo la metodología OpenSpec, **no se ha modificado ningún fichero a ciegas para intentar parchear estos fallos**. Su objetivo es que el Humano Decisor revise el diagnóstico y elija la vía de resolución adecuada.

---

## 1. Resumen de la Verificación Global Final

| Suite Verificada | Comando Ejecutado | Estado | Resumen de Resultados |
| :--- | :--- | :--- | :--- |
| **Compilación / Build** | `<Comando ejecutado>` | `<✅ OK / ❌ FALLO>` | `<Ej. Build limpio en 1.4s>` |
| **Batería de Tests** | `<Comando ejecutado>` | `<✅ OK / ❌ FALLO>` | `<Ej. 210 ejecutados, 208 en verde, 2 fallos>` |

---

## 2. Catálogo Conciso de Fallos Detectados

### Fallo #1: `<Título Corto del Error o Test Fallido>`
- **Tarea Relacionada del Plan:** `Tarea <X.Y> (<Fase_X>)`
- **Fichero y Línea del Fallo:** `[NombreArchivo.ext](file:///ruta/absoluta/NombreArchivo.ext#L120)`
- **Fichero de Producción Implicado:** `[ModuloProduccion.ext](file:///ruta/absoluta/ModuloProduccion.ext#L85)`
- **Comando Exacto para Reproducir en Aislamiento:**
  `<comando exacto para reproducir únicamente este test o compilación>`
- **Error Reportado por Consola:**
  `<Extracto conciso de 1-3 líneas del error o aserción fallida>`
- **Causa Raíz Identificada (Diagnóstico sin tocar código):**
  <Explicación directa en 1-2 líneas de por qué se produce y qué ajuste exacto requeriría>.
- **Riesgo de Efecto Cascada:** `<BAJO (Aislado en 1 fichero/mock) | ALTO (Afecta lógica/contratos compartidos)>`

---

## 3. Recomendación de Resolución (Modelo Post-Informe de Dos Vías)

- **Vía Recomendada por el Product Manager:** `<VÍA A: MICRO-PARCHE QUIRÚRGICO AUTORIZADO | VÍA B: REPLANIFICACIÓN EN NUEVO PLAN (Plan_XX+1)>`
- **Justificación:**
  - *Elige Vía A solo si:* Todos los fallos son triviales y aislados (mocks desactualizados, imports, erratas puntuales) y corregirlos no altera contratos ni puede provocar otros fallos.
  - *Elige Vía B si:* Algún fallo requiere rediseñar lógica, cambiar contratos entre capas o entraña riesgo de introducir regresiones si se parchea rápido.
