#!/usr/bin/env python3
"""
Motor determinista de valoracion para Etapa 4B (tras aprobacion de supuestos en Pausa #2):
- Metodo 1: Proyeccion BPA (5 anos) x Multiplo P/E de salida (Bear / Base / Bull)
- Metodo 2: DCF sobre Flujos de Caja Libre (5 anos) + Valor Terminal por multiplo FCF
- Matriz de sensibilidad: WACC vs tasa de crecimiento de FCF
- Salidas: 02_valuation_results.json, 02_valuation_tables.md y Charts/06_valoracion_escenarios.png

Formato esperado de 02_valuation_assumptions.json:
{
  "base_year": 2025,
  "horizon_years": 5,
  "current_price": 280.0,
  "currency": "USD",
  "base_eps": 16.70,
  "base_fcf_m": 9852.0,
  "shares_diluted_m": 410.0,
  "net_debt_m": -445.0,
  "scenarios": {
    "bear": {"eps_growth": 0.08, "exit_pe": 18.0, "fcf_growth": 0.08, "wacc": 0.10, "exit_fcf_multiple": 18.0},
    "base": {"eps_growth": 0.10, "exit_pe": 20.0, "fcf_growth": 0.10, "wacc": 0.105, "exit_fcf_multiple": 20.0},
    "bull": {"eps_growth": 0.12, "exit_pe": 22.0, "fcf_growth": 0.12, "wacc": 0.11, "exit_fcf_multiple": 22.0}
  },
  "sensitivity": {
    "wacc_values": [0.09, 0.095, 0.10, 0.105, 0.11, 0.115],
    "fcf_growth_values": [0.07, 0.09, 0.10, 0.11, 0.13],
    "exit_fcf_multiple": 20.0
  }
}
"""

import argparse
import json
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np


def compute_dcf_per_share(
    base_fcf_m: float,
    fcf_growth: float,
    wacc: float,
    exit_fcf_multiple: float,
    horizon: int,
    net_debt_m: float,
    shares_m: float,
) -> dict:
    projected_fcfs = []
    pv_fcfs = []
    fcf = base_fcf_m
    for yr in range(1, horizon + 1):
        fcf = fcf * (1.0 + fcf_growth)
        projected_fcfs.append(round(fcf, 2))
        pv_fcfs.append(fcf / ((1.0 + wacc) ** yr))

    pv_fcf_sum = sum(pv_fcfs)
    terminal_value = projected_fcfs[-1] * exit_fcf_multiple
    pv_terminal = terminal_value / ((1.0 + wacc) ** horizon)
    enterprise_value = pv_fcf_sum + pv_terminal
    equity_value = enterprise_value - net_debt_m
    intrinsic_per_share = equity_value / shares_m if shares_m > 0 else 0.0

    return {
        "projected_fcfs_m": projected_fcfs,
        "pv_fcf_sum_m": round(pv_fcf_sum, 2),
        "pv_terminal_m": round(pv_terminal, 2),
        "enterprise_value_m": round(enterprise_value, 2),
        "equity_value_m": round(equity_value, 2),
        "intrinsic_per_share": round(intrinsic_per_share, 2),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Calcula valoracion BPA, DCF y sensibilidad deterministicamente.")
    parser.add_argument("--financials", required=False, help="01_financials.json (opcional para autocompletar base)")
    parser.add_argument("--assumptions", required=True, help="02_valuation_assumptions.json")
    parser.add_argument("--out-json", required=True, help="02_valuation_results.json")
    parser.add_argument("--out-md", required=True, help="02_valuation_tables.md")
    parser.add_argument("--out-charts", required=True, help="Carpeta Charts/")
    args = parser.parse_args()

    assump = json.loads(Path(args.assumptions).read_text(encoding="utf-8"))
    base_year = int(assump["base_year"])
    horizon = int(assump.get("horizon_years", 5))
    current_price = float(assump["current_price"])
    currency = assump.get("currency", "USD")
    base_eps = float(assump["base_eps"])
    base_fcf_m = float(assump["base_fcf_m"])
    shares_m = float(assump["shares_diluted_m"])
    net_debt_m = float(assump.get("net_debt_m", 0.0))

    years = [base_year + i for i in range(1, horizon + 1)]
    results = {"base_year": base_year, "horizon_years": horizon, "current_price": current_price, "currency": currency, "eps_method": {}, "dcf_method": {}, "sensitivity_matrix": {}}

    for scen_name in ("bear", "base", "bull"):
        sc = assump["scenarios"][scen_name]
        # Metodo 1: BPA x Multiplo
        eps_path = []
        eps = base_eps
        for _ in range(horizon):
            eps = eps * (1.0 + float(sc["eps_growth"]))
            eps_path.append(round(eps, 2))
        target_price = round(eps_path[-1] * float(sc["exit_pe"]), 2)
        upside_pct = round(((target_price / current_price) - 1.0) * 100.0, 1)
        implied_cagr_pct = round((((target_price / current_price) ** (1.0 / horizon)) - 1.0) * 100.0, 1)

        results["eps_method"][scen_name] = {
            "eps_growth_pct": round(float(sc["eps_growth"]) * 100.0, 1),
            "exit_pe": float(sc["exit_pe"]),
            "eps_path": eps_path,
            "target_price": target_price,
            "upside_pct": upside_pct,
            "implied_cagr_pct": implied_cagr_pct,
        }

        # Metodo 2: DCF
        dcf = compute_dcf_per_share(
            base_fcf_m=base_fcf_m,
            fcf_growth=float(sc["fcf_growth"]),
            wacc=float(sc["wacc"]),
            exit_fcf_multiple=float(sc["exit_fcf_multiple"]),
            horizon=horizon,
            net_debt_m=net_debt_m,
            shares_m=shares_m,
        )
        dcf["upside_pct"] = round(((dcf["intrinsic_per_share"] / current_price) - 1.0) * 100.0, 1)
        dcf["wacc_pct"] = round(float(sc["wacc"]) * 100.0, 1)
        dcf["fcf_growth_pct"] = round(float(sc["fcf_growth"]) * 100.0, 1)
        dcf["exit_fcf_multiple"] = float(sc["exit_fcf_multiple"])
        results["dcf_method"][scen_name] = dcf

    # Matriz de Sensibilidad
    sens_cfg = assump.get("sensitivity", {})
    wacc_vals = sens_cfg.get("wacc_values", [0.09, 0.095, 0.10, 0.105, 0.11, 0.115])
    g_vals = sens_cfg.get("fcf_growth_values", [0.06, 0.08, 0.10, 0.12, 0.14])
    sens_mult = float(sens_cfg.get("exit_fcf_multiple", assump["scenarios"]["base"]["exit_fcf_multiple"]))

    matrix = {}
    for w in wacc_vals:
        row_key = f"{w*100:.1f}%"
        matrix[row_key] = {}
        for g in g_vals:
            col_key = f"{g*100:.1f}%"
            cell = compute_dcf_per_share(base_fcf_m, g, w, sens_mult, horizon, net_debt_m, shares_m)
            matrix[row_key][col_key] = cell["intrinsic_per_share"]
    results["sensitivity_matrix"] = matrix

    Path(args.out_json).write_text(json.dumps(results, indent=2, ensure_ascii=False), encoding="utf-8")

    # Generar tablas Markdown listas para Cap. 6
    yr_headers = " | ".join(str(y) for y in years)
    md = [
        f"# Tablas Deterministas de Valoracion (`compute_valuation.py`)\n",
        f"- **Precio actual:** `{currency} {current_price:.2f}` | **BPA base ({base_year}):** `{currency} {base_eps:.2f}` | **FCF base:** `{currency} {base_fcf_m:,.2f}M` | **Deuda Neta:** `{currency} {net_debt_m:,.2f}M` | **Acciones diluidas:** `{shares_m:,.2f}M`\n",
        "## Metodo 1: Proyeccion de BPA x Multiplo de Salida\n",
        f"| Escenario | Crec. BPA | {yr_headers} | P/E Salida | Precio Objetivo ({years[-1]}) | Upside | CAGR Implicito {horizon}A |",
        "| :--- | :---: | " + " | ".join([":---:"] * horizon) + " | :---: | :---: | :---: | :---: |",
    ]
    for s in ("bear", "base", "bull"):
        e = results["eps_method"][s]
        path_str = " | ".join(f"{v:.2f}" for v in e["eps_path"])
        md.append(
            f"| **{s.capitalize()}** | {e['eps_growth_pct']:.1f}% | {path_str} | {e['exit_pe']:.1f}x | **{currency} {e['target_price']:.2f}** | {e['upside_pct']:+.1f}% | {e['implied_cagr_pct']:+.1f}% |"
        )

    md.extend(
        [
            "\n## Metodo 2: DCF sobre Free Cash Flow con Valor Terminal\n",
            "| Metrica | Bear | Base | Bull |",
            "| :--- | :---: | :---: | :---: |",
            f"| WACC | {results['dcf_method']['bear']['wacc_pct']:.1f}% | {results['dcf_method']['base']['wacc_pct']:.1f}% | {results['dcf_method']['bull']['wacc_pct']:.1f}% |",
            f"| Crecimiento FCF anual | {results['dcf_method']['bear']['fcf_growth_pct']:.1f}% | {results['dcf_method']['base']['fcf_growth_pct']:.1f}% | {results['dcf_method']['bull']['fcf_growth_pct']:.1f}% |",
            f"| Multiplo FCF Salida ({years[-1]}) | {results['dcf_method']['bear']['exit_fcf_multiple']:.1f}x | {results['dcf_method']['base']['exit_fcf_multiple']:.1f}x | {results['dcf_method']['bull']['exit_fcf_multiple']:.1f}x |",
            f"| VP FCF ({years[0]}-{years[-1]}) ({currency} M) | {results['dcf_method']['bear']['pv_fcf_sum_m']:,.2f} | {results['dcf_method']['base']['pv_fcf_sum_m']:,.2f} | {results['dcf_method']['bull']['pv_fcf_sum_m']:,.2f} |",
            f"| Valor Terminal Descontado ({currency} M) | {results['dcf_method']['bear']['pv_terminal_m']:,.2f} | {results['dcf_method']['base']['pv_terminal_m']:,.2f} | {results['dcf_method']['bull']['pv_terminal_m']:,.2f} |",
            f"| Enterprise Value Intrinseco ({currency} M) | {results['dcf_method']['bear']['enterprise_value_m']:,.2f} | {results['dcf_method']['base']['enterprise_value_m']:,.2f} | {results['dcf_method']['bull']['enterprise_value_m']:,.2f} |",
            f"| **Precio Intrinseco / Accion** | **{currency} {results['dcf_method']['bear']['intrinsic_per_share']:.2f}** | **{currency} {results['dcf_method']['base']['intrinsic_per_share']:.2f}** | **{currency} {results['dcf_method']['bull']['intrinsic_per_share']:.2f}** |",
            f"| **Upside vs Precio Actual ({currency} {current_price:.2f})** | **{results['dcf_method']['bear']['upside_pct']:+.1f}%** | **{results['dcf_method']['base']['upside_pct']:+.1f}%** | **{results['dcf_method']['bull']['upside_pct']:+.1f}%** |",
        ]
    )

    col_keys = [f"{g*100:.1f}%" for g in g_vals]
    md.extend(
        [
            f"\n## Matriz de Sensibilidad DCF (Precio Intrinseco / Accion en {currency} | Multiplo Salida = {sens_mult:.1f}x)\n",
            "| WACC \\ Crec. FCF | " + " | ".join(col_keys) + " |",
            "| :---: | " + " | ".join([":---:"] * len(col_keys)) + " |",
        ]
    )
    for row_key, cols in matrix.items():
        vals_str = " | ".join(f"{cols[c]:.2f}" for c in col_keys)
        md.append(f"| **{row_key}** | {vals_str} |")

    Path(args.out_md).write_text("\n".join(md) + "\n", encoding="utf-8")

    # Grafico comparativo de escenarios
    out_charts = Path(args.out_charts)
    out_charts.mkdir(parents=True, exist_ok=True)
    fig, ax = plt.subplots(figsize=(9, 5), dpi=150)
    labels = ["Bear", "Base", "Bull"]
    x = np.arange(len(labels))
    w = 0.34
    eps_prices = [results["eps_method"][s]["target_price"] for s in ("bear", "base", "bull")]
    dcf_prices = [results["dcf_method"][s]["intrinsic_per_share"] for s in ("bear", "base", "bull")]

    ax.bar(x - w / 2, eps_prices, width=w, label=f"Objetivo {years[-1]} (BPA x P/E)", color="#2E75B6")
    ax.bar(x + w / 2, dcf_prices, width=w, label="Valor Intrinseco Hoy (DCF)", color="#548235")
    ax.axhline(current_price, linestyle="--", color="#C00000", linewidth=2.0, label=f"Precio Actual ({currency} {current_price:.2f})")
    ax.set_xticks(x)
    ax.set_xticklabels(labels)
    ax.set_title("Valoracion por Escenarios: BPA x Multiplo vs DCF", fontsize=12, fontweight="bold", color="#1B2A4A")
    ax.set_ylabel(f"Precio por Accion ({currency})")
    ax.grid(True, linestyle="--", alpha=0.35)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.legend(frameon=False)

    chart_path = out_charts / "06_valoracion_escenarios.png"
    fig.tight_layout()
    fig.savefig(chart_path)
    plt.close(fig)

    print(f"[OK] Valoracion calculada. Tablas en {args.out_md} y grafico en {chart_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
