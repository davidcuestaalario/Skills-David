# Etapas 4A, 4B y 4C: Redacción por Lotes, Abogado del Diablo, Pausa #2 y Ensamblado Determinista

> **Objetivo:** Ejecutar los lotes de redacción (`1 Subagente = 1 Capítulo`) culminando con el Abogado del Diablo (`Cap. 5`) sobre la tesis ya escrita, validar en la **Pausa #2** los supuestos Bear/Base/Bull antes de correr `compute_valuation.py`, superar el **`Fact-Check Gate`**, y ensamblar el Informe Final sin pérdida de texto ni gasto de tokens mediante `assemble-final-report.ps1`.

---

## 1. Etapa 4A: Redacción por Lotes + Abogado del Diablo (Capítulos 0 a 5)

Cuando el humano aprueba `Humans.md` (Pausa #1):

### Paso 1 — Consultar el siguiente lote con `get-next-batch.ps1`
```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/get-next-batch.ps1" -BacklogPath "<ruta-analisis>/00_Backlog_Maestro.md"
```

### Paso 2 — Ejecutar la secuencia de lotes del Bloque 1
Usa `invoke_subagent` (`TypeName: "self"`, `Model: "inherit"`) con las plantillas de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md):

1. **Lote 1 (3 subagentes en paralelo en el mismo turno):**
   * `Cap_00_Modelo_Negocio.md` -> Plantilla 3 (Analista Estratégico)
   * `Cap_01_Auditoria_Cuantitativa.md` -> Plantilla 2 (Analista Cuantitativo)
   * `Cap_02_Solvencia_Balance.md` -> Plantilla 2 (Analista Cuantitativo)
   *(Al terminar los 3, marca `[x]` el Lote 1 en `00_Backlog_Maestro.md`).*
2. **Lote 2A (2 subagentes en paralelo en el mismo turno):**
   * `Cap_03_Foso_Competitivo.md` -> Plantilla 3 (Analista Estratégico)
   * `Cap_04_Capital_Allocation_Directiva.md` -> Plantilla 3 (Analista Estratégico)
   *(Al terminar los 2, marca `[x]` el Lote 2A en `00_Backlog_Maestro.md`).*
3. **Lote 2B (1 subagente secuencial — Abogado del Diablo informado):**
   * `Cap_05_Riesgos_PreMortem.md` -> Plantilla 4 (Analista Pre-Mortem).
   * **Ventaja clave:** A diferencia de los lotes anteriores, este subagente **sí tiene permiso de solo lectura sobre `Borradores/Cap_00..04`** para atacar directamente los argumentos alcistas construidos en la tesis y evitar contradicciones narrativas antes de pasar a valoración.

> **Reglas Anti-Colisión y de Rutas de Gráficos:**
> * Cada subagente escribe **únicamente** su fichero en `Borradores/Cap_XX_*.md`.
> * En `Borradores/`, todas las imágenes se enlazan siempre con ruta relativa **`../Charts/<archivo>.png`** (`assemble-final-report.ps1` la convertirá automáticamente a `Charts/<archivo>.png` al ensamblar en la raíz).
> * Prohibido incluir `[OPENSPEC_STATUS: ...]` dentro del archivo `.md` (solo va en el mensaje final al Manager).

### Paso 3 — Gestión de bloqueos (`[OPENSPEC_STATUS: BLOCKED]`)
1. **Dato ausente en extracto pero presente en `00_Inputs/`:** Lanza un extractor puntual (`flash`), actualiza el extracto y desbloquea al subagente con `send_message`.
2. **Dato inexistente en fuentes oficiales:** Instruye con `send_message` para escribir `Dato no disponible en la documentación oficial` y continuar.
3. **Duda estratégica o de criterio:** Pausa y consulta al humano.

---

## 2. Etapa 4B: Pausa Obligatoria #2 (Supuestos de Valoración) y Capítulo 6

Una vez marcados `[x]` los Capítulos 0 a 5:

### Paso 1 — Presentar Propuesta de Supuestos Bear / Base / Bull al Humano (Pausa #2)
Elige la base de partida adecuada (último ejercicio cerrado `10-K` o cierre estimado/guidance del año en curso del Puente YTD `2B` si hubo spin-offs o fuerte variación YTD) y **detén la ejecución** presentando al humano esta tabla sincronizada 1 a 1 con `compute_valuation.py`:

| Parámetro para `compute_valuation.py` | Bear (Conservador) | Base (Prudente) | Bull (Optimista realista) | Referencia histórica / Justificación |
| :--- | :---: | :---: | :---: | :--- |
| **Base elegida (`BPA base` / `FCF base`)** | `{{BPA}}` / `{{FCF}}M` | `{{BPA}}` / `{{FCF}}M` | `{{BPA}}` / `{{FCF}}M` | Último FY o Guidance/TTM vigente |
| **Crecimiento FCF anual (5 años)** | X% | Y% | Z% | CAGR 5A = ... / Runway y riesgos Cap. 5 |
| **Crecimiento BPA anual (incl. recompras)** | X% | Y% | Z% | Recompras netas de SBC = ... |
| **Dividend Yield anual estimado (para TSR)** | X% | Y% | Z% | Yield actual y payout sobre FCF |
| **Múltiplo P/E de salida (Año 5)** | Nx | Mx | Kx | Media PER histórico propio = ... |
| **Múltiplo FCF de salida (Año 5)** | Nx | Mx | Kx | ... |
| **WACC (tasa de descuento DCF)** | X% | Y% | Z% | Solidez balance + ciclicidad |
| **Tasa crecimiento terminal Gordon ($g$)** | X% | Y% | Z% | Validación cruzada perpetuidad (< WACC) |

*Pregunta explícitamente al humano:* *"¿Apruebas estos supuestos para calcular la valoración en Python (incluyendo Reverse DCF, TSR con dividendo y doble control terminal), o deseas ajustar algún parámetro?"*

### Paso 2 — Ejecución de `compute_valuation.py` + Redacción del Capítulo 6
Cuando el humano apruebe o ajuste los supuestos:
1. Guarda `<ruta-analisis>/02_valuation_assumptions.json`.
2. Ejecuta `compute_valuation.py` (en sandbox, sin red):
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/compute_valuation.py" --financials "<ruta-analisis>/01_financials.json" --assumptions "<ruta-analisis>/02_valuation_assumptions.json" --out-json "<ruta-analisis>/02_valuation_results.json" --out-md "<ruta-analisis>/02_valuation_tables.md" --out-charts "<ruta-analisis>/Charts"
   ```
3. Lanza el Subagente de Valoración (**Plantilla 5**) para redactar `Borradores/Cap_06_Valoracion.md` usando las cifras exactas de `02_valuation_tables.md` (incluido el *Reverse DCF* para la subsección `6.1`).
4. Marca `[x]` el Lote 3 en `00_Backlog_Maestro.md`.

---

## 3. Etapa 4C: Auditoría Final (`Fact-Check Gate`), Corrección Quirúrgica y Ensamblado Determinista

### Paso 1 — Auditoría Determinista (`audit-analysis.ps1`) + Subagente Auditor (`Plantilla 6`)
1. Ejecuta:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/audit-analysis.ps1" -AnalysisDir "<ruta-analisis>"
   ```
   *(Valida los 7 capítulos, todas las subsecciones obligatorias `### 0.1`..`### 6.6`, densidad de citas reales excluyendo links, ausencia de `billones`, ausencia de `[OPENSPEC_STATUS` infiltrado y existencia de gráficos PNG).*
2. Lanza el Subagente Auditor Independiente (**Plantilla 6**) pasando en su prompt el resultado de `audit-analysis.ps1` para que genere `<ruta-analisis>/99_Informe_Auditoria_Y_Gaps.md`.

### Paso 2 — Regla `Zero-Silent-Fix` y Protocolo de Corrección Quirúrgica Autorizada
* **Si hay `> 0` errores CRÍTICOS** (cifras que contradicen el Fact Sheet, subsecciones faltantes o contradicciones graves):
  1. **No parches en silencio.** Presenta `99_Informe_Auditoria_Y_Gaps.md` al humano indicando exactamente qué capítulo falló y por qué.
  2. **Cuando el humano autorice la corrección:** Re-invoca quirúrgicamente **solo el subagente del capítulo afectado** (o `send_message` si sigue vivo) con la instrucción exacta de corrección, vuelve a ejecutar `audit-analysis.ps1` y actualiza `99_Informe_Auditoria_Y_Gaps.md` hasta confirmar `0 errores críticos`.

### Paso 3 — Ensamblado Determinista Sin Pérdida de Texto (`assemble-final-report.ps1`)
Cuando haya `0 errores críticos`:
1. **El Manager NO copia a mano los 7 capítulos.** En su lugar, redacta únicamente `<ruta-analisis>/03_Sintesis_Y_Veredicto.md` a partir de [template-final-report.md](../resources/template-final-report.md):
   * Rellena la **Ficha Comparativa**, el **Scorecard (1-5) siguiendo la Rúbrica Oficial del Anexo 5**, el **Resumen Ejecutivo**, la **Sección 7 (Conclusión, Veredicto y Tabla de KPIs a vigilar)** y el **Anexo de Fuentes**.
   * Mantiene intactos los 7 marcadores `<!-- INJECT_CAP_0 -->` hasta `<!-- INJECT_CAP_6 -->`.
2. Ejecuta el ensamblador determinista:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/assemble-final-report.ps1" -AnalysisDir "<ruta-analisis>"
   ```
   *(Inyecta el 100% del texto de `Cap_00..06` sin recortar ni una coma y normaliza `../Charts/` -> `Charts/`).*
3. Ejecuta una última pasada rápida de `audit-analysis.ps1` para verificar el archivo `Informe_Final_<TICKER>_<YYYY-MM>.md` recién creado, marca `[x]` el 100% de `00_Backlog_Maestro.md` y entrega los enlaces finales al humano.
