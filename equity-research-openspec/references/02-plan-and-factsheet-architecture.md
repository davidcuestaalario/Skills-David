# Etapas 2 y 3: Consolidación de la Verdad Única, Backlog Maestro y Pausa #1 (`Humans.md`)

> **Objetivo:** Transformar `01_financials.json` y los 4 extractos de la Etapa 1 en un contrato de datos inmutable (`01_Fact_Sheet_Financiero.md`), personalizar `00_Backlog_Maestro.md`, validar determinísticamente el plan y detenerse obligatoriamente en la **Pausa #1** presentando `Humans.md` al humano.

---

## 1. Etapa 2: Construcción de los Documentos de Planificación

### Paso 2.1 — Consolidar `01_Fact_Sheet_Financiero.md` (La Verdad Única)
Usa [template-fact-sheet.md](../resources/template-fact-sheet.md) y rellénalo combinando `01_financials.json` y `00_Inputs/extractos/*.md`:
1. **Unidad monetaria única y explícita** (`USD millones` o `EUR millones`). **Prohibido** usar el falso amigo "billones" para miles de millones.
2. **Puente YTD / Último Trimestre (`2B`) y KPIs Operativos (`3B`):** Completa siempre la evolución desde el último `10-K` hasta el último `10-Q`/Semestral disponible (incluyendo spin-offs o cambios de perímetro recientes y el guidance oficial del ejercicio en curso) y los KPIs operativos propios del negocio.
3. **Adaptación Sectorial (si aplica):** Si la empresa es un **Banco, Aseguradora o REIT**, aplica las equivalencias de métricas del **Apartado 4** de [05-quality-standards-and-sources.md](./05-quality-standards-and-sources.md) y déjalo indicado explícitamente en la nota de la Sección 2 del Fact Sheet.
4. **Cero huecos silenciosos:** Todo dato no confirmado en fuentes oficiales debe figurar como `Dato no disponible en la documentación oficial` y listarse en la Sección 7 (**Gaps de Datos**) para consulta en la Pausa #1.

### Paso 2.2 — Personalizar `00_Backlog_Maestro.md`
Usa [template-master-backlog.md](../resources/template-master-backlog.md):
* Marca con `[x]` las Tareas `0.1` a `0.5` ya completadas.
* En cada tarea de los Capítulos `0` a `6`, sustituye `{{ANGULOS_CAP_X}}` por **2-4 preguntas o ángulos concretos de esta compañía** descubiertos en los extractos (evitando instrucciones genéricas).
* Respeta la secuencia de bloques:
  * **Lote 1 (3 en paralelo):** Cap. 0 (Negocio) + Cap. 1 (Cuantitativo) + Cap. 2 (Balance).
  * **Lote 2A (2 en paralelo):** Cap. 3 (Moat y Mapa Competitivo) + Cap. 4 (Capital Allocation y Directiva).
  * **Lote 2B (1 secuencial — Abogado del Diablo):** Cap. 5 (Pre-Mortem), que lee en modo solo lectura los borradores `Cap_00..04` ya escritos para atacar frontalmente las hipótesis alcistas de la tesis.
  * **Lote 3 (tras Pausa #2):** `compute_valuation.py` + Cap. 6 (Valoración).
  * **Lote 4:** `audit-analysis.ps1` + Subagente Auditor + `03_Sintesis_Y_Veredicto.md` + `assemble-final-report.ps1`.

### Paso 2.3 — Redactar `Humans.md` (Exclusivo para el Humano)
Usa [template-humans.md](../resources/template-humans.md) (ningún subagente lo leerá; máximo ~1 página):
1. **Inventario de Fuentes Conseguidas vs Faltantes.**
2. **Foto Rápida Financiera + Puente YTD/Guidance** (para que el humano detecte de un vistazo si algún dato base está desfasado o incompleto).
3. **Los 3-5 Ejes / Debates Clave de la Tesis.**
4. **Dudas de Enfoque o Documentos Opcionales a Aportar** (p. ej. Transcript reciente o competidores específicos que quiera ver en el Mapa Competitivo).

### Paso 2.4 — Validación Determinista Obligatoria
Verifica también que en `01_Fact_Sheet_Financiero.md`, `Humans.md` y `00_Backlog_Maestro.md` no quede ningún placeholder `{{...}}` ejecutando:

```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/validate-analysis-plan.ps1" -AnalysisDir "<ruta-analisis>"
```

Si devuelve `exit 1`, corrige los errores antes de hablar con el humano.

---

## 2. Etapa 3: Pausa Obligatoria #1 (Human-in-the-Loop)

Cuando `validate-analysis-plan.ps1` devuelva `0 errores`:
1. **Detén cualquier lanzamiento de subagentes redactores.**
2. **Presenta el resumen al humano** enlazando `Humans.md`, `01_Fact_Sheet_Financiero.md` y `00_Backlog_Maestro.md`.
3. **Solicita permiso explícito** para iniciar los lotes de redacción (Etapa 4A) o espera los documentos/ajustes que el humano quiera aportar.
