#!/usr/bin/env python3
"""
Consulta y descarga informes anuales europeos ESEF/iXBRL desde el repositorio publico
filings.xbrl.org/api (XBRL International).
Mejora: Pagina primero sobre /entities para localizar el ID exacto del emisor sin perder
empresas que no esten en los primeros 100 filings recientes del pais, y luego consulta
sus filings especificos ordenados por -period_end.
"""

import argparse
import json
import sys
from pathlib import Path

import requests


API_BASE = "https://filings.xbrl.org/api"


def find_matching_entities(query: str, country: str | None, max_pages: int = 25) -> list[dict]:
    q_lower = query.strip().lower()
    matches: list[dict] = []

    url: str | None = f"{API_BASE}/entities"
    params: dict | None = {"page[size]": 100}
    if country:
        params["filter[country]"] = country.upper()

    pages_scanned = 0
    while url and pages_scanned < max_pages:
        resp = requests.get(url, params=params, timeout=30)
        resp.raise_for_status()
        payload = resp.json()
        pages_scanned += 1

        for item in payload.get("data", []):
            attrs = item.get("attributes", {})
            name = str(attrs.get("name", ""))
            if q_lower in name.lower():
                matches.append(
                    {
                        "id": item.get("id"),
                        "name": name,
                        "identifier": attrs.get("identifier"),
                        "country": attrs.get("country"),
                    }
                )

        next_link = payload.get("links", {}).get("next")
        if next_link:
            url = next_link if next_link.startswith("http") else f"https://filings.xbrl.org{next_link}"
            params = None  # next_link ya incluye los query params
        else:
            url = None

        # Si filtramos por pais y ya encontramos coincidencias exactas claras, no necesitamos 25 paginas
        if country and len(matches) >= 5 and pages_scanned >= 3:
            break

    return matches


def fetch_filings_for_entities(entities: list[dict], limit: int) -> list[dict]:
    results: list[dict] = []
    for ent in entities:
        ent_id = ent["id"]
        resp = requests.get(f"{API_BASE}/entities/{ent_id}/filings", params={"page[size]": limit}, timeout=30)
        if resp.status_code == 404:
            # Fallback por filtro de entidad en /filings
            resp = requests.get(
                f"{API_BASE}/filings",
                params={"filter[entity.id]": ent_id, "sort": "-period_end", "page[size]": limit},
                timeout=30,
            )
        resp.raise_for_status()
        payload = resp.json()

        for filing in payload.get("data", []):
            attrs = filing.get("attributes", {})
            results.append(
                {
                    "id": filing.get("id"),
                    "entity_id": ent_id,
                    "entity_name": ent["name"],
                    "lei": ent.get("identifier"),
                    "country": attrs.get("country") or ent.get("country"),
                    "period_end": attrs.get("period_end"),
                    "report_url": attrs.get("report_url"),
                    "package_url": attrs.get("package_url"),
                    "json_url": attrs.get("json_url"),
                }
            )

    results.sort(key=lambda r: str(r.get("period_end") or ""), reverse=True)
    return results[:limit]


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
    parser.add_argument("--query", required=True, help="Nombre de la empresa (ej. Inditex, Industria de Diseno Textil, LVMH)")
    parser.add_argument("--country", default=None, help="Codigo ISO de pais UE (ej. ES, FR, NL, DE)")
    parser.add_argument("--out", required=True, help="Carpeta 00_Inputs de destino")
    parser.add_argument("--limit", type=int, default=5, help="Numero maximo de informes anuales")
    args = parser.parse_args()

    out_dir = Path(args.out)
    esef_dir = out_dir / "esef"
    esef_dir.mkdir(parents=True, exist_ok=True)

    try:
        entities = find_matching_entities(args.query, args.country)
        filings = fetch_filings_for_entities(entities, args.limit) if entities else []

        (esef_dir / "esef_filings_index.json").write_text(json.dumps(filings, indent=2, ensure_ascii=False), encoding="utf-8")

        if not filings:
            print(
                f"[WARN] No se hallaron filings ESEF para '{args.query}' (pais={args.country}). "
                "Nota: En ESEF muchas empresas figuran con su razon social legal completa (ej. 'Industria de Diseno Textil' para Inditex). "
                "Puedes reintentar con la razon social o depositar los Annual Reports PDF oficiales en 00_Inputs/."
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
