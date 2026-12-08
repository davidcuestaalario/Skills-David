#!/usr/bin/env python3
"""
Descarga determinista desde SEC EDGAR (gratuito y oficial, sin API key):
- Serie historica XBRL completa (companyfacts JSON -> ultimos 10+ anos)
- Texto/Markdown limpio del ultimo 10-K (o 20-F), ultimo 10-Q y ultimo DEF 14A
"""

import argparse
import json
import os
import sys
from pathlib import Path

import requests


SEC_TICKERS_URL = "https://www.sec.gov/files/company_tickers.json"
SEC_FACTS_URL = "https://data.sec.gov/api/xbrl/companyfacts/CIK{cik}.json"
SEC_SUBMISSIONS_URL = "https://data.sec.gov/submissions/CIK{cik}.json"


def get_cik_for_ticker(ticker: str, headers: dict) -> tuple[str, str]:
    resp = requests.get(SEC_TICKERS_URL, headers=headers, timeout=30)
    resp.raise_for_status()
    data = resp.json()
    target = ticker.strip().upper()
    for _, entry in data.items():
        if str(entry.get("ticker", "")).upper() == target:
            cik = str(entry["cik_str"]).zfill(10)
            return cik, entry.get("title", target)
    raise ValueError(f"Ticker '{ticker}' no encontrado en SEC company_tickers.json")


def download_xbrl_and_submissions(cik: str, out_dir: Path, headers: dict) -> None:
    facts_resp = requests.get(SEC_FACTS_URL.format(cik=cik), headers=headers, timeout=60)
    facts_resp.raise_for_status()
    (out_dir / "sec_companyfacts.json").write_text(facts_resp.text, encoding="utf-8")

    sub_resp = requests.get(SEC_SUBMISSIONS_URL.format(cik=cik), headers=headers, timeout=60)
    sub_resp.raise_for_status()
    (out_dir / "sec_submissions.json").write_text(sub_resp.text, encoding="utf-8")
    print(f"[OK] Descargados sec_companyfacts.json y sec_submissions.json (CIK {cik})")


def download_filings_text_with_edgartools(ticker: str, out_dir: Path, identity: str) -> None:
    try:
        from edgar import Company, set_identity
    except ImportError:
        print("[WARN] 'edgartools' no esta instalado; solo se guardo XBRL companyfacts.")
        return

    set_identity(identity)
    company = Company(ticker.upper())
    indexed_dir = out_dir / "indexed"
    indexed_dir.mkdir(parents=True, exist_ok=True)

    forms_to_fetch = [
        (["10-K", "20-F"], "sec_latest_annual.md"),
        (["10-Q", "6-K"], "sec_latest_quarterly.md"),
        (["DEF 14A"], "sec_latest_def14a.md"),
    ]

    for form_list, filename in forms_to_fetch:
        try:
            filings = company.get_filings(form=form_list)
            if not filings or len(filings) == 0:
                print(f"[INFO] Sin filings disponibles para {form_list}")
                continue
            latest = filings.latest()
            text = None
            if hasattr(latest, "markdown"):
                try:
                    text = latest.markdown()
                except Exception:
                    text = None
            if not text and hasattr(latest, "text"):
                text = latest.text()
            if text:
                header = (
                    f"# {company.name} ({ticker.upper()}) — Form {latest.form}\n"
                    f"- Fecha de presentacion: {latest.filing_date}\n"
                    f"- Accession Number: {latest.accession_no}\n\n---\n\n"
                )
                (indexed_dir / filename).write_text(header + str(text), encoding="utf-8")
                print(f"[OK] Guardado {filename} ({latest.form}, {latest.filing_date})")
        except Exception as exc:
            print(f"[WARN] No se pudo descargar texto de {form_list}: {exc}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Descarga filings oficiales SEC EDGAR y XBRL.")
    parser.add_argument("--ticker", required=True, help="Ticker bursatil US (ej. SPGI, ADBE, PG)")
    parser.add_argument("--out", required=True, help="Carpeta 00_Inputs de destino")
    parser.add_argument(
        "--identity",
        default=os.environ.get("SEC_IDENTITY", "EquityResearchOpenSpec analyst@example.com"),
        help="User-Agent requerido por SEC (Nombre email@dominio.com)",
    )
    parser.add_argument("--years", type=int, default=10, help="Horizonte objetivo en anos (informativo)")
    args = parser.parse_args()

    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    headers = {"User-Agent": args.identity, "Accept-Encoding": "gzip, deflate"}

    try:
        cik, title = get_cik_for_ticker(args.ticker, headers)
        print(f"[INFO] Empresa localizada en SEC: {title} | CIK: {cik}")
        download_xbrl_and_submissions(cik, out_dir, headers)
        download_filings_text_with_edgartools(args.ticker, out_dir, args.identity)
        meta = {"ticker": args.ticker.upper(), "cik": cik, "company_name": title, "years_requested": args.years}
        (out_dir / "sec_metadata.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
        return 0
    except Exception as exc:
        print(f"[ERROR] Fallo en fetch_sec_edgar.py: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
