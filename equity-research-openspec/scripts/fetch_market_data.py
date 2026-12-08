#!/usr/bin/env python3
"""
Descarga datos de mercado y serie historica de precios/dividendos con yfinance (gratuito, sin API key).
Tambien extrae estados financieros anuales de respaldo (util para empresas europeas sin SEC XBRL).
"""

import argparse
import json
import sys
from pathlib import Path

import pandas as pd
import yfinance as yf


def df_to_serializable(df: pd.DataFrame) -> dict:
    if df is None or df.empty:
        return {}
    out = {}
    for col in df.columns:
        col_key = col.strftime("%Y-%m-%d") if hasattr(col, "strftime") else str(col)
        series = {}
        for idx, val in df[col].items():
            if pd.notna(val):
                try:
                    series[str(idx)] = float(val)
                except (TypeError, ValueError):
                    series[str(idx)] = str(val)
        out[col_key] = series
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description="Descarga precios, capitalizacion y respaldo financiero via yfinance.")
    parser.add_argument("--ticker", required=True, help="Ticker Yahoo Finance (ej. SPGI, ITX.MC, MC.PA)")
    parser.add_argument("--out", required=True, help="Carpeta 00_Inputs de destino")
    parser.add_argument("--years", type=int, default=10, help="Anos de historico de precios")
    args = parser.parse_args()

    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    try:
        tk = yf.Ticker(args.ticker)
        info = tk.info or {}
        hist = tk.history(period=f"{args.years}y", interval="1wk", auto_adjust=False)

        price_history = []
        max_price = None
        current_price = info.get("currentPrice") or info.get("regularMarketPrice")

        if hist is not None and not hist.empty:
            closes = hist["Close"].dropna()
            if not closes.empty:
                max_price = float(closes.max())
                if current_price is None:
                    current_price = float(closes.iloc[-1])
                for dt, row in hist.iterrows():
                    if pd.notna(row.get("Close")):
                        price_history.append({"date": dt.strftime("%Y-%m-%d"), "close": round(float(row["Close"]), 4)})

        drawdown_pct = None
        if current_price and max_price and max_price > 0:
            drawdown_pct = round(((float(current_price) - max_price) / max_price) * 100.0, 2)

        # Dividendos anuales agregados
        divs_by_year = {}
        divs = tk.dividends
        if divs is not None and not divs.empty:
            for dt, val in divs.items():
                yr = str(dt.year)
                divs_by_year[yr] = round(divs_by_year.get(yr, 0.0) + float(val), 4)

        payload = {
            "ticker": args.ticker.upper(),
            "company_name": info.get("longName") or info.get("shortName"),
            "sector": info.get("sector"),
            "industry": info.get("industry"),
            "currency": info.get("currency"),
            "current_price": current_price,
            "market_cap": info.get("marketCap"),
            "enterprise_value": info.get("enterpriseValue"),
            "shares_outstanding": info.get("sharesOutstanding"),
            "trailing_pe": info.get("trailingPE"),
            "forward_pe": info.get("forwardPE"),
            "dividend_rate": info.get("dividendRate"),
            "dividend_yield": info.get("dividendYield"),
            "fifty_two_week_low": info.get("fiftyTwoWeekLow"),
            "fifty_two_week_high": info.get("fiftyTwoWeekHigh"),
            "max_price_period": max_price,
            "drawdown_from_period_high_pct": drawdown_pct,
            "dividends_per_share_by_year": divs_by_year,
            "price_history_weekly": price_history,
            "financials_fallback": {
                "income_stmt": df_to_serializable(tk.financials),
                "balance_sheet": df_to_serializable(tk.balance_sheet),
                "cashflow": df_to_serializable(tk.cashflow),
            },
        }

        out_file = out_dir / "market_data.json"
        out_file.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")
        print(f"[OK] Datos de mercado guardados en {out_file} (Precio: {current_price} {payload['currency']})")
        return 0
    except Exception as exc:
        print(f"[ERROR] Fallo en fetch_market_data.py: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
