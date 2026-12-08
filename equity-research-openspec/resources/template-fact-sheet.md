# Fact Sheet Financiero Maestro (Verdad Única Congelada) — {{COMPANY_NAME}} ({{TICKER}})

> **Contrato Inmutable de Datos:** Todos los subagentes redactores DEBEN usar exclusivamente las cifras de este documento y los extractos oficiales referenciados. Prohibido recalcular a ojo o cambiar de unidad.
> **Fecha de corte:** {{FECHA}} | **Mercado:** {{MARKET}} | **Sector:** {{SECTOR}} | **Divisa:** {{CURRENCY}} | **Unidad estándar en tablas:** `{{CURRENCY}} millones` (salvo datos por acción y porcentajes).

---

## 1. Snapshot de Mercado y Cotización

| Métrica | Valor | Fuente |
| :--- | :--- | :--- |
| Precio de cotización | {{PRECIO_ACTUAL}} | [yfinance] |
| Capitalización bursátil (Market Cap) | {{MARKET_CAP}} | [yfinance] |
| Enterprise Value (EV) | {{ENTERPRISE_VALUE}} | [Calculado] |
| Acciones diluidas (último periodo) | {{SHARES_DILUTED}} | [10-K/10-Q] |
| Rango 52 semanas (Mín - Máx) | {{RANGO_52S}} | [yfinance] |
| Drawdown desde máximo histórico / 10A | {{DRAWDOWN}} | [yfinance] |
| Dividendo anual / Rentabilidad por dividendo (Yield) | {{DIV_YIELD}} | [yfinance / 10-K] |
| PER Actual (TTM GAAP / Non-GAAP) | {{PER_ACTUAL}} | [Calculado] |
| PER Histórico Propio (Media / Mediana 5-10A) | {{PER_HISTORICO}} | [01_financials.json] |

---

## 2. Serie Financiera Histórica Anual (5-10 Años — `{{CURRENCY}} millones`, Base GAAP/IFRS salvo indicación)

| Año Fiscal (Cierre) | Ventas | Crec. YoY | Margen Bruto | EBIT | Margen EBIT | Beneficio Neto | BPA Diluido | OCF | CapEx | FCF | Margen FCF | Acciones Diluidas |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| {{SERIE_HISTORICA_FILAS}} | | | | | | | | | | | | |

### Tasas de Crecimiento Compuesto (CAGR) y Rentabilidad del Capital

| Métrica | 3 Años | 5 Años | 9-10 Años (si disp.) | Último Año | Fuente |
| :--- | :---: | :---: | :---: | :---: | :--- |
| CAGR Ventas | {{CAGR_REV_3}} | {{CAGR_REV_5}} | {{CAGR_REV_10}} | {{REV_YOY}} | [01_financials.json] |
| CAGR EBIT | {{CAGR_EBIT_3}} | {{CAGR_EBIT_5}} | {{CAGR_EBIT_10}} | {{EBIT_YOY}} | [01_financials.json] |
| CAGR BPA Diluido | {{CAGR_EPS_3}} | {{CAGR_EPS_5}} | {{CAGR_EPS_10}} | {{EPS_YOY}} | [01_financials.json] |
| CAGR FCF por acción | {{CAGR_FCFPS_3}} | {{CAGR_FCFPS_5}} | {{CAGR_FCFPS_10}} | {{FCFPS_YOY}} | [01_financials.json] |
| ROIC (con Goodwill) | {{ROIC_3}} | {{ROIC_5}} | {{ROIC_10}} | {{ROIC_LAST}} | [01_financials.json] |
| ROCE / ROE | {{ROCE_3}} | {{ROCE_5}} | {{ROCE_10}} | {{ROCE_LAST}} | [01_financials.json] |
| Conversión FCF / Beneficio Neto | {{CONV_3}} | {{CONV_5}} | {{CONV_10}} | {{CONV_LAST}} | [01_financials.json] |

*(Nota sobre reconciliación GAAP vs Non-GAAP, SBC y adaptación sectorial si es Banco/Aseguradora/REIT: {{NOTA_GAAP_NONGAAP_SBC}})*

### 2B. Puente YTD / Último Trimestre (`10-Q` / Semestral) y Guidance Vigente
*(Conecta el último cierre anual con el presente para evitar valorar con cifras desfasadas o ignorar spin-offs/M&A recientes)*

| Métrica Trimestral / YTD (`{{PERIODO_YTD}}`) | Valor / Variación YoY | Guidance Oficial Ejercicio en Curso | Eventos de Perímetro (Spin-offs / M&A) |
| :--- | :---: | :---: | :--- |
| {{PUENTE_YTD_Y_GUIDANCE}} | | | |

---

## 3. Desglose por Segmentos, Geografía y KPIs Operativos

### 3A. Por Segmento de Negocio y Geografía (Último Ejercicio / YTD)
| Segmento | Ventas ({{CURRENCY}} M) | % del Total | Crec. YoY (Orgánico) | Margen Operativo | Fuente |
| :--- | :---: | :---: | :---: | :---: | :--- |
| {{TABLA_SEGMENTOS}} | | | | | |

| Región Geográfica | Ventas ({{CURRENCY}} M) | % del Total | Fuente |
| :--- | :---: | :---: | :--- |
| {{TABLA_GEOGRAFIA}} | | | |

### 3B. KPIs Operativos Específicos del Modelo de Negocio
*(Ej. ARR, RPO, % Ingresos Recurrentes/Suscripción, Net Retention, Volumen vs Precio/Mix, Ventas Comparables LfL, Billed Issuance, FFO/AFFO)*

| KPI Operativo Adelantado | Último Valor | Evolución / Tendencia | Fuente |
| :--- | :---: | :---: | :--- |
| {{TABLA_KPIS_OPERATIVOS}} | | | |

---

## 4. Balance, Deuda, Arrendamientos, Goodwill y Liquidez

| Partida / Ratio | Valor ({{CURRENCY}} M o ratio) | Nota / Fuente |
| :--- | :---: | :--- |
| Caja, equivalentes e inversiones a CP (sin doble conteo) | {{CAJA}} | [10-K/10-Q] |
| Deuda Financiera Total (CP + LP) | {{DEUDA_TOTAL}} | [10-K/10-Q] |
| Pasivos por Arrendamientos Operativos (ASC 842 / IFRS 16) | {{PASIVOS_LEASES}} | [10-K / 01_financials.json] |
| Deuda Neta Financiera (o Caja Neta si negativa) | {{DEUDA_NETA}} | [Calculado] |
| EBITDA (EBIT + D&A) | {{EBITDA}} | [Calculado] |
| **Deuda Neta / EBITDA** | {{DEUDA_NETA_EBITDA}} | [Calculado] |
| Gasto por Intereses / **Cobertura (EBIT / Intereses)** | {{COBERTURA_INTERESES}} | [10-K/10-Q] |
| Patrimonio Neto / Autonomía Financiera (%) | {{PATRIMONIO_NETO}} | [10-K/10-Q] |
| Goodwill e Intangibles (% del Activo Total) | {{GOODWILL_INTANGIBLES}} | [10-K/10-Q] |
| Tipo de deuda (% Fijo vs Variable) y coste medio | {{TIPO_DEUDA}} | [Nota Deuda] |
| Rating Crediticio (S&P / Moody's) | {{RATING_CREDITICIO}} | [10-K/Transcript] |
| Calendario de vencimientos próximos 5 años | {{CALENDARIO_VENCIMIENTOS}} | [Nota Deuda] |

---

## 5. Capital Allocation, Dividendos, Recompras vs SBC e Insiders

* **Dividendos pagados (último año) / Payout sobre FCF / Años consecutivos de subida:** {{DATOS_DIVIDENDO}}
* **Recompras brutas vs SBC (dilución) y retorno neto real:** {{DATOS_RECOMPRAS_SBC}}
* **Variación neta acumulada de acciones diluidas (5A):** {{VAR_ACCIONES_5A}}
* **Propiedad de Insiders (*Skin in the Game*) e Incentivos (`DEF 14A`):** {{DATOS_INSIDERS}}

---

## 6. Gráficos Deterministas Disponibles (`Charts/`)

* `Charts/01_ingresos_beneficio_fcf.png` (en `Borradores/` enlazar como `../Charts/01_ingresos_beneficio_fcf.png`)
* `Charts/02_margenes.png`
* `Charts/03_rentabilidad_capital.png`
* `Charts/04_caja_y_retorno_accionista.png`
* `Charts/05_per_historico.png`
* *(Se generará en Etapa 4B: `Charts/06_valoracion_escenarios.png`)*

---

## 7. Gaps de Datos Oficiales Detectados

* {{LISTA_GAPS_OFICIALES}}
