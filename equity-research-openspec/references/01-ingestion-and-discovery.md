# Etapas 0 y 1: Ingesta Híbrida Determinista y Extracción Documental en Paralelo

> **Objetivo:** Reunir la máxima cantidad de fuentes oficiales reales (EE. UU., Europa y documentos locales en `00_Inputs/`), calcular la serie financiera histórica y gráficos base de forma determinista con Python, y lanzar un **Lote Paralelo de Subagentes Extractores (`flash`)** para obtener hechos crudos y citas literales sin saturar la ventana de contexto del Manager.

---

## 1. Etapa 0: Inicialización y Descarga Híbrida Determinista

### Paso 0.1 — Inicializar la carpeta del análisis
Ejecuta el script de inicialización (PowerShell, dentro del sandbox):

```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/init-analysis.ps1" -BaseDir "<ruta-workspace>/Analisis" -Ticker "<TICKER>" -CompanyName "<Nombre Empresa>" -Market "<US|EU|OTHER>"
```

Esto crea `Analisis/<TICKER>_<YYYY-MM>/` con `00_Inputs/`, `00_Inputs/extractos/`, `Borradores/`, `Charts/` y las plantillas base.

Si el usuario ya aportó archivos locales (PDFs de 10-K/10-Q/Annual Reports o TXT de Earnings Transcripts), cópialos primero a `<ruta-analisis>/00_Inputs/` respetando los originales.

### Paso 0.2 — Verificar entorno Python
Comprueba si existe el `.venv` en `<ruta-skill>/scripts/.venv/Scripts/python.exe`. Si no existe, ejecuta `setup-python-env.ps1`.
* Si Python no está instalado en el sistema, infórmalo al usuario (comando `winget install Python.Python.3.12`) y continúa en **modo local/manual** solo si el usuario así lo decide.

### Paso 0.3 — Ejecutar scripts de descarga oficial (requieren acceso a red)
Lanza únicamente los scripts de red aplicables al mercado de la empresa (con `BypassSandbox: true` solo en los comandos de descarga):

1. **Si `Market = US` (o ADR con `20-F` en SEC):**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/fetch_sec_edgar.py" --ticker "<TICKER>" --out "<ruta-analisis>/00_Inputs" --identity "<Nombre email@ejemplo.com>" --years 10
   ```
   *Descarga automáticamente:* serie histórica XBRL `companyfacts` (10 años), metadatos de filings, y secciones limpias en Markdown del último `10-K`/`20-F`, último `10-Q` y último `DEF 14A` (Proxy Statement para *Skin in the Game* e incentivos).
2. **Si `Market = EU` (empresa europea sin filing SEC):**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/fetch_esef_eu.py" --query "<Nombre Empresa>" --country "<ES|FR|DE|NL|...>" --out "<ruta-analisis>/00_Inputs" --limit 5
   ```
   *Descarga automáticamente:* metadatos e informes anuales ESEF/iXBRL disponibles en `filings.xbrl.org/api`.
3. **Siempre (US y EU — precios, capitalización y dividendos):**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/fetch_market_data.py" --ticker "<TICKER_YF>" --out "<ruta-analisis>/00_Inputs" --years 10
   ```
   *(Recuerda que para Europa en Yahoo Finance se añade sufijo: `.MC` Madrid, `.PA` París, `.DE` Fráncfort, `.AS` Ámsterdam, `.L` Londres).*

### Paso 0.4 — Indexado local y cálculo financiero determinista (en sandbox, sin red)
1. **Indexar todos los PDFs/TXT de `00_Inputs/`** (incluidos los aportados por el usuario, como transcripts o informes europeos):
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/index_local_docs.py" --inputs "<ruta-analisis>/00_Inputs" --out "<ruta-analisis>/00_Inputs/indexed"
   ```
   Esto genera archivos Markdown paginados (`[PAGE X]`) y un `INDEX_DOCUMENTOS.md` ligero que indica en qué páginas aparecen términos clave (`segment`, `debt`, `maturity`, `goodwill`, `repurchase`, `dividend`, `risk factors`, `compensation`).
2. **Calcular serie 5-10 años, ratios y 5 gráficos PNG base:**
   ```powershell
   "<python-venv>" "<ruta-skill>/scripts/compute_financials_and_charts.py" --inputs "<ruta-analisis>/00_Inputs" --out-data "<ruta-analisis>/01_financials.json" --out-charts "<ruta-analisis>/Charts" --ticker "<TICKER>"
   ```
   *Revisa el resumen JSON generado (`01_financials.json`):* detecta de inmediato si faltan años, si faltan métricas de balance (típico en empresas europeas sin XBRL completo) o si hace falta complementar con extracción manual de los PDFs en Etapa 1.

---

## 2. Etapa 1: Lote Paralelo de Extractores Documentales (Modelo `flash`)

El Manager **NO lee** los documentos completos en `00_Inputs/indexed/`. En su lugar, consulta `INDEX_DOCUMENTOS.md` (ligero) y lanza **en un mismo turno** entre **2 y 4 Subagentes Extractores** (`invoke_subagent`, `TypeName: "self"`, `Model: "flash"`) usando la **Plantilla 1** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md):

| Subagente Extractor | Fichero de salida (`Scope Lock`) | Qué extrae de `00_Inputs/indexed/` |
| :--- | :--- | :--- |
| **Extractor A — Negocio y Segmentos** | `00_Inputs/extractos/ext_01_negocio_segmentos.md` | Historia breve, qué vende, cliente B2B/B2C, desglose exacto de ventas y beneficio por segmento y geografía (últimos 3-5 años), cambios de perímetro (spin-offs, reorganizaciones). |
| **Extractor B — Deuda, M&A y Contabilidad** | `00_Inputs/extractos/ext_02_deuda_balance.md` | Calendario exacto de vencimientos de deuda por año, tipo fijo vs variable, tipos de interés medios, covenants/líneas de crédito, rating S&P/Moody's, desglose de Goodwill/adquisiciones recientes, SBC (*Stock-Based Compensation*) y reconciliación GAAP vs Non-GAAP. |
| **Extractor C — Directiva, Insiders y Capital** | `00_Inputs/extractos/ext_03_directiva_capital.md` | Datos de `DEF 14A` / Annual Report: equipo directivo (antigüedad y track record), acciones en propiedad de insiders (*Skin in the Game*), métricas de incentivos (EPS, ROIC, TSR), política de dividendos y autorizaciones/ejecuciones de recompras. |
| **Extractor D — Transcript, Guidance y Riesgos** | `00_Inputs/extractos/ext_04_transcript_riesgos.md` | Citas textuales clave del CEO/CFO en la última call, guidance oficial, temas calientes del Q&A (preguntas incómodas de analistas), y top 5-8 riesgos materiales de *Item 1A Risk Factors*. |

> **Regla de Oro de la Etapa 1:**
> * Si no existe algún documento (p. ej., no hay transcript ni `DEF 14A`), el extractor lo indica explícitamente como `Dato no disponible en la documentación oficial` y, **solo si se le autoriza para contexto cualitativo**, puede complementar con búsqueda web controlada etiquetando `[Fuente secundaria: ...]`.
> * Tras lanzar los extractores en paralelo, **detén tu turno** y espera sus respuestas `[OPENSPEC_STATUS: COMPLETED]`.
