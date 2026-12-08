# Anexo 5: Estándares de Calidad, Filosofía Inversora y Jerarquía de Fuentes

> **Propósito de este anexo:** Definir el criterio analítico, el tono editorial, la jerarquía de fuentes y las defensas contra errores clásicos de análisis financiero para que **todos los informes generados por esta Skill sean rigurosos, homogéneos y comparables entre sí**.

---

## 1. Filosofía Inversora y Tono Editorial

* **Enfoque:** *Quality Investing*, *Buy & Hold* (horizonte 10+ años) y *Dividend Growth / Total Shareholder Return*.
* **Pregunta central a responder en todo informe:** *¿Posee esta empresa un foso competitivo duradero, una rentabilidad sobre el capital superior a su coste de capital, una solidez financiera capaz de atravesar cualquier ciclo y una directiva que asigna el capital de forma alineada con el accionista, a una valoración que ofrezca margen de seguridad?*
* **Tono obligatorio:** Analítico, objetivo, crítico, sereno y profesional.
  * **Prohibido** el lenguaje promocional, el sensacionalismo o el sesgo de confirmación.
  * Si un segmento va mal, si una adquisición destruyó valor o si la empresa perdió una batalla competitiva frente a un rival, se dice de forma directa y respaldada por datos.
  * **Principio de honestidad intelectual:** Diferenciar siempre hechos verificados de hipótesis o interpretaciones.

---

## 2. Jerarquía de Fuentes de Información

### Nivel 1 — Fuentes Primarias Oficiales (OBLIGATORIAS para toda cifra cuantitativa)
* Filings regulatorios oficiales: `10-K`, `10-Q`, `20-F`, `8-K`, `DEF 14A` (SEC EDGAR / XBRL `companyfacts`).
* Informes Anuales oficiales europeos (`ESEF/iXBRL` vía `filings.xbrl.org`, CNMV, AMF, web de Investor Relations de la compañía).
* Comunicados oficiales de resultados (*Earnings Release*), presentaciones de *Investor Day* y *Earnings Call Transcripts*.
* Datos de mercado verificables para precio actual, capitalización y series de cotización (`yfinance` / bolsa oficial).

### Nivel 2 — Fuentes Secundarias (SOLO para contexto cualitativo, sentimiento o consenso)
Se permite consultar las siguientes fuentes **únicamente** para enriquecer el contexto cualitativo, contrastar tesis ajenas o comparar competidores, citando **siempre** explícitamente `[Fuente secundaria: <Nombre>]`:
* Simply Wall St (`simplywall.st/stocks`)
* Tweenvest (`app.tweenvest.com`)
* Barón del Dividendo (`barondeldividendo.com/analisis/`)
* Dividend Street (`dividendst.com/informes/`)
* Invertir en Bolsa (`invertirenbolsa.info/`)
* Slow Dividend (`slowdividend.substack.com/`)
* La Hormiga Capitalista (`lahormigacapitalista.com/blog/`)
* Academia de Inversión (`academiadeinversion.com/`)
* Dividend Diplomats (`dividenddiplomats.com/`)

### Regla de Dato Ausente (Cero Invenciones)
Si un dato específico no existe en los documentos proporcionados ni en las fuentes oficiales consultadas:
> Escribe literalmente: **`Dato no disponible en la documentación oficial`** (jamás lo estimes ni lo inventes).

---

## 3. Reglas Técnicas Anti-Errores Clásicos

1. **Prohibición estricta del falso amigo `billón` vs `billion`:**
   * En inglés, `$1 billion` = **1.000 millones** (`USD 1.000M` o `USD 1,0B`), **NO** "1 billón" español ($10^{12}$).
   * Convención obligatoria en todos los informes: usar **millones** en tablas (ej. `USD 84.300M` o encabezado `(USD millones)`) y, en prosa, usar `USD 84.300 millones` o `USD 84,3B (miles de millones)`. **Nunca** escribir "billones" para referirse a miles de millones.
2. **Transparencia GAAP vs Non-GAAP (Ajustado):**
   * Toda métrica de beneficio, margen o EPS debe declarar si es **GAAP (o IFRS)** o **Non-GAAP / Ajustado**.
   * Si existe una brecha relevante entre ambos, explicar la causa principal (amortización de intangibles por M&A, reestructuraciones, o *Stock-Based Compensation*).
3. **Stock-Based Compensation (SBC) y Recompras Reales:**
   * Una empresa que gasta `USD 1.000M` en recompras pero emite `USD 800M` en SBC solo está devolviendo `USD 200M` netos. Evaluar siempre la **evolución real del número de acciones diluidas** a 5-10 años, no solo el importe bruto anunciado.
4. **Cálculo Conservador del ROIC:**
   * Declarar explícitamente la fórmula usada (por defecto en nuestro script: $\text{ROIC} = \text{NOPAT} / \text{Capital Invertido}$, con $\text{Capital Invertido} = \text{Patrimonio Neto} + \text{Deuda Total} - \text{Caja y Equivalentes}$, incluyendo *Goodwill* para penalizar adquisiciones caras).
   * Cuando la empresa sea intensiva en I+D (software/tecnología/farma), señalar en prosa cómo el I+D contablemente gastado actúa como proxy de reinversión económica.
5. **Comparación del PER Histórico:**
   * El PER de la empresa se compara **únicamente contra el histórico de la propia empresa** (5-10 años), nunca concluyendo que es "barata" o "cara" por compararla contra un índice o empresas de otro perfil de calidad/crecimiento.
6. **Citas y Trazabilidad:**
   * Toda tabla financiera, cifra relevante o afirmación de la directiva debe ir acompañada de su referencia entre corchetes, por ejemplo: `[10-K FY25, Item 8]`, `[SEC XBRL]`, `[Q3 2026 Transcript, CEO]`, `[DEF 14A 2026]`.
   * Las citas textuales de la directiva van en cursiva o bloque de cita, conservando el significado exacto.
