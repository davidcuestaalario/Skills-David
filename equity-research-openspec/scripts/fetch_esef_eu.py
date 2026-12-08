#!/usr/bin/env python3
"""
Consulta y descarga informes anuales europeos ESEF/iXBRL desde el repositorio publico
filings.xbrl.org/api (XBRL International).
"""

import argparse
import json
import sys
from pathlib import Path

import requests


API_BASE = "https://filings.xbrl.org/api"


def search_entity(query: str, country: str | None) -> list[dict]:
    params = {"page[size]": 50}
    if country:
        params["filter[country]"] = country.upper()

    resp = requests.get(f"{API_BASE}/entities", params=params, timeout=30)
    resp.raise_for_status()
    payload = resp.json()

    q_lower = query.strip().lower()
    matches = []
    for item in payload.get("data", []):
        attrs = item.get("attributes", {})
        name = str(attrs.get("name", ""))
        if q_lower in name.lower():
            matches.append({"id": item.get("id"), "name": name, "identifier": attrs.get("identifier")})
    return matches


def fetch_filings_for_country(query: str, country: str | None, limit: int) -> list[dict]:
    params = {"include": "entity", "page[size]": 100, "sort": "-period_end"}
    if country:
        params["filter[country]"] = country.upper()

    resp = requests.get(f"{API_BASE}/filings", params=params, timeout=45)
    resp.raise_for_status()
    payload = resp.json()

    entities_by_id = {}
    for inc in payload.get("included", []):
        if inc.get("type") == "entity":
            entities_by_id[inc["id"]] = inc.get("attributes", {})

    q_lower = query.strip().lower()
    results = []
    for filing in payload.get("data", []):
        rel_entity = filing.get("relationships", {}).get("entity", {}).get("data", {})
        ent_attrs = entities_by_id.get(rel_entity.get("id"), {})
        ent_name = str(ent_attrs.get("name", ""))
        if q_lower in ent_name.lower():
            attrs = filing.get("attributes", {})
            results.append(
                {
                    "id": filing.get("id"),
                    "entity_name": ent_name,
                    "country": attrs.get("country"),
                    "period_end": attrs.get("period_end"),
                    "report_url": attrs.get("report_url"),
                    "package_url": attrs.get("package_url"),
                    "json_url": attrs.get("json_url"),
                }
            )
            if len(results) >= limit:
                break
    return results


def download_if_available(url: str | None, dest: Path) -> bool:
    if not url:
        return False
    full_url = url if url.startswith("http") else f"https://filings.xbrl.org{url}"
    try:
        resp = requests.get(full_url, timeout=60)
        resp.raise_for_status()
        dest.write_bytes(resp.content)
        return True
    except Exception as exc:
        print(f"[WARN] No se pudo descargar {full_url}: {exc}")
        return False


def main() -> int:
    parser = argparse.ArgumentParser(description="Descarga filings europeos ESEF desde filings.xbrl.org.")
    parser.add_argument("--query", required=True, help="Nombre de la empresa (ej. Inditex, LVMH, ASML)")
    parser.add_argument("--country", default=None, help="Codigo ISO de pais UE (ej. ES, FR, NL, DE)")
    parser.add_argument("--out", required=True, help="Carpeta 00_Inputs de destino")
    parser.add_argument("--limit", type=int, default=5, help="Numero maximo de informes anuales")
    args = parser.parse_args()

    out_dir = Path(args.out)
    esef_dir = out_dir / "esef"
    esef_dir.mkdir(parents=True, exist_ok=True)

    try:
        filings = fetch_filings_for_country(args.query, args.country, args.limit)
        (esef_dir / "esef_filings_index.json").write_text(json.dumps(filings, indent=2, ensure_ascii=False), encoding="utf-8")

        if not filings:
            print(
                f"[WARN] No se hallaron filings ESEF para '{args.query}' (pais={args.country}). "
                "Deposita los Annual Reports PDF oficiales en 00_Inputs/ manualmente."
            )
            return 0

        print(f"[OK] Encontrados {len(filings)} filing(s) ESEF para '{args.query}':")
        for item in filings:
            period = str(item.get("period_end", "unknown"))
            print(f"  - {item['entity_name']} | Periodo: {period}")
            if item.get("json_url"):
                ok = download_if_available(item["json_url"], esef_dir / f"esef_{period}.json")
                if ok:
                    print(f"    [OK] Descargado JSON XBRL: esef_{period}.json")
        return 0
    except Exception as exc:
        print(f"[ERROR] Fallo en fetch_esef_eu.py: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
