# Etapas 0 y 1: Ingesta Híbrida Determinista y Extracción Documental en Paralelo

> **Objetivo:** Reunir la máxima cantidad de fuentes oficiales reales (EE. UU., Europa y documentos locales en `00_Inputs/`), calcular la serie financiera histórica y gráficos base de forma determinista con Python, e invocar un **Lote Paralelo de 4 Subagentes Extractores (`flash`)** para obtener hechos crudos, puente YTD/`10-Q`, KPIs operativos y citas literales sin saturar el contexto del Manager.

---

## 1. Etapa 0: Inicialización y Descarga Híbrida Determinista

### Paso 0.1 — Inicializar la carpeta del análisis
Ejecuta el script de inicialización (PowerShell, dentro del sandbox):

```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/init-analysis.ps1" -BaseDir "<ruta-workspace>/Analisis" -Ticker "<TICKER>" -CompanyName "<Nombre Empresa>" -Market "<US|EU|OTHER>"
```

Si el usuario ya aportó archivos locales (PDFs de 10-K/10-Q/Memorias Anuales CNMV o TXT de Earnings Transcripts), cópialos a `<ruta-analisis>/00_Inputs/` conservando los originales.

### Paso 0.2 — Verificar entorno Python
Comprueba si existe `<ruta-skill>/scripts/.venv/Scripts/python.exe`. Si no existe, ejecuta `setup-python-env.ps1`.
* Si Python no está instalado en el sistema, infórmalo al usuario (`winget install Python.Python.3.12`) y continúa en modo local/manual solo si el usuario lo solicita.

### Paso 0.3 — Ejecutar scripts de descarga oficial (requieren acceso a red)
Lanza únicamente los scripts de red aplicables al mercado de la empresa (con `BypassSandbox: true` solo en los comandos de descarga):

1. **Si `Market = US` (o ADR con `20-F` en SEC):**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/fetch_sec_edgar.py" --ticker "<TICKER>" --out "<ruta-analisis>/00_Inputs" --identity "<Nombre email@ejemplo.com>" --years 10
   ```
   *Descarga:* serie histórica XBRL `companyfacts` (10+ años), metadatos y texto Markdown limpio del último `10-K`/`20-F`, último `10-Q` y último `DEF 14A`.
2. **Si `Market = EU` (empresa europea sin filing SEC):**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/fetch_esef_eu.py" --query "<Nombre o Razon Social>" --country "<ES|FR|DE|NL|...>" --out "<ruta-analisis>/00_Inputs" --limit 5
   ```
   *Nota:* En ESEF muchas compañías cotizan bajo su razón social legal (p. ej. `"Industria de Diseno Textil"` para Inditex). Si la búsqueda comercial no devuelve resultados, prueba con la razón social legal.
3. **Siempre (US y EU — precios, capitalización, sector y dividendos):**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/fetch_market_data.py" --ticker "<TICKER_YF>" --out "<ruta-analisis>/00_Inputs" --years 10
   ```
   *(Sufijos europeos Yahoo Finance: `.MC` Madrid, `.PA` París, `.DE` Fráncfort, `.AS` Ámsterdam, `.L` Londres, `.MI` Milán).*

### Paso 0.4 — Indexado local bilingüe y cálculo financiero determinista (en sandbox, sin red)
1. **Indexar todos los PDFs/TXT de `00_Inputs/` (bilingüe EN/ES y equilibrado hasta las Notas Financieras finales):**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/index_local_docs.py" --inputs "<ruta-analisis>/00_Inputs" --out "<ruta-analisis>/00_Inputs/indexed"
   ```
   Genera archivos Markdown paginados (`[PAGE X]`) e `INDEX_DOCUMENTOS.md` cubriendo tanto la primera mitad del informe como las Notas Financieras de la segunda mitad.
2. **Calcular serie 5-10 años, ratios y 5 gráficos PNG base:**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/compute_financials_and_charts.py" --inputs "<ruta-analisis>/00_Inputs" --out-data "<ruta-analisis>/01_financials.json" --out-charts "<ruta-analisis>/Charts" --ticker "<TICKER>"
   ```
   *Revisa `01_financials.json`:* comprueba el campo `sector`/`industry` (para detectar si aplica adaptación de Bancos/Aseguradoras/REITs según Anexo 5) y verifica si algún año antiguo o partida necesita completarse con los PDFs en la Etapa 1.

---

## 2. Etapa 1: Lote Paralelo de Extractores Documentales (Modelo `flash`)

El Manager **NO lee** los documentos completos en `00_Inputs/indexed/`. Consulta `INDEX_DOCUMENTOS.md`, marca `[x]` la Tarea 0.1 en el backlog y lanza **en un mismo turno** los **4 Subagentes Extractores** (`invoke_subagent`, `TypeName: "self"`, `Model: "flash"`) usando la **Plantilla 1** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md):

| Subagente Extractor | Fichero de salida (`Scope Lock`) | Qué extrae exactamente de `00_Inputs/indexed/` |
| :--- | :--- | :--- |
| **Extractor A — Negocio, Segmentos y KPIs Operativos** | `00_Inputs/extractos/ext_01_negocio_segmentos.md` | Historia breve, modelo de ingresos, cliente B2B/B2C, desglose de ventas y margen operativo por segmento y geografía (3-5 años), cambios de perímetro (spin-offs, ventas de divisiones) y **KPIs operativos adelantados del negocio** (ARR, RPO, % ingresos recurrentes, LfL, volumen vs precio/mix, FFO/AFFO si es REIT, etc.). |
| **Extractor B — Deuda, Leases, M&A y Contabilidad** | `00_Inputs/extractos/ext_02_deuda_balance.md` | Calendario exacto de vencimientos de deuda por año, % tipo fijo vs variable, coste medio de deuda, líneas de crédito/covenants, pasivos por arrendamientos (leases), rating S&P/Moody's, Goodwill/adquisiciones recientes, SBC y reconciliación GAAP vs Non-GAAP. |
| **Extractor C — Directiva, Insiders y Capital** | `00_Inputs/extractos/ext_03_directiva_capital.md` | Datos de `DEF 14A` / Informe Anual de Gobierno Corporativo: CEO/CFO (antigüedad y track record), acciones en propiedad de insiders (*Skin in the Game*), métricas de incentivos variables (ROIC, BPA, FCF, TSR), historial de dividendos y programas de recompras. |
| **Extractor D — Puente YTD (`10-Q`), Transcript, Guidance y Riesgos** | `00_Inputs/extractos/ext_04_transcript_riesgos.md` | **Resultados YTD / último trimestre (`10-Q` / Semestral)** para conectar el último cierre anual con el presente, guidance oficial vigente para el año en curso, citas textuales clave del CEO/CFO, preguntas incómodas de analistas en el Q&A y top 5-8 riesgos específicos de *Item 1A*. |

> **Regla de Oro de la Etapa 1:**
> * Si no existe algún documento (p. ej., no hay transcript ni `DEF 14A`), el extractor escribe literalmente `Dato no disponible en la documentación oficial`.
> * Tras lanzar los 4 extractores en paralelo, **detén tu turno** y espera sus bloques `[OPENSPEC_STATUS: COMPLETED]`.
