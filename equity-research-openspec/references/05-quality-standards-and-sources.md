# Anexo 5: Estándares de Calidad, Filosofía Inversora, Adaptación Sectorial y Rúbrica del Scorecard

> **Propósito de este anexo:** Definir el criterio analítico, la jerarquía de fuentes, las defensas técnicas contra errores contables, la adaptación sectorial (Bancos/Aseguradoras/REITs) y la **Rúbrica Objetiva (1 a 5)** para que todos los informes generados por esta Skill sean rigurosos, homogéneos y 100% comparables a lo largo del tiempo.

---

## 1. Filosofía Inversora y Tono Editorial

* **Enfoque:** *Quality Investing*, *Buy & Hold* (horizonte 10+ años) y *Dividend Growth / Total Shareholder Return (TSR)*.
* **Pregunta central:** *¿Posee esta empresa un foso competitivo duradero, un retorno sobre el capital invertido claramente superior a su coste de capital, un balance resistente a cualquier ciclo y una directiva alineada con el accionista, cotizando a un precio con margen de seguridad?*
* **Tono obligatorio:** Analítico, objetivo, crítico, sereno y sin sensacionalismo. Diferenciar siempre hechos verificados de hipótesis. Si la empresa perdió una batalla competitiva o sobrepagó una adquisición, se expone sin rodeos.

---

## 2. Jerarquía de Fuentes de Información

### Nivel 1 — Fuentes Primarias Oficiales (OBLIGATORIAS para toda cifra cuantitativa)
* Filings regulatorios oficiales: `10-K`, `10-Q`, `20-F`, `8-K`, `DEF 14A` (SEC EDGAR / XBRL `companyfacts`).
* Informes Anuales / Semestrales europeos oficiales (`ESEF/iXBRL` vía `filings.xbrl.org`, CNMV, AMF, web oficial de Investor Relations).
* *Earnings Releases*, presentaciones oficiales de *Investor Day* y *Earnings Call Transcripts*.
* Datos de mercado verificables para cotización, capitalización y dividendos históricos (`yfinance` / bolsa oficial).

### Nivel 2 — Fuentes Secundarias (SOLO para contexto cualitativo, competencia o consenso)
Permitidas únicamente para enriquecer contexto cualitativo o contrastar tesis, citando **siempre** `[Fuente secundaria: <Nombre>]`:
* Simply Wall St (`simplywall.st/stocks`) · Tweenvest (`app.tweenvest.com`) · Barón del Dividendo (`barondeldividendo.com/analisis/`) · Dividend Street (`dividendst.com/informes/`) · Invertir en Bolsa (`invertirenbolsa.info/`) · Slow Dividend (`slowdividend.substack.com/`) · La Hormiga Capitalista (`lahormigacapitalista.com/blog/`) · Academia de Inversión (`academiadeinversion.com/`) · Dividend Diplomats (`dividenddiplomats.com/`).

### Regla de Dato Ausente
Si un dato específico no existe en la documentación oficial proporcionada o descargada, escribe literalmente: **`Dato no disponible en la documentación oficial`** (prohibido estimarlo o inventarlo).

---

## 3. Reglas Técnicas Anti-Errores Clásicos

1. **Prohibición estricta del falso amigo `billón` vs `billion`:**
   * En inglés, `$1 billion` = **1.000 millones** (`USD 1.000M` o `USD 1,0B`), **NO** "1 billón" español ($10^{12}$).
   * En tablas usa siempre `millones` (`USD 84.300M`); en prosa usa `84.300 millones` o `USD 84,3B (miles de millones)`. **Prohibido** escribir "billones" para referirse a miles de millones.
2. **Transparencia GAAP/IFRS vs Non-GAAP (Ajustado):**
   * Declara siempre si una métrica es GAAP/IFRS o Non-GAAP/Ajustada y explica las brechas materiales (amortización de intangibles M&A, reestructuraciones, SBC).
3. **Stock-Based Compensation (SBC) y Recompras Netas:**
   * Contrasta siempre el importe gastado en recompras con la SBC emitida y con la **variación neta real del número de acciones diluidas a 5 años**.
4. **Arrendamientos Operativos (ASC 842 / IFRS 16):**
   * En sectores con uso intensivo de locales o flotas (retail, restauración, logística, aerolíneas), menciona explícitamente los pasivos por arrendamientos junto a la deuda financiera.
5. **ROIC Conservador (con Goodwill) y Reinversión en I+D:**
   * Por defecto, el ROIC incluye *Goodwill* en el Capital Invertido ($\text{Patrimonio Neto} + \text{Deuda Neta}$) para evaluar la disciplina histórica en M&A. En negocios de software/farma donde la inversión real va por gasto en I+D en lugar de CapEx, coméntalo explícitamente al analizar la tasa de reinversión.
6. **PER Comparado Solo Consigo Misma:**
   * Evalúa el múltiplo PER de la empresa **únicamente frente a su propia historia (5-10 años)** y sus fundamentales actuales, nunca declarándola "barata" solo por compararla con empresas de menor calidad o de otro sector.

---

## 4. Adaptación Sectorial Automática (Bancos, Aseguradoras y REITs)

Las métricas industriales estándar (`Margen Bruto`, `EBITDA`, `Deuda Neta/EBITDA`, `ROIC`, `FCF = OCF - CapEx`) **no son válidas** en entidades financieras ni inmobiliarias patrimonialistas. Cuando `sector` sea *Financial Services* o *Real Estate (REIT)*, mantén exactamente los mismos títulos de capítulos/subsecciones `### X.Y` para conservar la estructura, pero sustituye las métricas internas por sus equivalentes sectoriales:

| Sector Especial | Qué NO usar | Métricas Oficiales Obligatorias en Fact Sheet y Capítulos 1, 2, 4 y 6 |
| :--- | :--- | :--- |
| **REITs (SOCIMIs)** | Beneficio Neto GAAP, PER estándar, FCF industrial | **FFO y AFFO por acción**, **Payout sobre AFFO**, **P/FFO y P/AFFO histórico propio**, Ocupación (%), WALT (duración media contratos), Deuda Neta / EBITDAre, LTV (Loan-to-Value) y vencimientos a tipo fijo. |
| **Bancos** | EBITDA, Margen Bruto, Deuda Neta/EBITDA, FCF, DCF | **ROE y ROTE**, **Ratio de Eficiencia** (Cost-to-Income), Margen de Intereses (NIM), Ratio de Capital **CET1 Fully Loaded**, Morosidad (NPL) y Cobertura, Crecimiento de TBVPS (Valor Contable Tangible/acción), **P/TBV y PER histórico propio**. |
| **Aseguradoras** | EBITDA, Deuda Neta/EBITDA, FCF industrial | **Combined Ratio (< 100% = beneficio técnico)**, **ROE**, Ratio de **Solvencia II**, Crecimiento de Primas y Float de inversión, **PER y P/BV histórico propio**. *(Nota: Agencias de rating/índices como S&P Global, Moody's o MSCI o procesadores de pagos como Visa/Mastercard NO son bancos; en ellas SÍ aplica el modelo estándar ROIC/FCF/EBITDA).* |

---

## 5. Rúbrica Objetiva para el Scorecard Comparable (1 a 5)

Al rellenar el **Scorecard por Pilar** en `03_Sintesis_Y_Veredicto.md`, el Manager debe asignar cada puntuación (`1` a `5`) ciñéndose a estos umbrales objetivos para que dos empresas distintas sean directamente comparables:

| Pilar | `5 / 5` (Excepcional) | `4 / 5` (Sólido / Alta Calidad) | `3 / 5` (Aceptable / Mixto) | `1 - 2 / 5` (Débil / Riesgo Alto) |
| :--- | :--- | :--- | :--- | :--- |
| **1. Modelo y Moat** | Estándar de industria / oligopolio con costes de cambio o efecto red altísimos; >70% ingresos recurrentes o consumo indispensable; cuota estable/creciente. | Ventaja competitiva clara (marca líder, escala o costes); alta recurrencia; competencia racional. | Ventaja moderada o acotada a algunos segmentos; cierta ciclicidad o fricción competitiva visible. | Negocio comoditizado, sin pricing power, dependiente de un solo cliente/producto o perdiendo cuota estructural. |
| **2. Crecimiento y Rentabilidad** | ROIC (con Goodwill) > 20% sostenido (o ROTE > 18% en bancos); márgenes estables/expansivos; conversión FCF/BN > 90%; crecimiento orgánico de un dígito alto o doble dígito. | ROIC 14%-20% (> WACC con holgura); márgenes resilientes; conversión FCF > 80%; crecimiento orgánico 5%-9%. | ROIC 9%-14% (cercano pero superior al WACC); crecimiento orgánico 2%-5% o volátil; conversión FCF 65%-80%. | ROIC $\le$ WACC, márgenes en deterioro estructural, conversión de caja pobre (< 65%) o decrecimiento orgánico. |
| **3. Solidez y Balance** | Caja Neta positiva o Deuda Neta/EBITDA < 1,0x; cobertura intereses > 15x; Rating A- o superior; vencimientos muy escalonados a tipo fijo. | Deuda Neta/EBITDA 1,0x - 2,0x; cobertura intereses 8x - 15x; Rating BBB+/A-; calendario cómodo. | Deuda Neta/EBITDA 2,0x - 3,0x (o hasta 5,5x en REITs prime / Utilities reguladas); cobertura 4x - 8x; Rating BBB/BBB-. | Deuda Neta/EBITDA > 3,0x en negocio cíclico, cobertura < 4x, pared de vencimientos a corto plazo, tipo variable alto o Goodwill deteriorándose. |
| **4. Capital Allocation y Directiva** | Payout FCF sostenible (< 60%, o < 80% AFFO en REITs) con historial creciente + recompras oportunistas que reducen acciones netas (> 1,5%/año tras SBC) o reinversión de alto ROIC; directiva con track record probado e incentivos ligados a ROIC/FCF/BPA. | Buen equilibrio dividendo/recompras/M&A; acciones estables o en descenso moderado; incentivos razonables; M&A disciplinado. | Dividendo seguro pero crecimiento lento, o recompras a múltiplos exigentes / que solo compensan SBC; M&A con resultados mixtos. | Payout FCF > 85% insostenible, dilución neta continua de acciones, M&A destructor de valor ("empire building") o incentivos mal alineados. |
| **5. Perfil de Riesgo (Pre-Mortem)** | Muy baja exposición a disrupción tecnológica/regulatoria; baja concentración geográfica/clientes; tesis resistente incluso en recesión. | Riesgos identificables pero acotados y gestionables; diversificación alta; barreras regulatorias a favor. | Exposición relevante a 1-2 incertidumbres reales (transición tecnológica, litigio, regulación, divisa/aranceles) que exigen seguimiento trimestral. | Riesgo existencial o binario a 5-10 años (obsolescencia, patente clave que expira sin relevo, apalancamiento + disrupción). |
| **6. Valoración y Margen de Seguridad** | Precio actual inferior al valor intrínseco del escenario **Bear**; TSR esperado (Base) > 13%-15% anual; PER por debajo de su banda histórica con fundamentales intactos. | Precio claramente por debajo del escenario **Base** (upside DCF > 20%) y TSR Base 10%-13% anual; múltiplo razonable frente a su historia. | Precio en entorno justo (+/- 10% del escenario Base); TSR esperado 7%-10% anual (*Watchlist / Mantener*). | Sobrevalorada: cotiza cerca o por encima del escenario **Bull**; Reverse DCF exige crecimientos superiores a su historia; sin margen de seguridad. |
