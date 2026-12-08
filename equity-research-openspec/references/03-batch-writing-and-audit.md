# Etapas 4A, 4B y 4C: Redacción por Lotes Paralelos, Pausa #2 de Valoración y Auditoría Única Final

> **Objetivo:** Ejecutar los lotes paralelos de redacción (`1 Subagente = 1 Capítulo`) sin colisiones ni contradicciones, detenerse en la **Pausa #2** para validar con el humano los supuestos Bear/Base/Bull antes de calcular la valoración en Python, realizar una **auditoría final determinista + independiente** (`99_Informe_Auditoria_Y_Gaps.md`), y ensamblar el Informe Final comparable.

---

## 1. Etapa 4A: Bucle de Redacción por Lotes Paralelos (Capítulos 0 a 5)

Cuando el humano aprueba `Humans.md` (Pausa #1):

### Paso 1 — Consultar el siguiente lote con `get-next-batch.ps1`
```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/get-next-batch.ps1" -BacklogPath "<ruta-analisis>/00_Backlog_Maestro.md"
```

### Paso 2 — Lanzar los Subagentes Redactores del lote en paralelo
En un **mismo turno**, lanza 1 llamada a `invoke_subagent` (`TypeName: "self"`, `Model: "inherit"`) por cada tarea del lote activo (máximo 3-4 subagentes simultáneos), usando la plantilla correspondiente de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md):
* **Lote 1:**
  * `Cap_00_Modelo_Negocio.md` -> Plantilla 3 (Analista de Negocio y Estrategia)
  * `Cap_01_Auditoria_Cuantitativa.md` -> Plantilla 2 (Analista Cuantitativo y Balance)
  * `Cap_02_Solvencia_Balance.md` -> Plantilla 2 (Analista Cuantitativo y Balance)
* **Lote 2:**
  * `Cap_03_Foso_Competitivo.md` -> Plantilla 3 (Analista de Negocio y Estrategia)
  * `Cap_04_Capital_Allocation_Directiva.md` -> Plantilla 3 (Analista de Negocio y Estrategia)
  * `Cap_05_Riesgos_PreMortem.md` -> Plantilla 4 (Analista Pre-Mortem / Abogado del Diablo)

> **Reglas Anti-Colisión de la Etapa 4A:**
> * **File Scope Lock:** Cada subagente escribe **únicamente** su fichero en `Borradores/Cap_XX_*.md`.
> * **Prohibido editar `00_Backlog_Maestro.md` o `01_Fact_Sheet_Financiero.md`** por parte de los subagentes.
> * Tras lanzar los subagentes del lote, **detén tu turno** y espera sus bloques `[OPENSPEC_STATUS: COMPLETED]` o `[OPENSPEC_STATUS: BLOCKED]`.

### Paso 3 — Cierre del lote y gestión de bloqueos (`[OPENSPEC_STATUS: BLOCKED]`)
* Cuando todos los subagentes del lote devuelvan `[OPENSPEC_STATUS: COMPLETED]`, el Manager marca `[x]` las tareas del lote en `00_Backlog_Maestro.md` y avanza al siguiente lote.
* Si algún subagente devuelve `[OPENSPEC_STATUS: BLOCKED]`:
  1. **Dato ausente en extracto pero presente en `00_Inputs/`:** Lanza un extractor rápido (`flash`) puntual o consulta `INDEX_DOCUMENTOS.md`, actualiza el extracto y responde al subagente con `send_message`.
  2. **Dato inexistente en fuentes oficiales:** Instruye al subagente con `send_message` para dejar constancia literal de `Dato no disponible en la documentación oficial` y continuar.
  3. **Duda de enfoque o criterio de inversión:** Pausa y consulta al humano.

---

## 2. Etapa 4B: Pausa Obligatoria #2 (Supuestos de Valoración) y Capítulo 6

Una vez marcados `[x]` los Capítulos 0 a 5:

### Paso 1 — Presentar Propuesta de Supuestos Bear / Base / Bull al Humano (Pausa #2)
**Detén la ejecución y presenta al humano una tabla concisa** con la propuesta inicial conservadora de parámetros para `compute_valuation.py`, justificada en 1 línea por variable según lo hallado en los Capítulos 0-5 (ROIC, tasa de reinversión, crecimiento histórico, recompras, riesgos):

| Driver / Supuesto | Bear (Conservador) | Base (Prudente) | Bull (Optimista realista) | Referencia histórica / Justificación |
| :--- | :---: | :---: | :---: | :--- |
| Crecimiento Ingresos / FCF (5 años) | X% | Y% | Z% | CAGR 5A = ... / Reinvestment runway = ... |
| Crecimiento BPA anual (incl. recompras) | X% | Y% | Z% | Recompras netas medias = ... |
| Múltiplo P/E de salida (Año 5) | Nx | Mx | Kx | Media PER histórico propio 10A = ... |
| Múltiplo FCF de salida (Año 5) | Nx | Mx | Kx | ... |
| WACC (tasa de descuento DCF) | X% | Y% | Z% | Riesgo negocio + deuda neta = ... |
| Tasa crecimiento terminal (perpetuidad) | X% | Y% | Z% | ... |

*Pregunta explícitamente al humano:* *"¿Apruebas estos supuestos para calcular la valoración, o quieres ajustar algún parámetro (crecimiento, WACC, múltiplo de salida)?"*

### Paso 2 — Cálculo Determinista en Python + Redacción del Capítulo 6
Cuando el humano apruebe o ajuste los supuestos:
1. Guarda el JSON de supuestos aprobados en `<ruta-analisis>/02_valuation_assumptions.json`.
2. Ejecuta el script determinista de valoración (en sandbox, sin red):
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/compute_valuation.py" --financials "<ruta-analisis>/01_financials.json" --assumptions "<ruta-analisis>/02_valuation_assumptions.json" --out-json "<ruta-analisis>/02_valuation_results.json" --out-md "<ruta-analisis>/02_valuation_tables.md" --out-charts "<ruta-analisis>/Charts"
   ```
3. Lanza el Subagente de Valoración (**Plantilla 5** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md)) para redactar `Borradores/Cap_06_Valoracion.md` interpretando las tablas exactas de `02_valuation_tables.md` (sin recalcular nada a mano).
4. Al recibir `[OPENSPEC_STATUS: COMPLETED]`, marca `[x]` el Lote 3 en `00_Backlog_Maestro.md`.

---

## 3. Etapa 4C: Auditoría Única Final (`Fact-Check Gate`) y Ensamblado

```mermaid
flowchart TD
    A["Borradores Cap 0 a Cap 6 completados"] --> B["1. Ejecutar audit-analysis.ps1 (Validacion Determinista)"]
    B --> C["2. Lanzar Subagente Auditor Independiente (Plantilla 6)"]
    C --> D["Genera 99_Informe_Auditoria_Y_Gaps.md"]
    D --> E{"¿Hay errores CRITICOS (cifras contradictorias o alucinaciones)?"}
    E -- "SI" --> F["REGLA ZERO-SILENT-FIX: Detener y presentar 99_Informe_Auditoria_Y_Gaps.md al Humano"]
    E -- "NO (Solo advertencias menores o gaps documentados)" --> G["3. Manager ensambla Informe_Final_TICKER_YYYY-MM.md + Ficha Comparativa + Veredicto + KPIs a vigilar"]
    G --> H["4. Re-ejecutar audit-analysis.ps1 sobre el Informe Final y notificar al Humano"]
```

### Paso 1 — Auditoría Determinista en PowerShell
```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/audit-analysis.ps1" -AnalysisDir "<ruta-analisis>"
```
Comprueba automáticamente: presencia de los 7 capítulos, subsecciones obligatorias, existencia de los gráficos PNG referenciados, ausencia de placeholders `{{...}}`, detección del falso amigo `"billones"` referido a USD/EUR miles de millones, y densidad mínima de citas `[...]`.

### Paso 2 — Auditoría Independiente por Subagente (`Plantilla 6`)
Lanza el Subagente Auditor (`Model: "inherit"`) que lee `01_Fact_Sheet_Financiero.md`, `02_valuation_tables.md` y todos los `Borradores/Cap_*.md` para redactar `99_Informe_Auditoria_Y_Gaps.md` verificando:
1. **Cruce numérico:** Que ninguna cifra en los capítulos contradiga `01_Fact_Sheet_Financiero.md` ni `02_valuation_results.json`.
2. **Coherencia narrativa:** Que no haya contradicciones entre capítulos (ej. Cap. 3 dice "fuerte pricing power" mientras Cap. 1 muestra caída de 600 bps de margen bruto sin explicación).
3. **Control de sesgo y trazabilidad:** Afirmaciones relevantes sin cita o uso de fuentes secundarias sin etiqueta `[Fuente secundaria: ...]`.
4. **Lista consolidada de Gaps:** Todos los puntos marcados como `Dato no disponible en la documentación oficial`.

### Paso 3 — Decisión (`Zero-Silent-Fix`) y Ensamblado Final
* **Si hay errores CRÍTICOS:** No maquilles ni parchees a escondidas. Detente, presenta `99_Informe_Auditoria_Y_Gaps.md` al humano y solicita confirmación de corrección (qué capítulo corregir o qué dato oficial aportar).
* **Si 0 errores CRÍTICOS:** El Manager ensambla `<ruta-analisis>/Informe_Final_<TICKER>_<YYYY-MM>.md` siguiendo estrictamente [template-final-report.md](../resources/template-final-report.md):
  1. **Encabezado estándar + Ficha Comparativa Estandarizada (15 KPIs + Scorecard 1-5 por pilar)**.
  2. **Resumen Ejecutivo (Elevator Pitch + Tesis en 3 puntos)**.
  3. **Capítulos 0 a 6** ensamblados con enlaces relativos a `Charts/*.png` y homogeneidad de encabezados.
  4. **Capítulo 7: Veredicto Final (*Quality / Buy & Hold / Dividend Growth*) + Qué vigilar en los próximos 4 trimestres (3-5 KPIs concretos de confirmación o invalidación de tesis)**.
  5. **Anexo de Fuentes y Metodología** (incluyendo el resumen de gaps de `99_Informe_Auditoria_Y_Gaps.md`).
* Marca el 100% de `00_Backlog_Maestro.md` con `[x]` y entrega al humano los enlaces a `Informe_Final_<TICKER>_<YYYY-MM>.md` y `99_Informe_Auditoria_Y_Gaps.md`.
