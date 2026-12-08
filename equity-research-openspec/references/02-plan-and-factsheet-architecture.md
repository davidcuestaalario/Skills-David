# Etapas 2 y 3: Consolidación de la Verdad Única, Backlog Maestro y Pausa #1 (`Humans.md`)

> **Objetivo:** Transformar los datos de `01_financials.json` y los extractos de la Etapa 1 en un contrato de datos inmutable (`01_Fact_Sheet_Financiero.md`), planificar los lotes paralelos de redacción en `00_Backlog_Maestro.md`, validar el plan determinísticamente y detenerse obligatoriamente en la **Pausa #1** presentando `Humans.md` al humano.

---

## 1. Etapa 2: Construcción de los Documentos de Planificación

### Paso 2.1 — Consolidar `01_Fact_Sheet_Financiero.md` (La Verdad Única)
Usa la plantilla [template-fact-sheet.md](../resources/template-fact-sheet.md) y rellénala combinando:
* Las series 5-10 años y ratios calculados por `compute_financials_and_charts.py` (`01_financials.json`).
* Los datos complementarios extraídos de notas al pie por los Subagentes Extractores (`00_Inputs/extractos/*.md`), como segmentos, vencimientos de deuda, rating crediticio, SBC, insiders y guidance.

**Reglas inquebrantables del Fact Sheet:**
1. **Unidad monetaria única y explícita** (ej. `USD millones` o `EUR millones`). **Prohibido** usar el falso amigo español "billones" para referirse a miles de millones (`billions`).
2. **Etiqueta GAAP vs Non-GAAP** en cada fila de márgenes, EBIT, EPS y FCF.
3. **Cero huecos silenciosos:** Cualquier dato que no se haya podido confirmar en fuentes oficiales debe figurar como `Dato no disponible en la documentación oficial` y listarse en el bloque final de **Gaps de Datos** para que el humano decida si aportar un documento adicional en la Pausa #1.
4. Una vez validado en la Pausa #1, **`01_Fact_Sheet_Financiero.md` queda congelado**: ningún subagente redactor puede contradecirlo.

### Paso 2.2 — Rellenar `00_Backlog_Maestro.md` y Especificaciones por Capítulo
Usa [template-master-backlog.md](../resources/template-master-backlog.md) y [template-chapter-specs.md](../resources/template-chapter-specs.md):
* **No dejes instrucciones genéricas:** En cada tarea del backlog, añade **2-4 preguntas o ángulos específicos de esta empresa** descubiertos en la Etapa 1 (p. ej. en S&P Global: impacto del spin-off de Mobility y revisión estratégica de Capital IQ; en Adobe: erosión de seats vs créditos generativos Firefly).
* **Agrupación en Lotes Paralelos Seguros:**
  * **Bloque 1 — Redacción Analítica:**
    * *Lote 1 (3 tareas paralelas):* Cap. 0 (Modelo de Negocio y Sector) + Cap. 1 (Auditoría Cuantitativa) + Cap. 2 (Solvencia y Balance).
    * *Lote 2 (3 tareas paralelas):* Cap. 3 (Foso Competitivo y Mapa Competitivo) + Cap. 4 (Capital Allocation y Directiva) + Cap. 5 (Riesgos / Pre-Mortem).
  * **Bloque 2 — Pausa #2 y Valoración:**
    * *Lote 3 (secuencial tras Pausa #2):* Ejecución de `compute_valuation.py` + Redacción Cap. 6 (Valoración).
  * **Bloque 3 — Auditoría Única Final y Ensamblado:**
    * *Lote 4:* Ejecución de `audit-analysis.ps1` + Subagente Auditor (`99_Informe_Auditoria_Y_Gaps.md`) + Ensamblado de `Informe_Final_<TICKER>_<YYYY-MM>.md`.

### Paso 2.3 — Redactar `Humans.md` (Exclusivo para el Humano)
Usa [template-humans.md](../resources/template-humans.md). Recuerda que **ningún subagente leerá `Humans.md`**. Debe ser breve, ejecutivo y directo (máximo ~1 página):
1. **Inventario de Fuentes Conseguidas vs Faltantes:** Qué se descargó automáticamente (10-K, 10-Q, DEF 14A, XBRL 10 años, precios) y qué falta (p. ej. Earnings Transcript o Annual Report europeo).
2. **Foto Rápida Financiera:** 5-6 cifras clave congeladas en `01_Fact_Sheet_Financiero.md` para detectar al vuelo cualquier anomalía de parseo antes de redactar.
3. **Los 3-5 Ejes / Debates Clave de la Tesis:** Qué preguntas estratégicas concretas hemos detectado en los documentos oficiales que guiarán el análisis.
4. **Dudas de Enfoque o Datos a Aportar:** Si hay alguna ambigüedad (p. ej. competidores principales a incluir en el Mapa Competitivo, o si quieres subir el Transcript antes de redactar).

### Paso 2.4 — Validación Determinista Obligatoria
Ejecuta antes de hablar con el humano:

```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/validate-analysis-plan.ps1" -AnalysisDir "<ruta-analisis>"
```

Si devuelve errores (`exit 1`), corrígelos antes de pasar a la Etapa 3.

---

## 2. Etapa 3: Pausa Obligatoria #1 (Human-in-the-Loop)

Cuando `validate-analysis-plan.ps1` devuelva `0 errores`:

1. **Detén cualquier lanzamiento de subagentes redactores.**
2. **Presenta el estado al humano:**
   * Enlaza a `Humans.md`, `01_Fact_Sheet_Financiero.md` y `00_Backlog_Maestro.md`.
   * Resume en 4-6 viñetas: fuentes disponibles, gaps detectados (si falta algún Transcript o PDF que quiera aportar), foto financiera y ejes clave de la tesis.
   * **Solicita permiso explícito** para iniciar los Lotes Paralelos de Redacción (Etapa 4A) o para incorporar archivos/ajustes previos.
