# Backlog Maestro OpenSpec — {{COMPANY_NAME}} ({{TICKER}})

> **Regla de Oro:** Solo el Manager actualiza los checkboxes (`[ ]` -> `[x]`) al finalizar cada lote. Ningún subagente puede editar este archivo.
> **Fact Sheet congelado:** [01_Fact_Sheet_Financiero.md](./01_Fact_Sheet_Financiero.md)

---

### Bloque 0: Ingesta Determinista y Extracción Documental (Completado antes de Pausa #1)

#### Lote 0A: Ingesta Determinista Python (Secuencial antes de Extractores)
- [ ] **Tarea 0.1 — Ingesta Determinista, Indexado Bilingüe y Gráficos Base**
  - Scripts: `fetch_sec_edgar.py` / `fetch_esef_eu.py`, `fetch_market_data.py`, `index_local_docs.py`, `compute_financials_and_charts.py`
  - Salida: `01_financials.json`, `00_Inputs/indexed/INDEX_DOCUMENTOS.md`, `Charts/01..05_*.png`

#### Lote 0B: Extractores Documentales Paralelos (4 subagentes `flash`)
- [ ] **Tarea 0.2 — Extractor A: Negocio, Segmentos, Geografía y KPIs Operativos**
  - Modelo: `flash` | Scope Lock: `00_Inputs/extractos/ext_01_negocio_segmentos.md`
- [ ] **Tarea 0.3 — Extractor B: Deuda, Leases, Vencimientos, Goodwill y GAAP/Non-GAAP**
  - Modelo: `flash` | Scope Lock: `00_Inputs/extractos/ext_02_deuda_balance.md`
- [ ] **Tarea 0.4 — Extractor C: Directiva, Insiders (`DEF 14A`) y Capital Allocation**
  - Modelo: `flash` | Scope Lock: `00_Inputs/extractos/ext_03_directiva_capital.md`
- [ ] **Tarea 0.5 — Extractor D: Último Trimestre (`10-Q`), Transcript, Guidance y Risk Factors**
  - Modelo: `flash` | Scope Lock: `00_Inputs/extractos/ext_04_transcript_riesgos.md`

---

### Bloque 1: Redacción Analítica en Lotes Paralelos (Tras Aprobación de Pausa #1)

#### Lote 1: Modelo de Negocio, Auditoría Cuantitativa y Balance (3 subagentes en paralelo)
- [ ] **Tarea 1.1 — Redactar Capítulo 0: Modelo de Negocio y Estado del Sector**
  - Rol: Analista Estratégico (`Plantilla 3`) | Scope Lock: `Borradores/Cap_00_Modelo_Negocio.md`
  - Ángulos específicos: {{ANGULOS_CAP_0}}
- [ ] **Tarea 1.2 — Redactar Capítulo 1: Auditoría Cuantitativa (Los Números)**
  - Rol: Analista Cuantitativo (`Plantilla 2`) | Scope Lock: `Borradores/Cap_01_Auditoria_Cuantitativa.md`
  - Ángulos específicos: {{ANGULOS_CAP_1}}
- [ ] **Tarea 1.3 — Redactar Capítulo 2: Solvencia Financiera y Balance**
  - Rol: Analista Cuantitativo (`Plantilla 2`) | Scope Lock: `Borradores/Cap_02_Solvencia_Balance.md`
  - Ángulos específicos: {{ANGULOS_CAP_2}}

#### Lote 2A: Foso Competitivo y Capital Allocation (2 subagentes en paralelo)
- [ ] **Tarea 2.1 — Redactar Capítulo 3: Análisis Cualitativo (El Foso Competitivo y Mapa Competitivo)**
  - Rol: Analista Estratégico (`Plantilla 3`) | Scope Lock: `Borradores/Cap_03_Foso_Competitivo.md`
  - Ángulos específicos: {{ANGULOS_CAP_3}}
- [ ] **Tarea 2.2 — Redactar Capítulo 4: Capital Allocation y Directiva**
  - Rol: Analista Estratégico (`Plantilla 3`) | Scope Lock: `Borradores/Cap_04_Capital_Allocation_Directiva.md`
  - Ángulos específicos: {{ANGULOS_CAP_4}}

#### Lote 2B: Abogado del Diablo / Pre-Mortem (Atacando la Tesis Construida en Cap. 0-4)
- [ ] **Tarea 2.3 — Redactar Capítulo 5: Análisis de Riesgos (Pre-Mortem y Bear Case)**
  - Rol: Analista Pre-Mortem (`Plantilla 4`, leyendo `Cap_00..04` en solo lectura para atacar sus hipótesis) | Scope Lock: `Borradores/Cap_05_Riesgos_PreMortem.md`
  - Ángulos específicos: {{ANGULOS_CAP_5}}

---

### Bloque 2: Pausa #2 y Valoración Determinista

#### Lote 3: Validación de Supuestos Bear/Base/Bull, Cálculo Python (Reverse DCF + TSR + DCF) y Capítulo 6
- [ ] **Tarea 3.1 — Pausa #2: Aprobación Humana de Supuestos + Ejecución de `compute_valuation.py`**
  - Responsable: Manager + Humano | Salida: `02_valuation_assumptions.json`, `02_valuation_results.json`, `02_valuation_tables.md`, `Charts/06_valoracion_escenarios.png`
- [ ] **Tarea 3.2 — Redactar Capítulo 6: Valoración**
  - Rol: Analista de Valoración (`Plantilla 5`) | Scope Lock: `Borradores/Cap_06_Valoracion.md`
  - Ángulos específicos: {{ANGULOS_CAP_6}}

---

### Bloque 3: Auditoría Única Final (`Fact-Check Gate`) y Ensamblado Determinista

#### Lote 4: Auditoría, Síntesis del Manager y Ensamblado con `assemble-final-report.ps1`
- [ ] **Tarea 4.1 — Auditoría Determinista (`audit-analysis.ps1`) + Subagente Auditor Independiente**
  - Rol: Auditor (`Plantilla 6`) | Scope Lock: `99_Informe_Auditoria_Y_Gaps.md`
- [ ] **Tarea 4.2 — Redactar `03_Sintesis_Y_Veredicto.md` y Ensamblar con `assemble-final-report.ps1`**
  - Responsable: Manager (solo si 0 errores críticos o tras Corrección Quirúrgica Autorizada) | Salida: `Informe_Final_{{TICKER}}_{{YYYY_MM}}.md`
