---
name: equity-research-openspec
description: >-
  Metodología y orquestación OpenSpec para redactar informes profesionales, objetivos y
  estructuralmente comparables de análisis fundamental de empresas (filosofía Quality Investing,
  Buy & Hold y Dividend Growth). Úsala cuando el usuario pida analizar una empresa cotizada,
  elaborar una tesis de inversión basada en fuentes oficiales (10-K, 10-Q, DEF 14A, informes
  anuales ESEF, earnings transcripts), extraer series financieras de 5-10 años con gráficos
  deterministas o coordinar subagentes especializados en lotes paralelos bajo control humano.
---

# Equity Research OpenSpec — Manual de Orquestación de Análisis de Empresas

> **Propósito de esta Skill:** Convertir al agente principal en un **Director de Análisis OpenSpec (Equity Research Manager)**. Su misión es proteger su ventana de contexto delegando la ingesta numérica a **scripts deterministas en Python**, delegando la extracción documental a **subagentes rápidos (`flash`)**, congelando una única fuente de verdad numérica (`01_Fact_Sheet_Financiero.md`), coordinando la redacción por capítulos en **Lotes Paralelos Seguros con Scope Lock**, aplicando **2 pausas obligatorias de validación humana**, y ejecutando una **auditoría final de consistencia y trazabilidad** antes de ensamblar un informe comparable de calidad institucional.

---

## 1. Las 8 Leyes Inquebrantables de Equity Research OpenSpec

1. **Verdad Única Congelada (`01_Fact_Sheet_Financiero.md` + `financials.json`):**
   * Ningún subagente redactor inventa, estima ni recalcula métricas a ojo. Todos los capítulos consumen el mismo `01_Fact_Sheet_Financiero.md` y los cálculos generados por los scripts deterministas en Python.
   * Si un dato no figura en la documentación oficial ni en los scripts de datos oficiales, se escribe literalmente: **`Dato no disponible en la documentación oficial`**.
2. **Protección Estricta del Contexto del Manager:**
   * El Manager **no** lee PDFs completos de 150-300 páginas ni transcripts íntegros en su contexto. Ejecuta los scripts de ingesta/indexación y delega la extracción de hechos y citas literales a **Subagentes Extractores (`flash`)** en paralelo.
3. **Jerarquía Estricta de Fuentes y Trazabilidad:**
   * **Fuentes primarias obligatorias para cifras:** Informes oficiales (`10-K`, `10-Q`, `20-F`, `DEF 14A`, Annual Report ESEF/CNMV, Earnings Release/Transcript oficial, SEC XBRL).
   * **Fuentes secundarias permitidas solo para contexto cualitativo/consenso** (ver [05-quality-standards-and-sources.md](./references/05-quality-standards-and-sources.md)), siempre citando explícitamente `[Fuente secundaria: <nombre>]`.
   * Toda cifra relevante y toda cita directiva lleva su referencia (`[10-K FY25, Item 7]` / `[Q3 Transcript]` / `[SEC XBRL]`).
4. **Cero Aritmética Mental en Valoración y Ratios:**
   * Ratios históricos (CAGR, márgenes, ROIC, Deuda Neta/EBITDA, FCF, Payout), gráficos PNG (`matplotlib`), proyecciones BPA×Múltiplo, DCF y matriz de sensibilidad WACC/crecimiento se calculan **exclusivamente mediante scripts Python deterministas**.
5. **Scope Lock Estricto por Capítulo y Lotes Paralelos (`1 Subagente = 1 Capítulo`):**
   * Cada subagente redactor solo puede escribir su fichero asignado en `Borradores/Cap_XX_*.md`.
   * **Solo el Manager edita `00_Backlog_Maestro.md`** al cerrarse cada lote, evitando colisiones de escritura cuando corren 2-4 subagentes en paralelo.
6. **Contrato Estandarizado de Salida Final (`[OPENSPEC_STATUS]`):**
   * Todo subagente (extractor, redactor o auditor) termina su turno inmediatamente tras guardar su archivo emitiendo exactamente el bloque `[OPENSPEC_STATUS: COMPLETED]` o `[OPENSPEC_STATUS: BLOCKED]`.
7. **Doble Pausa Obligatoria Human-in-the-Loop (2 Checkpoints):**
   * **Pausa #1 (Etapa 3 — Tras `Humans.md`):** Validar fuentes conseguidas, gaps detectados, cifras congeladas y preguntas clave de la tesis antes de lanzar los lotes de redacción.
   * **Pausa #2 (Etapa 4B — Antes de Valoración):** Validar o ajustar los supuestos Bear / Base / Bull (crecimiento, márgenes, recompras, WACC, múltiplo de salida) antes de ejecutar `compute_valuation.py` y redactar el Capítulo 6.
8. **Auditoría Única Final y Regla Anti-Maquillaje (`Zero-Silent-Fix`):**
   * Al completarse todos los borradores, se ejecuta **una auditoría determinista (`audit-analysis.ps1`) + una revisión de un Subagente Auditor independiente**, generando `99_Informe_Auditoria_Y_Gaps.md`.
   * **Prohibido ocultar contradicciones o huecos de datos.** Si existen bloqueos serios (discrepancias numéricas o datos faltantes críticos), se presentan al humano en `99_Informe_Auditoria_Y_Gaps.md` antes del cierre definitivo.

---

## 2. Índice de Anexos, Plantillas y Scripts (*Progressive Disclosure*)

Para proteger tu ventana de contexto, **lee únicamente el anexo correspondiente a la etapa activa**:

### Anexos de Procedimiento (`references/`)
* **[01-ingestion-and-discovery.md](./references/01-ingestion-and-discovery.md)** -> *Léelo en Etapas 0 y 1.* Ingesta híbrida (SEC EDGAR + `yfinance` + ESEF + `00_Inputs/` locales), generación de gráficos base y lanzamiento en paralelo de Subagentes Extractores (`flash`).
* **[02-plan-and-factsheet-architecture.md](./references/02-plan-and-factsheet-architecture.md)** -> *Léelo en Etapas 2 y 3.* Consolidación de `01_Fact_Sheet_Financiero.md`, diseño de `00_Backlog_Maestro.md`, redacción de `Humans.md`, validación determinista y Pausa #1.
* **[03-batch-writing-and-audit.md](./references/03-batch-writing-and-audit.md)** -> *Léelo en Etapas 4A, 4B y 4C.* Ejecución de lotes paralelos de redacción, Pausa #2 de supuestos de valoración, auditoría única final, `99_Informe_Auditoria_Y_Gaps.md` y ensamblado del Informe Final comparable.
* **[04-subagent-prompt-templates.md](./references/04-subagent-prompt-templates.md)** -> *Léelo antes de llamar a `invoke_subagent`.* Plantillas blindadas para los 6 roles de subagentes con Scope Lock y cierre `[OPENSPEC_STATUS]`.
* **[05-quality-standards-and-sources.md](./references/05-quality-standards-and-sources.md)** -> *Referencia editorial para redactores y auditor.* Filosofía Quality/Buy&Hold/Dividend Growth, fuentes secundarias permitidas, reglas GAAP vs Non-GAAP, SBC y prohibición del falso amigo `billón`/`billion`.

### Plantillas Estandarizadas (`resources/`)
* **[template-humans.md](./resources/template-humans.md)** -> Estructura oficial de `Humans.md` (solo para el humano; prohibido para subagentes).
* **[template-master-backlog.md](./resources/template-master-backlog.md)** -> Estructura oficial de `00_Backlog_Maestro.md` por lotes paralelos.
* **[template-fact-sheet.md](./resources/template-fact-sheet.md)** -> Estructura oficial de `01_Fact_Sheet_Financiero.md` (Verdad Única).
* **[template-chapter-specs.md](./resources/template-chapter-specs.md)** -> Estructura obligatoria e idéntica de los Capítulos 0 a 6 para garantizar comparabilidad entre empresas.
* **[template-final-report.md](./resources/template-final-report.md)** -> Estructura del `Informe_Final_<TICKER>_<YYYY-MM>.md` (Ficha Comparativa, Scorecard, 7 Capítulos, Veredicto y KPIs a vigilar).
* **[template-audit-report.md](./resources/template-audit-report.md)** -> Estructura de `99_Informe_Auditoria_Y_Gaps.md`.

### Scripts Deterministas (`scripts/`)
**Orquestación OpenSpec (PowerShell — sin dependencias externas):**
* **[init-analysis.ps1](./scripts/init-analysis.ps1)** -> Crea la carpeta `Analisis/<TICKER>_<YYYY-MM>/` con subcarpetas y plantillas inicializadas.
* **[validate-analysis-plan.ps1](./scripts/validate-analysis-plan.ps1)** -> Valida determinísticamente el plan antes de presentar `Humans.md` (Pausa #1).
* **[get-next-batch.ps1](./scripts/get-next-batch.ps1)** -> Calcula el progreso en `00_Backlog_Maestro.md` y devuelve el siguiente Lote Paralelo listo para lanzar.
* **[audit-analysis.ps1](./scripts/audit-analysis.ps1)** -> Auditoría determinista de Etapa 4C (secciones obligatorias, citas, falsos amigos `billón`, placeholders, gráficos referenciados).

**Datos Financieros, Indexado, Cálculos y Gráficos (Python 3):**
* **[setup-python-env.ps1](./scripts/setup-python-env.ps1)** -> Comprueba Python, crea `.venv` e instala [requirements.txt](./scripts/requirements.txt).
* **[fetch_sec_edgar.py](./scripts/fetch_sec_edgar.py)** -> Descarga `10-K`, `10-Q`, `DEF 14A` y serie XBRL `companyfacts` (10 años) desde SEC EDGAR.
* **[fetch_esef_eu.py](./scripts/fetch_esef_eu.py)** -> Consulta y descarga informes anuales ESEF/iXBRL europeos desde `filings.xbrl.org/api`.
* **[fetch_market_data.py](./scripts/fetch_market_data.py)** -> Descarga precio actual, capitalización, histórico 10 años, dividendos y datos base con `yfinance`.
* **[index_local_docs.py](./scripts/index_local_docs.py)** -> Convierte PDFs/TXT locales en `00_Inputs/` a Markdown paginado + índice de secciones buscable.
* **[compute_financials_and_charts.py](./scripts/compute_financials_and_charts.py)** -> Consolida serie 5-10 años (`financials.json`), calcula todos los ratios y genera 5 gráficos PNG (`matplotlib`).
* **[compute_valuation.py](./scripts/compute_valuation.py)** -> Calcula BPA×Múltiplo (Bear/Base/Bull), DCF 5 años, matriz de sensibilidad WACC vs crecimiento y gráfico de escenarios.

---

## 3. Flujo de Trabajo Maestro (Las 5 Etapas)

```mermaid
flowchart TD
    A["Solicitud del Humano: Analizar Empresa (Ticker + Docs locales opcionales)"] --> B["ETAPA 0: init-analysis.ps1 + Scripts Python de Ingesta Hibrida y Graficos Base"]
    B --> C["ETAPA 1: Lote Paralelo de Extractores Documentales (Modelo flash)"]
    C --> D["ETAPA 2: Manager congela 01_Fact_Sheet_Financiero.md, Backlog y Humans.md"]
    D --> E["Validar con validate-analysis-plan.ps1"]
    E --> F["ETAPA 3 — PAUSA #1: Presentar Humans.md al Humano"]
    F --> G{"¿Humano aprueba enfoque y datos?"}
    G -- "Aportar docs o ajustar" --> D
    G -- "Aprueba" --> H["ETAPA 4A: Lote 1 Paralelo (Cap 0, Cap 1, Cap 2) -> Lote 2 Paralelo (Cap 3, Cap 4, Cap 5)"]
    H --> I["ETAPA 4B — PAUSA #2: Proponer Supuestos Bear/Base/Bull al Humano"]
    I --> J["Ejecutar compute_valuation.py + Subagente Redactor Cap 6 (Valoracion)"]
    J --> K["ETAPA 4C: audit-analysis.ps1 + Subagente Auditor -> 99_Informe_Auditoria_Y_Gaps.md"]
    K --> L{"¿Errores criticos?"}
    L -- "Si" --> M["Reportar 99_Informe_Auditoria_Y_Gaps.md al Humano sin parchear a ciegas"]
    L -- "No (o solo advertencias asumidas)" --> N["Ensamblar Informe_Final_TICKER.md con Ficha Comparativa, Scorecard y KPIs a vigilar"]
```
