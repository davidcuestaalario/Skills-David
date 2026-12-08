# Resumen Ejecutivo para el Humano — {{COMPANY_NAME}} ({{TICKER}})

> **Documento exclusivo para el inversor humano (PROHIBIDO para subagentes).**
> **Fecha:** {{FECHA}} | **Mercado:** {{MARKET}} | **Divisa base:** {{CURRENCY}}

---

## 1. Inventario de Fuentes Recopiladas

| Fuente | Estado | Archivo / Procedencia |
| :--- | :---: | :--- |
| Informes Anuales (`10-K` / `20-F` / `ESEF`) | `{{ESTADO_10K}}` | `{{REF_10K}}` |
| Último Informe Trimestral (`10-Q` / Semestral) | `{{ESTADO_10Q}}` | `{{REF_10Q}}` |
| Serie Histórica XBRL (5-10 años) | `{{ESTADO_XBRL}}` | `{{REF_XBRL}}` |
| Proxy Statement / Insiders (`DEF 14A`) | `{{ESTADO_DEF14A}}` | `{{REF_DEF14A}}` |
| Earnings Call Transcript | `{{ESTADO_TRANSCRIPT}}` | `{{REF_TRANSCRIPT}}` |
| Cotización y Serie Histórica (`yfinance`) | `{{ESTADO_MARKET}}` | `{{REF_MARKET}}` |
| Documentos Adicionales del Usuario (`00_Inputs/`) | `{{ESTADO_LOCAL}}` | `{{REF_LOCAL}}` |

### Gaps de Información Detectados (antes de redactar)
* {{GAPS_DETECTADOS}}

---

## 2. Foto Rápida Financiera (Congelada en `01_Fact_Sheet_Financiero.md`)

* **Precio actual / Capitalización:** `{{PRECIO_ACTUAL}}` / `{{MARKET_CAP}}`
* **Ventas último ejercicio (CAGR 5A):** `{{VENTAS_ULTIMO}}` (`{{CAGR_VENTAS_5A}}`)
* **Margen Bruto / Margen Operativo (GAAP):** `{{MARGEN_BRUTO}}` / `{{MARGEN_OPERATIVO}}`
* **ROIC / Conversión FCF:** `{{ROIC_ULTIMO}}` / `{{FCF_CONVERSION}}`
* **Deuda Neta / EBITDA (Rating):** `{{DEUDA_NETA_EBITDA}}` (`{{RATING}}`)
* **PER Actual vs Media Propia 5-10A:** `{{PER_ACTUAL}}` vs `{{PER_HISTORICO}}`

---

## 3. Ejes y Debates Clave de Esta Tesis

Los subagentes redactores enfocarán su investigación en responder estas preguntas específicas descubiertas en la documentación oficial:

1. **{{EJE_1_TITULO}}:** {{EJE_1_DESCRIPCION}}
2. **{{EJE_2_TITULO}}:** {{EJE_2_DESCRIPCION}}
3. **{{EJE_3_TITULO}}:** {{EJE_3_DESCRIPCION}}

---

## 4. Plan de Ejecución Propuesto y Decisiones Pendientes

* **Bloque 1 (Redacción Paralela):** Lote 1 (Cap. 0, 1, 2) -> Lote 2 (Cap. 3, 4, 5).
* **Pausa #2 (Antes de Cap. 6):** Te presentaré la propuesta de supuestos Bear/Base/Bull para aprobar antes de calcular el DCF y la sensibilidad en Python.
* **Bloque 3 (Auditoría y Ensamblado):** `audit-analysis.ps1` + Subagente Auditor -> `Informe_Final_{{TICKER}}_{{YYYY_MM}}.md`.

### Preguntas para el Humano antes de continuar (Pausa #1)
1. {{PREGUNTA_1_HUMANO}}
2. ¿Quieres aportar algún documento adicional en `00_Inputs/` (p. ej. último Earnings Transcript) o autorizas iniciar el Lote 1 con las fuentes actuales?
