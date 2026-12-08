#!/usr/bin/env python3
"""
Calculo determinista de serie historica (5-10 anos), ratios fundamentales y 5 graficos PNG
para Equity Research OpenSpec:
  - Consume sec_companyfacts.json (prioritario para US) y/o market_data.json (yfinance)
  - Resuelve colisiones de calendarios 52/53 semanas (cierres a inicios de enero),
    rellena huecos pre-ASC 606 sin pisar tags nuevos y evita doble conteo en Caja y Deuda.
  - Genera 01_financials.json (Verdad Unica numerica) y 5 graficos PNG en Charts/ (matplotlib).
"""

import argparse
import json
import math
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np


# Etiquetas XBRL US-GAAP ordenadas por prioridad estricta.
# Nota: Caja y Deuda separan tags combinados de tags desglosados para evitar doble conteo.
XBRL_TAGS = {
    "revenue": [
        "RevenueFromContractWithCustomerExcludingAssessedTax",
        "RevenueFromContractWithCustomerIncludingAssessedTax",
        "SalesRevenueNet",
        "Revenues",
    ],
    "gross_profit": ["GrossProfit"],
    "cost_of_revenue": ["CostOfGoodsAndServicesSold", "CostOfRevenue", "CostOfGoodsSold"],
    "operating_income": ["OperatingIncomeLoss"],
    "net_income": ["NetIncomeLoss"],
    "eps_diluted": ["EarningsPerShareDiluted"],
    "shares_diluted": ["WeightedAverageNumberOfDilutedSharesOutstanding"],
    "ocf": ["NetCashProvidedByUsedInOperatingActivities"],
    "capex": [
        "PaymentsToAcquirePropertyPlantAndEquipment",
        "PaymentsToAcquireProductiveAssets",
        "CapitalExpendituresIncurredButNotYetPaid",
    ],
    "dividends_paid": ["PaymentsOfDividendsCommonStock", "PaymentsOfDividends"],
    "buybacks": ["PaymentsForRepurchaseOfCommonStock"],
    "sbc": ["ShareBasedCompensation"],
    "depreciation_amortization": [
        "DepreciationDepletionAndAmortization",
        "DepreciationAndAmortization",
    ],
    "interest_expense": ["InterestExpense", "InterestExpenseDebt"],
    "tax_expense": ["IncomeTaxExpenseBenefit"],
    "pretax_income": [
        "IncomeLossFromContinuingOperationsBeforeIncomeTaxesExtraordinaryItemsNoncontrollingInterest",
        "IncomeLossFromContinuingOperationsBeforeIncomeTaxesMinorityInterestAndIncomeLossFromEquityMethodInvestments",
    ],
    "cash_combined": ["CashCashEquivalentsAndShortTermInvestments"],
    "cash_only": ["CashAndCashEquivalentsAtCarryingValue"],
    "short_term_investments": ["ShortTermInvestments", "MarketableSecuritiesCurrent"],
    "debt_combined": [
        "DebtAndCapitalLeaseObligations",
        "LongTermDebtAndCapitalLeaseObligationsIncludingCurrentMaturities",
    ],
    "debt_current": ["DebtCurrent", "LongTermDebtCurrent", "ShortTermBorrowings"],
    "debt_long_term_noncurrent": ["LongTermDebtNoncurrent"],
    "debt_long_term_ fallback": ["LongTermDebt"],
    "operating_lease_liability": ["OperatingLeaseLiability"],
    "operating_lease_current": ["OperatingLeaseLiabilityCurrent"],
    "operating_lease_noncurrent": ["OperatingLeaseLiabilityNoncurrent"],
    "equity": [
        "StockholdersEquity",
        "StockholdersEquityIncludingPortionAttributableToNoncontrollingInterest",
    ],
    "total_assets": ["Assets"],
    "goodwill": ["Goodwill"],
    "intangibles": ["IntangibleAssetsNetExcludingGoodwill", "FiniteLivedIntangibleAssetsNet"],
}


def safe_div(a: float | None, b: float | None) -> float | None:
    if a is None or b is None or b == 0:
        return None
    return a / b


def calc_cagr(start_val: float | None, end_val: float | None, n_years: int) -> float | None:
    if start_val is None or end_val is None or n_years <= 0:
        return None
    if start_val <= 0 or end_val <= 0:
        return None
    return ((end_val / start_val) ** (1.0 / n_years) - 1.0) * 100.0


def normalize_fiscal_year_from_end_date(end_date: str) -> int | None:
    """
    Evita colisiones en calendarios 52/53 semanas donde un cierre de diciembre cae
    entre el 1 y el 15 de enero del ano siguiente (ej. 2025-01-03 vs 2025-12-28).
    """
    try:
        parts = end_date.split("-")
        yr = int(parts[0])
        mo = int(parts[1]) if len(parts) > 1 else 12
        dy = int(parts[2]) if len(parts) > 2 else 31
        if mo == 1 and dy <= 15:
            return yr - 1
        return yr
    except Exception:
        return None


def extract_xbrl_annual_series(companyfacts: dict, max_years: int = 10) -> tuple[dict[int, dict[str, float]], dict[int, str]]:
    us_gaap = companyfacts.get("facts", {}).get("us-gaap", {})
    ifrs = companyfacts.get("facts", {}).get("ifrs-full", {})
    taxonomy = us_gaap if us_gaap else ifrs

    annual_by_year: dict[int, dict[str, float]] = {}
    period_end_by_year: dict[int, str] = {}

    for metric, tag_list in XBRL_TAGS.items():
        metric_clean = metric.strip()
        filled_for_metric: dict[int, tuple[str, float, str]] = {}

        for tag in tag_list:
            tag_obj = taxonomy.get(tag)
            if not tag_obj:
                continue
            units = tag_obj.get("units", {})
            unit_key = "USD/shares" if metric_clean == "eps_diluted" else ("shares" if metric_clean == "shares_diluted" else None)
            if unit_key is None or unit_key not in units:
                unit_key = next(iter(units.keys()), None)
            entries = units.get(unit_key, []) if unit_key else []

            # Recolectar candidatos de ESTE tag (quedandose con el filing mas reciente por ano)
            tag_candidates: dict[int, tuple[str, float, str]] = {}
            for e in entries:
                form = str(e.get("form", ""))
                if form not in {"10-K", "20-F", "10-K/A", "20-F/A"}:
                    continue
                # Descartar sub-segmentos dimensionales si el nodo incluye 'segment'
                if e.get("segment"):
                    continue

                val = e.get("val")
                end_date = str(e.get("end", ""))
                filed = str(e.get("filed", ""))
                if val is None or len(end_date) < 10:
                    continue

                # Para metricas de flujo (tienen 'start'), exigir ventana anual (~330 a 385 dias)
                start_date = e.get("start")
                if start_date:
                    try:
                        y1, m1, d1 = map(int, str(start_date).split("-"))
                        y2, m2, d2 = map(int, end_date.split("-"))
                        approx_days = (y2 - y1) * 365 + (m2 - m1) * 30 + (d2 - d1)
                        if approx_days < 330 or approx_days > 385:
                            continue
                    except Exception:
                        continue
                else:
                    # Para metricas de balance (instantaneas), si viene 'frame' trimestral Q1/Q2/Q3, saltar
                    frame = str(e.get("frame", ""))
                    if frame and any(q in frame for q in ("Q1I", "Q2I", "Q3I")):
                        continue

                fy = normalize_fiscal_year_from_end_date(end_date)
                if fy is None:
                    continue

                if fy not in tag_candidates or filed >= tag_candidates[fy][0]:
                    tag_candidates[fy] = (filed, float(val), end_date)

            # Solo rellenar anos que NO hayan sido cubiertos por un tag de mayor prioridad
            for fy, cand in tag_candidates.items():
                if fy not in filled_for_metric:
                    filled_for_metric[fy] = cand

        for fy, (_, val, end_dt) in filled_for_metric.items():
            annual_by_year.setdefault(fy, {})[metric_clean] = val
            if metric_clean == "revenue" or fy not in period_end_by_year:
                period_end_by_year[fy] = end_dt

    # Filtrar anos fantasma sin metricas troncales (ej. solo un dato aislado de balance antiguo)
    valid_years = [
        yr
        for yr in sorted(annual_by_year.keys())
        if any(k in annual_by_year[yr] for k in ("revenue", "net_income", "ocf"))
    ][-max_years:]

    return {yr: annual_by_year[yr] for yr in valid_years}, {yr: period_end_by_year.get(yr, f"{yr}-12-31") for yr in valid_years}


def extract_yfinance_fallback(market_data: dict) -> tuple[dict[int, dict[str, float]], dict[int, str]]:
    fb = market_data.get("financials_fallback", {})
    inc = fb.get("income_stmt", {})
    bs = fb.get("balance_sheet", {})
    cf = fb.get("cashflow", {})

    all_dates = sorted(set(list(inc.keys()) + list(bs.keys()) + list(cf.keys())))
    out: dict[int, dict[str, float]] = {}
    period_ends: dict[int, str] = {}

    for date_str in all_dates:
        if len(date_str) < 4:
            continue
        yr = normalize_fiscal_year_from_end_date(date_str[:10]) or int(date_str[:4])

        def pick(section: dict, keys: list[str]) -> float | None:
            rows = section.get(date_str, {})
            for k in keys:
                if k in rows and isinstance(rows[k], (int, float)):
                    return float(rows[k])
            return None

        rec = out.setdefault(yr, {})
        period_ends[yr] = date_str[:10]
        mapping = [
            ("revenue", inc, ["Total Revenue", "Operating Revenue"]),
            ("gross_profit", inc, ["Gross Profit"]),
            ("operating_income", inc, ["Operating Income", "EBIT"]),
            ("net_income", inc, ["Net Income", "Net Income Common Stockholders"]),
            ("eps_diluted", inc, ["Diluted EPS"]),
            ("shares_diluted", inc, ["Diluted Average Shares"]),
            ("interest_expense", inc, ["Interest Expense"]),
            ("tax_expense", inc, ["Tax Provision"]),
            ("pretax_income", inc, ["Pretax Income"]),
            ("ocf", cf, ["Operating Cash Flow"]),
            ("capex", cf, ["Capital Expenditure"]),
            ("dividends_paid", cf, ["Cash Dividends Paid"]),
            ("buybacks", cf, ["Repurchase Of Capital Stock"]),
            ("sbc", cf, ["Stock Based Compensation"]),
            ("depreciation_amortization", cf, ["Depreciation And Amortization"]),
            ("cash_combined", bs, ["Cash Cash Equivalents And Short Term Investments"]),
            ("cash_only", bs, ["Cash And Cash Equivalents"]),
            ("debt_combined", bs, ["Total Debt"]),
            ("debt_long_term_noncurrent", bs, ["Long Term Debt"]),
            ("debt_current", bs, ["Current Debt"]),
            ("equity", bs, ["Stockholders Equity", "Common Stock Equity"]),
            ("total_assets", bs, ["Total Assets"]),
            ("goodwill", bs, ["Goodwill"]),
        ]
        for field, sec, keys in mapping:
            v = pick(sec, keys)
            if v is not None:
                if field in {"capex", "dividends_paid", "buybacks"}:
                    v = abs(v)
                rec[field] = v

    out = {yr: rec for yr, rec in out.items() if rec}
    return out, period_ends


def resolve_cash(d: dict[str, float]) -> float | None:
    """Evita duplicar inversiones a corto plazo si ya existe el tag agregado."""
    if d.get("cash_combined") is not None:
        return d["cash_combined"]
    if d.get("cash_only") is not None:
        return d["cash_only"] + (d.get("short_term_investments") or 0.0)
    return None


def resolve_debt_and_leases(d: dict[str, float]) -> tuple[float | None, float | None]:
    """
    Resuelve deuda financiera total sin duplicar porcion corriente, y extrae pasivos por
    arrendamiento operativo (ASC 842 / IFRS 16) por separado para transparencia sectorial.
    """
    leases = d.get("operating_lease_liability")
    if leases is None and (d.get("operating_lease_current") is not None or d.get("operating_lease_noncurrent") is not None):
        leases = (d.get("operating_lease_current") or 0.0) + (d.get("operating_lease_noncurrent") or 0.0)

    if d.get("debt_long_term_noncurrent") is not None or d.get("debt_current") is not None:
        debt_fin = (d.get("debt_long_term_noncurrent") or 0.0) + (d.get("debt_current") or 0.0)
        if debt_fin > 0 or d.get("debt_long_term_noncurrent") is not None:
            return debt_fin, leases

    if d.get("debt_combined") is not None:
        return d["debt_combined"], leases

    if d.get("debt_long_term_fallback") is not None:
        return d["debt_long_term_fallback"], leases

    return None, leases


def compute_annual_metrics(
    raw_by_year: dict[int, dict[str, float]],
    period_ends: dict[int, str],
    price_history: list[dict],
) -> list[dict]:
    year_close: dict[int, float] = {}
    for pt in price_history:
        yr = int(pt["date"][:4])
        year_close[yr] = float(pt["close"])

    rows = []
    prev_rev = None
    for yr in sorted(raw_by_year.keys()):
        d = raw_by_year[yr]
        rev = d.get("revenue")
        gp = d.get("gross_profit")
        if gp is None and rev is not None and d.get("cost_of_revenue") is not None:
            gp = rev - d["cost_of_revenue"]
        ebit = d.get("operating_income")
        ni = d.get("net_income")
        eps = d.get("eps_diluted")
        shares = d.get("shares_diluted")
        if eps is None and ni is not None and shares:
            eps = ni / shares
        ocf = d.get("ocf")
        capex = abs(d["capex"]) if d.get("capex") is not None else None
        fcf = (ocf - capex) if (ocf is not None and capex is not None) else None
        fcf_per_share = safe_div(fcf, shares)

        da = d.get("depreciation_amortization")
        ebitda = (ebit + da) if (ebit is not None and da is not None) else None

        cash = resolve_cash(d)
        debt_total, lease_liab = resolve_debt_and_leases(d)
        net_debt = (debt_total - cash) if (debt_total is not None and cash is not None) else None

        equity = d.get("equity")
        tax_rate = 0.21
        if d.get("tax_expense") is not None and d.get("pretax_income") and d["pretax_income"] > 0:
            tr = d["tax_expense"] / d["pretax_income"]
            if 0.0 <= tr <= 0.45:
                tax_rate = tr

        nopat = ebit * (1.0 - tax_rate) if ebit is not None else None
        invested_capital = (equity + net_debt) if (equity is not None and net_debt is not None) else None
        roic = (safe_div(nopat, invested_capital) * 100.0) if (nopat is not None and invested_capital and invested_capital > 0) else None
        roce = (safe_div(ebit, invested_capital) * 100.0) if (ebit is not None and invested_capital and invested_capital > 0) else None
        roe = (safe_div(ni, equity) * 100.0) if (ni is not None and equity and equity > 0) else None

        rev_yoy = ((rev / prev_rev - 1.0) * 100.0) if (rev is not None and prev_rev and prev_rev > 0) else None
        if rev is not None:
            prev_rev = rev

        close_yr = year_close.get(yr)
        pe_yr = (close_yr / eps) if (close_yr and eps and eps > 0) else None

        div_paid = abs(d["dividends_paid"]) if d.get("dividends_paid") is not None else None
        payout_fcf = (safe_div(div_paid, fcf) * 100.0) if (div_paid is not None and fcf and fcf > 0) else None

        def to_m(v: float | None) -> float | None:
            return round(v / 1e6, 2) if v is not None else None

        def r2(v: float | None) -> float | None:
            return round(v, 2) if v is not None and not math.isnan(v) else None

        rows.append(
            {
                "year": yr,
                "period_end": period_ends.get(yr, f"{yr}-12-31"),
                "revenue_m": to_m(rev),
                "revenue_yoy_pct": r2(rev_yoy),
                "gross_profit_m": to_m(gp),
                "gross_margin_pct": r2(safe_div(gp, rev) * 100.0 if safe_div(gp, rev) is not None else None),
                "ebit_m": to_m(ebit),
                "operating_margin_pct": r2(safe_div(ebit, rev) * 100.0 if safe_div(ebit, rev) is not None else None),
                "ebitda_m": to_m(ebitda),
                "net_income_m": to_m(ni),
                "net_margin_pct": r2(safe_div(ni, rev) * 100.0 if safe_div(ni, rev) is not None else None),
                "eps_diluted": r2(eps),
                "shares_diluted_m": to_m(shares),
                "ocf_m": to_m(ocf),
                "capex_m": to_m(capex),
                "fcf_m": to_m(fcf),
                "fcf_margin_pct": r2(safe_div(fcf, rev) * 100.0 if safe_div(fcf, rev) is not None else None),
                "fcf_per_share": r2(fcf_per_share),
                "fcf_conversion_pct": r2(safe_div(fcf, ni) * 100.0 if (fcf is not None and ni and ni > 0) else None),
                "dividends_paid_m": to_m(div_paid),
                "payout_fcf_pct": r2(payout_fcf),
                "buybacks_m": to_m(abs(d["buybacks"])) if d.get("buybacks") is not None else None,
                "sbc_m": to_m(d.get("sbc")),
                "cash_m": to_m(cash),
                "debt_total_m": to_m(debt_total),
                "operating_lease_liability_m": to_m(lease_liab),
                "net_debt_m": to_m(net_debt),
                "net_debt_to_ebitda": r2(safe_div(net_debt, ebitda)) if (net_debt is not None and ebitda and ebitda > 0) else None,
                "interest_expense_m": to_m(abs(d["interest_expense"])) if d.get("interest_expense") is not None else None,
                "interest_coverage": r2(safe_div(ebit, abs(d["interest_expense"]))) if (ebit is not None and d.get("interest_expense") and abs(d["interest_expense"]) > 0) else None,
                "equity_m": to_m(equity),
                "total_assets_m": to_m(d.get("total_assets")),
                "goodwill_m": to_m(d.get("goodwill")),
                "intangibles_ex_goodwill_m": to_m(d.get("intangibles")),
                "roic_pct": r2(roic),
                "roce_pct": r2(roce),
                "roe_pct": r2(roe),
                "year_end_price": r2(close_yr),
                "pe_ratio": r2(pe_yr),
            }
        )
    return rows


def style_ax(ax, title: str, ylabel: str) -> None:
    ax.set_title(title, fontsize=12, fontweight="bold", pad=10, color="#1B2A4A")
    ax.set_ylabel(ylabel, fontsize=10, color="#333333")
    ax.grid(True, linestyle="--", alpha=0.35)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)


def generate_charts(series: list[dict], ticker: str, currency: str, out_charts: Path) -> list[str]:
    out_charts.mkdir(parents=True, exist_ok=True)
    generated = []
    if len(series) < 2:
        print("[WARN] Menos de 2 anos disponibles; no se generan graficos historicos.")
        return generated

    years = [str(r["year"]) for r in series]
    x = np.arange(len(years))

    # 1. Ingresos, EBIT y FCF
    fig, ax = plt.subplots(figsize=(10, 5), dpi=150)
    w = 0.25
    rev = [r["revenue_m"] or 0 for r in series]
    ebit = [r["ebit_m"] or 0 for r in series]
    fcf = [r["fcf_m"] or 0 for r in series]
    ax.bar(x - w, rev, width=w, label="Ventas", color="#1F4E79")
    ax.bar(x, ebit, width=w, label="EBIT (Benef. Operativo)", color="#2E75B6")
    ax.bar(x + w, fcf, width=w, label="Free Cash Flow (FCF)", color="#548235")
    ax.set_xticks(x)
    ax.set_xticklabels(years)
    style_ax(ax, f"{ticker} — Evolucion de Ventas, EBIT y Free Cash Flow", f"{currency} millones")
    ax.legend(frameon=False)
    p1 = out_charts / "01_ingresos_beneficio_fcf.png"
    fig.tight_layout()
    fig.savefig(p1)
    plt.close(fig)
    generated.append(p1.name)

    # 2. Margenes (%)
    fig, ax = plt.subplots(figsize=(10, 5), dpi=150)
    for key, label, color in [
        ("gross_margin_pct", "Margen Bruto (%)", "#1F4E79"),
        ("operating_margin_pct", "Margen Operativo / EBIT (%)", "#C55A11"),
        ("net_margin_pct", "Margen Neto (%)", "#7030A0"),
        ("fcf_margin_pct", "Margen FCF (%)", "#548235"),
    ]:
        vals = [r[key] for r in series]
        if any(v is not None for v in vals):
            ax.plot(years, [v if v is not None else np.nan for v in vals], marker="o", linewidth=2.2, label=label, color=color)
    style_ax(ax, f"{ticker} — Evolucion de Margenes (Base GAAP/IFRS)", "% sobre Ventas")
    ax.legend(frameon=False)
    p2 = out_charts / "02_margenes.png"
    fig.tight_layout()
    fig.savefig(p2)
    plt.close(fig)
    generated.append(p2.name)

    # 3. Rentabilidad sobre el Capital (ROIC, ROCE, ROE)
    fig, ax = plt.subplots(figsize=(10, 5), dpi=150)
    for key, label, color in [
        ("roic_pct", "ROIC (con Goodwill) %", "#C00000"),
        ("roce_pct", "ROCE %", "#ED7D31"),
        ("roe_pct", "ROE %", "#2E75B6"),
    ]:
        vals = [r[key] for r in series]
        if any(v is not None for v in vals):
            ax.plot(years, [v if v is not None else np.nan for v in vals], marker="s", linewidth=2.2, label=label, color=color)
    style_ax(ax, f"{ticker} — Rentabilidad del Capital (ROIC / ROCE / ROE)", "%")
    ax.legend(frameon=False)
    p3 = out_charts / "03_rentabilidad_capital.png"
    fig.tight_layout()
    fig.savefig(p3)
    plt.close(fig)
    generated.append(p3.name)

    # 4. Flujo de Caja vs Retorno al Accionista (Dividendos + Recompras + SBC)
    fig, ax = plt.subplots(figsize=(10, 5), dpi=150)
    div = [r["dividends_paid_m"] or 0 for r in series]
    buy = [r["buybacks_m"] or 0 for r in series]
    sbc = [r["sbc_m"] or 0 for r in series]
    ax.bar(x - 0.18, fcf, width=0.35, label="Free Cash Flow (FCF)", color="#548235")
    ax.bar(x + 0.18, div, width=0.35, label="Dividendos Pagados", color="#1F4E79")
    ax.bar(x + 0.18, buy, bottom=div, width=0.35, label="Recompras Brutas", color="#9DC3E6")
    if any(v > 0 for v in sbc):
        ax.plot(x, sbc, marker="^", linestyle="--", color="#C00000", linewidth=1.8, label="SBC (Dilucion en Acciones)")
    ax.set_xticks(x)
    ax.set_xticklabels(years)
    style_ax(ax, f"{ticker} — Generacion de FCF vs Retorno al Accionista y SBC", f"{currency} millones")
    ax.legend(frameon=False)
    p4 = out_charts / "04_caja_y_retorno_accionista.png"
    fig.tight_layout()
    fig.savefig(p4)
    plt.close(fig)
    generated.append(p4.name)

    # 5. PER Historico Propio
    pe_pairs = [(str(r["year"]), r["pe_ratio"]) for r in series if r["pe_ratio"] is not None and 0 < r["pe_ratio"] < 150]
    if len(pe_pairs) >= 2:
        fig, ax = plt.subplots(figsize=(10, 5), dpi=150)
        pe_years = [p[0] for p in pe_pairs]
        pe_vals = [p[1] for p in pe_pairs]
        mean_pe = float(np.mean(pe_vals))
        ax.plot(pe_years, pe_vals, marker="o", linewidth=2.4, color="#1F4E79", label="PER cierre anual")
        ax.axhline(mean_pe, linestyle="--", color="#C00000", linewidth=1.6, label=f"Media propia ({mean_pe:.1f}x)")
        style_ax(ax, f"{ticker} — Evolucion Historica del PER (Comparado Solo Consigo Misma)", "Multiplo PER (x)")
        ax.legend(frameon=False)
        p5 = out_charts / "05_per_historico.png"
        fig.tight_layout()
        fig.savefig(p5)
        plt.close(fig)
        generated.append(p5.name)

    return generated


def main() -> int:
    parser = argparse.ArgumentParser(description="Calcula serie financiera 5-10 anos, ratios y graficos PNG.")
    parser.add_argument("--inputs", required=True, help="Carpeta 00_Inputs")
    parser.add_argument("--out-data", required=True, help="Archivo JSON de salida (01_financials.json)")
    parser.add_argument("--out-charts", required=True, help="Carpeta Charts/")
    parser.add_argument("--ticker", required=True, help="Ticker")
    args = parser.parse_args()

    inputs_dir = Path(args.inputs)
    market_file = inputs_dir / "market_data.json"
    sec_file = inputs_dir / "sec_companyfacts.json"

    market_data = json.loads(market_file.read_text(encoding="utf-8")) if market_file.exists() else {}
    currency = market_data.get("currency") or "USD"
    price_history = market_data.get("price_history_weekly", [])

    source_used = "none"
    raw_by_year: dict[int, dict[str, float]] = {}
    period_ends: dict[int, str] = {}

    if sec_file.exists():
        sec_facts = json.loads(sec_file.read_text(encoding="utf-8"))
        raw_by_year, period_ends = extract_xbrl_annual_series(sec_facts, max_years=10)
        source_used = "SEC XBRL companyfacts"

    if len(raw_by_year) < 3 and market_data.get("financials_fallback"):
        raw_by_year, period_ends = extract_yfinance_fallback(market_data)
        source_used = "yfinance financials_fallback"

    series = compute_annual_metrics(raw_by_year, period_ends, price_history)

    def series_cagr(field: str, n: int) -> float | None:
        valid = [r for r in series if r.get(field) is not None]
        if len(valid) <= n:
            return None
        actual_span = int(valid[-1]["year"]) - int(valid[-1 - n]["year"])
        if actual_span <= 0:
            return None
        val = calc_cagr(valid[-1 - n][field], valid[-1][field], actual_span)
        return round(val, 2) if val is not None else None

    # Variacion acumulada de acciones diluidas a 5 anos (%)
    shares_valid = [r for r in series if r.get("shares_diluted_m") is not None and r["shares_diluted_m"] > 0]
    shares_change_5y_pct = None
    if len(shares_valid) >= 6:
        s_start = shares_valid[-6]["shares_diluted_m"]
        s_end = shares_valid[-1]["shares_diluted_m"]
        shares_change_5y_pct = round(((s_end / s_start) - 1.0) * 100.0, 2)
    elif len(shares_valid) >= 2:
        s_start = shares_valid[0]["shares_diluted_m"]
        s_end = shares_valid[-1]["shares_diluted_m"]
        shares_change_5y_pct = round(((s_end / s_start) - 1.0) * 100.0, 2)

    pe_valid = [r["pe_ratio"] for r in series if r["pe_ratio"] is not None and 0 < r["pe_ratio"] < 150]
    charts = generate_charts(series, args.ticker.upper(), currency, Path(args.out_charts))

    output = {
        "ticker": args.ticker.upper(),
        "company_name": market_data.get("company_name"),
        "sector": market_data.get("sector"),
        "industry": market_data.get("industry"),
        "currency": currency,
        "primary_data_source": source_used,
        "market_snapshot": {
            "current_price": market_data.get("current_price"),
            "market_cap_m": round(market_data["market_cap"] / 1e6, 2) if market_data.get("market_cap") else None,
            "enterprise_value_m": round(market_data["enterprise_value"] / 1e6, 2) if market_data.get("enterprise_value") else None,
            "shares_outstanding_m": round(market_data["shares_outstanding"] / 1e6, 2) if market_data.get("shares_outstanding") else None,
            "trailing_pe": market_data.get("trailing_pe"),
            "forward_pe": market_data.get("forward_pe"),
            "dividend_yield_pct": round(market_data["dividend_yield"] * 100.0, 2) if market_data.get("dividend_yield") and market_data["dividend_yield"] < 1 else market_data.get("dividend_yield"),
            "drawdown_from_period_high_pct": market_data.get("drawdown_from_period_high_pct"),
            "historical_pe_mean": round(float(np.mean(pe_valid)), 2) if pe_valid else None,
            "historical_pe_median": round(float(np.median(pe_valid)), 2) if pe_valid else None,
            "shares_diluted_change_5y_pct": shares_change_5y_pct,
        },
        "cagrs_pct": {
            "revenue": {"3y": series_cagr("revenue_m", 3), "5y": series_cagr("revenue_m", 5), "9y": series_cagr("revenue_m", 9)},
            "ebit": {"3y": series_cagr("ebit_m", 3), "5y": series_cagr("ebit_m", 5), "9y": series_cagr("ebit_m", 9)},
            "eps_diluted": {"3y": series_cagr("eps_diluted", 3), "5y": series_cagr("eps_diluted", 5), "9y": series_cagr("eps_diluted", 9)},
            "fcf_per_share": {"3y": series_cagr("fcf_per_share", 3), "5y": series_cagr("fcf_per_share", 5), "9y": series_cagr("fcf_per_share", 9)},
        },
        "annual_series": series,
        "charts_generated": charts,
    }

    Path(args.out_data).write_text(json.dumps(output, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"[OK] Serie financiera ({len(series)} anos, fuente: {source_used}) guardada en {args.out_data}")
    print(f"[OK] Graficos generados ({len(charts)}): {', '.join(charts)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
