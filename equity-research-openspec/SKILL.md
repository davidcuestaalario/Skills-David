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

> **Propósito de esta Skill:** Convertir al agente principal en un **Director de Análisis OpenSpec (Equity Research Manager)**. Su misión es proteger su ventana de contexto delegando la ingesta numérica y los gráficos a **scripts deterministas en Python**, delegando la extracción documental a **subagentes rápidos (`flash`)**, congelando una única fuente de verdad numérica (`01_Fact_Sheet_Financiero.md`, incluido el puente YTD/`10-Q` y KPIs operativos), coordinando la redacción en **Lotes Paralelos con Scope Lock** (con un Abogado del Diablo que ataca la tesis construida), aplicando **2 pausas obligatorias de validación humana**, y ejecutando una **auditoría final + ensamblado determinista sin gasto de tokens** para producir informes 100% comparables de calidad institucional.

---

## 1. Las 8 Leyes Inquebrantables de Equity Research OpenSpec

1. **Verdad Única Congelada (`01_Fact_Sheet_Financiero.md` + `01_financials.json`):**
   * Ningún subagente redactor inventa, estima ni recalcula métricas a ojo. Todos los capítulos consumen el mismo `01_Fact_Sheet_Financiero.md` (que incluye serie 5-10 años, puente YTD/`10-Q` vigente y KPIs operativos) y los cálculos de los scripts Python.
   * Si un dato no figura en la documentación oficial ni en los scripts de datos oficiales, se escribe literalmente: **`Dato no disponible en la documentación oficial`**.
2. **Protección Estricta del Contexto del Manager (Ingesta y Ensamblado por Script):**
   * El Manager **no** lee PDFs completos de 150-300 páginas ni reescribe los 7 capítulos a mano al final: usa `index_local_docs.py` + **Subagentes Extractores (`flash`)** al inicio, y ensambla el informe final íntegro mediante **`assemble-final-report.ps1`**.
3. **Jerarquía Estricta de Fuentes y Trazabilidad:**
   * **Fuentes primarias obligatorias para cifras:** Informes oficiales (`10-K`, `10-Q`, `20-F`, `DEF 14A`, Annual Report ESEF/CNMV, Earnings Release/Transcript oficial, SEC XBRL).
   * **Fuentes secundarias permitidas solo para contexto cualitativo/consenso** (ver [05-quality-standards-and-sources.md](./references/05-quality-standards-and-sources.md)), citando siempre `[Fuente secundaria: <nombre>]`.
   * Toda cifra relevante y toda cita directiva lleva su referencia (`[10-K FY25, Item 7]` / `[Q3 Transcript]` / `[SEC XBRL]`).
4. **Cero Aritmética Mental en Valoración y Ratios:**
   * Ratios históricos (CAGR, márgenes, ROIC, Deuda Neta/EBITDA, FCF, Payout), gráficos PNG (`matplotlib`), *Reverse DCF*, proyecciones BPA×Múltiplo + TSR (con dividendo), DCF (Múltiplo + Gordon Growth) y matriz de sensibilidad WACC/crecimiento se calculan **exclusivamente mediante scripts Python deterministas**.
5. **Scope Lock Estricto por Capítulo y Lotes Paralelos (`1 Subagente = 1 Capítulo`):**
   * Cada subagente redactor solo puede escribir su fichero asignado en `Borradores/Cap_XX_*.md` (enlazando gráficos como `../Charts/<nombre>.png`).
   * **Solo el Manager edita `00_Backlog_Maestro.md`** al cerrarse cada lote.
6. **Contrato Estandarizado de Salida Final (`[OPENSPEC_STATUS]`):**
   * Todo subagente termina su turno inmediatamente tras guardar su archivo emitiendo en su mensaje (nunca dentro del `.md`) el bloque `[OPENSPEC_STATUS: COMPLETED]` o `[OPENSPEC_STATUS: BLOCKED]`.
7. **Doble Pausa Obligatoria Human-in-the-Loop (2 Checkpoints):**
   * **Pausa #1 (Etapa 3 — Tras `Humans.md`):** Validar fuentes conseguidas, gaps detectados, cifras congeladas y preguntas clave de la tesis antes de redactar.
   * **Pausa #2 (Etapa 4B — Antes de Valoración):** Validar o ajustar los supuestos Bear / Base / Bull (crecimiento, dividend yield, WACC, múltiplo de salida y crecimiento perpetuo) antes de ejecutar `compute_valuation.py`.
8. **Auditoría Única Final (`Zero-Silent-Fix`) y Corrección Quirúrgica Autorizada:**
   * Al completarse los borradores, se ejecuta **`audit-analysis.ps1` + un Subagente Auditor independiente**, generando `99_Informe_Auditoria_Y_Gaps.md`.
   * **Prohibido ocultar contradicciones.** Si hay errores críticos, se reportan al humano y solo se corrigen re-lanzando quirúrgicamente el subagente del capítulo afectado bajo autorización explícita.

---

## 2. Índice de Anexos, Plantillas y Scripts (*Progressive Disclosure*)

Para proteger tu ventana de contexto, **lee únicamente el anexo correspondiente a la etapa activa**:

### Anexos de Procedimiento (`references/`)
* **[01-ingestion-and-discovery.md](./references/01-ingestion-and-discovery.md)** -> *Léelo en Etapas 0 y 1.* Ingesta híbrida (SEC EDGAR + `yfinance` + ESEF paginado + `00_Inputs/` bilingüe), gráficos base y lanzamiento en paralelo de 4 Extractores (`flash`).
* **[02-plan-and-factsheet-architecture.md](./references/02-plan-and-factsheet-architecture.md)** -> *Léelo en Etapas 2 y 3.* Consolidación de `01_Fact_Sheet_Financiero.md` (con puente YTD/`10-Q` y KPIs operativos), `00_Backlog_Maestro.md`, `Humans.md` y Pausa #1.
* **[03-batch-writing-and-audit.md](./references/03-batch-writing-and-audit.md)** -> *Léelo en Etapas 4A, 4B y 4C.* Lotes de redacción + Abogado del Diablo (`Cap. 5`), Pausa #2 de valoración, auditoría final, protocolo de corrección quirúrgica y ensamblado con `assemble-final-report.ps1`.
* **[04-subagent-prompt-templates.md](./references/04-subagent-prompt-templates.md)** -> *Léelo antes de llamar a `invoke_subagent`.* Plantillas blindadas para los 6 roles de subagentes.
* **[05-quality-standards-and-sources.md](./references/05-quality-standards-and-sources.md)** -> *Referencia editorial para redactores y auditor.* Filosofía Quality/Dividend Growth, fuentes permitidas, reglas GAAP/SBC/`billón`, **adaptación sectorial (Bancos/Aseguradoras/REITs)** y **Rúbrica objetiva 1-5 del Scorecard**.

### Plantillas Estandarizadas (`resources/`)
* **[template-humans.md](./resources/template-humans.md)** -> Estructura oficial de `Humans.md` (exclusivo para el humano).
* **[template-master-backlog.md](./resources/template-master-backlog.md)** -> Estructura oficial de `00_Backlog_Maestro.md` por lotes.
* **[template-fact-sheet.md](./resources/template-fact-sheet.md)** -> Estructura oficial de `01_Fact_Sheet_Financiero.md` (Verdad Única + Puente YTD + KPIs Operativos).
* **[template-chapter-specs.md](./resources/template-chapter-specs.md)** -> Estructura obligatoria (`### 0.1` a `### 6.6`) para comparabilidad total entre empresas.
* **[template-final-report.md](./resources/template-final-report.md)** -> Plantilla de `03_Sintesis_Y_Veredicto.md` con marcadores `<!-- INJECT_CAP_X -->` para ensamblado automático en `Informe_Final_<TICKER>_<YYYY-MM>.md`.
* **[template-audit-report.md](./resources/template-audit-report.md)** -> Estructura de `99_Informe_Auditoria_Y_Gaps.md`.

### Scripts Deterministas (`scripts/`)
**Orquestación OpenSpec (PowerShell — sin dependencias externas):**
* **[init-analysis.ps1](./scripts/init-analysis.ps1)** -> Crea la carpeta `Analisis/<TICKER>_<YYYY-MM>/` con subcarpetas y plantillas base.
* **[validate-analysis-plan.ps1](./scripts/validate-analysis-plan.ps1)** -> Valida determinísticamente el plan antes de presentar `Humans.md` (Pausa #1).
* **[get-next-batch.ps1](./scripts/get-next-batch.ps1)** -> Calcula el progreso en `00_Backlog_Maestro.md` y devuelve el siguiente Lote listo para lanzar.
* **[audit-analysis.ps1](./scripts/audit-analysis.ps1)** -> Auditoría determinista de Etapa 4C (subsecciones `### X.Y`, citas reales sin links, falso amigo `billones`, placeholders, gráficos).
* **[assemble-final-report.ps1](./scripts/assemble-final-report.ps1)** -> Ensambla `03_Sintesis_Y_Veredicto.md` + `Cap_00..06` al 100% sin gastar tokens del Manager, normalizando `../Charts/` -> `Charts/`.

**Datos Financieros, Indexado, Cálculos y Gráficos (Python 3):**
* **[setup-python-env.ps1](./scripts/setup-python-env.ps1)** -> Comprueba Python, crea `.venv` e instala [requirements.txt](./scripts/requirements.txt).
* **[fetch_sec_edgar.py](./scripts/fetch_sec_edgar.py)** -> Descarga `10-K`, `10-Q`, `DEF 14A` y serie XBRL `companyfacts` desde SEC EDGAR.
* **[fetch_esef_eu.py](./scripts/fetch_esef_eu.py)** -> Pagina `/entities` y descarga informes anuales ESEF/iXBRL europeos desde `filings.xbrl.org/api`.
* **[fetch_market_data.py](./scripts/fetch_market_data.py)** -> Descarga precio actual, capitalización, histórico 10 años y dividendos con `yfinance`.
* **[index_local_docs.py](./scripts/index_local_docs.py)** -> Indexador bilingüe (EN/ES) de PDFs/TXT equilibrando portada/riesgos y notas financieras finales.
* **[compute_financials_and_charts.py](./scripts/compute_financials_and_charts.py)** -> Calcula serie 5-10 años (sin colisiones 52/53 semanas ni doble conteo de caja/deuda) + 5 gráficos PNG (`matplotlib`).
* **[compute_valuation.py](./scripts/compute_valuation.py)** -> Calcula *Reverse DCF*, BPA×Múltiplo + TSR, DCF (Múltiplo + Gordon Growth), sensibilidad WACC/crecimiento y gráfico de escenarios.

---

## 3. Flujo de Trabajo Maestro

```mermaid
flowchart TD
    A["Solicitud del Humano: Analizar Empresa"] --> B["ETAPA 0: init-analysis.ps1 + Scripts Python de Ingesta, Indexado Bilingue y Graficos Base"]
    B --> C["ETAPA 1: Lote Paralelo de 4 Extractores Documentales (Modelo flash)"]
    C --> D["ETAPA 2: Manager congela 01_Fact_Sheet_Financiero.md (Anual + YTD + KPIs), Backlog y Humans.md"]
    D --> E["Validar con validate-analysis-plan.ps1"]
    E --> F["ETAPA 3 — PAUSA #1: Presentar Humans.md al Humano"]
    F --> G{"¿Humano aprueba?"}
    G -- "Ajustar / Aportar docs" --> D
    G -- "Aprueba" --> H["ETAPA 4A: Lote 1 (Cap 0,1,2) -> Lote 2A (Cap 3,4) -> Lote 2B Abogado del Diablo (Cap 5)"]
    H --> I["ETAPA 4B — PAUSA #2: Validar Supuestos Bear/Base/Bull (Crecimiento, Div Yield, WACC, Multiplo, g)"]
    I --> J["compute_valuation.py (Reverse DCF + TSR + DCF) + Redactor Cap 6"]
    J --> K["ETAPA 4C: audit-analysis.ps1 + Subagente Auditor -> 99_Informe_Auditoria_Y_Gaps.md"]
    K --> L{"¿Errores criticos?"}
    L -- "Si" --> M["Reportar al Humano y aplicar Correccion Quirurgica Autorizada"]
    M --> K
    L -- "No" --> N["Manager escribe 03_Sintesis_Y_Veredicto.md + assemble-final-report.ps1 -> Informe_Final_TICKER.md"]
```
