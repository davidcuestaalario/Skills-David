# Tesis de Inversión: {{COMPANY_NAME}} ({{TICKER}})

> **Fecha del Informe:** {{FECHA}} | **Bolsa / Mercado:** {{MARKET}} | **Divisa:** {{CURRENCY}}
> **Precio de Cotización:** {{PRECIO_ACTUAL}} | **Capitalización:** {{MARKET_CAP}}
> **Veredicto Quality / Buy & Hold:** `{{VEREDICTO}}` *(ej. APTO — COMPRAR / APTO — WATCHLIST POR PRECIO / NO APTO)*

---

## Ficha Comparativa Estandarizada (Vista Rápida)

| Pilar / KPI | Dato / Calificación | Referencia / Comentario |
| :--- | :---: | :--- |
| **Ventas último ejercicio (CAGR 5A)** | {{VENTAS_Y_CAGR}} | [Fuente] |
| **CAGR BPA Diluido (5A) / FCF por acción (5A)** | {{CAGR_BPA_FCF}} | [Fuente] |
| **Margen Bruto / Margen Operativo (GAAP)** | {{MARGENES}} | [Fuente] |
| **ROIC (con Goodwill) / Conversión FCF** | {{ROIC_Y_CONV}} | [Fuente] |
| **Deuda Neta / EBITDA — Cobertura Intereses** | {{DEUDA_Y_COB}} | [Fuente] |
| **Rating Crediticio / Caja Neta** | {{RATING_Y_CAJA}} | [Fuente] |
| **Dividendo Yield / Payout sobre FCF** | {{DIV_Y_PAYOUT}} | [Fuente] |
| **Variación Acciones Diluidas (5A)** | {{VAR_ACCIONES}} | [Fuente] |
| **PER Actual vs Media Histórica Propia** | {{PER_VS_HIST}} | [Fuente] |
| **Rango Valor Intrínseco (Bear / Base / Bull)** | {{RANGO_VALOR}} | [compute_valuation.py] |

### Scorecard por Pilar (1 = Débil, 5 = Excepcional)

| Pilar de Calidad | Puntuación (1-5) | Síntesis en 1 línea |
| :--- | :---: | :--- |
| 1. Modelo de Negocio y Foso (Moat) | {{SCORE_MOAT}} / 5 | {{NOTA_MOAT}} |
| 2. Crecimiento y Rentabilidad (ROIC/Márgenes) | {{SCORE_QUANT}} / 5 | {{NOTA_QUANT}} |
| 3. Solidez Financiera y Balance | {{SCORE_BALANCE}} / 5 | {{NOTA_BALANCE}} |
| 4. Capital Allocation y Directiva | {{SCORE_CAPITAL}} / 5 | {{NOTA_CAPITAL}} |
| 5. Perfil de Riesgo (Pre-Mortem) | {{SCORE_RIESGO}} / 5 | {{NOTA_RIESGO}} |
| 6. Valoración y Margen de Seguridad | {{SCORE_VAL}} / 5 | {{NOTA_VAL}} |

---

## Resumen Ejecutivo (Elevator Pitch)

{{RESUMEN_EJECUTIVO_3_PARRAFOS}}

---

{{CONTENIDO_CAPITULO_0}}

---

{{CONTENIDO_CAPITULO_1}}

---

{{CONTENIDO_CAPITULO_2}}

---

{{CONTENIDO_CAPITULO_3}}

---

{{CONTENIDO_CAPITULO_4}}

---

{{CONTENIDO_CAPITULO_5}}

---

{{CONTENIDO_CAPITULO_6}}

---

## 7. Síntesis Final, Veredicto y Qué Vigilar

### 7.1 Conclusión y Veredicto Final (`Quality / Buy & Hold / Dividend Growth`)
{{CONCLUSION_Y_VEREDICTO}}

### 7.2 Qué Tiene que Salir Bien: KPIs a Vigilar en los Próximos 4 Trimestres
Lista concreta y medible para confirmar o invalidar la tesis en cada *earnings call*:

| # | KPI / Condición de Tesis | Umbral de Confirmación | Señal de Alerta / Invalidación |
| :---: | :--- | :--- | :--- |
| 1 | {{KPI_1}} | {{OK_1}} | {{ALERTA_1}} |
| 2 | {{KPI_2}} | {{OK_2}} | {{ALERTA_2}} |
| 3 | {{KPI_3}} | {{OK_3}} | {{ALERTA_3}} |
| 4 | {{KPI_4}} | {{OK_4}} | {{ALERTA_4}} |

---

## Anexo: Fuentes Utilizadas, Metodología y Gaps Oficiales

* **Fuentes Primarias Oficiales:** {{LISTA_FUENTES_PRIMARIAS}}
* **Fuentes Secundarias (solo contexto cualitativo):** {{LISTA_FUENTES_SECUNDARIAS}}
* **Gaps documentados (`Dato no disponible en la documentación oficial`):** Ver detalle completo en [99_Informe_Auditoria_Y_Gaps.md](./99_Informe_Auditoria_Y_Gaps.md).
* *Aviso:* Este informe es un ejercicio de análisis fundamental estructurado basado en fuentes públicas y no constituye asesoramiento financiero personalizado.
