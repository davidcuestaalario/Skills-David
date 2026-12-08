#!/usr/bin/env python3
"""
Indexador local determinista de documentos en 00_Inputs/:
- Convierte PDFs locales a texto Markdown paginado ([PAGE X]) usando pypdf
- Copia/normaliza archivos TXT/MD existentes
- Genera INDEX_DOCUMENTOS.md con el mapa de paginas/lineas donde aparecen temas clave
  (segmentos, deuda, vencimientos, goodwill, dividendos, recompras, SBC, risk factors, guidance)
  para que los subagentes extractores (flash) lean solo las secciones exactas sin saturar contexto.
"""

import argparse
import re
import sys
from pathlib import Path

from pypdf import PdfReader


TOPIC_PATTERNS = {
    "Segmentos y Geografia": r"\b(segment|disaggregation|geographic|revenues by|operating segments)\b",
    "Deuda y Vencimientos": r"\b(long-term debt|debt maturities|credit facilit|senior notes|interest rate|covenant|moody|standard & poor)\b",
    "Goodwill y M&A": r"\b(goodwill|acquisitions|intangible assets|business combinations|impairment)\b",
    "Dividendos y Recompras": r"\b(share repurchase|buyback|treasury stock|dividends declared|capital allocation)\b",
    "SBC y Non-GAAP": r"\b(stock-based compensation|share-based compensation|non-gaap|adjusted operating)\b",
    "Directiva e Insiders": r"\b(beneficial ownership|executive compensation|proxy|ceo|chief executive|incentive plan)\b",
    "Riesgos (Item 1A)": r"\b(risk factors|item 1a|litigation|regulatory risk|cybersecurity)\b",
    "Guidance y Outlook": r"\b(guidance|outlook|full year|expect|headwind|tailwind)\b",
}


def scan_topics_in_chunks(chunks: list[tuple[str, str]]) -> dict[str, list[str]]:
    hits: dict[str, list[str]] = {k: [] for k in TOPIC_PATTERNS}
    for label, text in chunks:
        low = text.lower()
        for topic, pattern in TOPIC_PATTERNS.items():
            if re.search(pattern, low) and len(hits[topic]) < 15:
                hits[topic].append(label)
    return hits


def index_pdf(pdf_path: Path, out_dir: Path) -> tuple[str, int, dict[str, list[str]]]:
    reader = PdfReader(str(pdf_path))
    chunks: list[tuple[str, str]] = []
    md_parts = [f"# {pdf_path.name}\n\n- Paginas totales: {len(reader.pages)}\n\n---\n"]

    for idx, page in enumerate(reader.pages, start=1):
        try:
            txt = page.extract_text() or ""
        except Exception:
            txt = ""
        txt = txt.strip()
        chunks.append((f"p.{idx}", txt))
        md_parts.append(f"\n## [PAGE {idx}]\n\n{txt}\n")

    out_name = re.sub(r"[^A-Za-z0-9_.-]+", "_", pdf_path.stem) + ".indexed.md"
    (out_dir / out_name).write_text("\n".join(md_parts), encoding="utf-8")
    return out_name, len(reader.pages), scan_topics_in_chunks(chunks)


def index_text_file(txt_path: Path, out_dir: Path) -> tuple[str, int, dict[str, list[str]]]:
    raw = txt_path.read_text(encoding="utf-8", errors="replace")
    lines = raw.splitlines()
    block_size = 80
    chunks: list[tuple[str, str]] = []

    for start in range(0, len(lines), block_size):
        end = min(start + block_size, len(lines))
        chunks.append((f"L{start+1}-L{end}", "\n".join(lines[start:end])))

    if txt_path.parent.resolve() == out_dir.resolve():
        out_name = txt_path.name
    else:
        out_name = re.sub(r"[^A-Za-z0-9_.-]+", "_", txt_path.stem) + ".indexed.md"
        (out_dir / out_name).write_text(f"# {txt_path.name}\n\n{raw}", encoding="utf-8")

    return out_name, len(lines), scan_topics_in_chunks(chunks)


def main() -> int:
    parser = argparse.ArgumentParser(description="Indexa PDFs y TXT locales para extractores OpenSpec.")
    parser.add_argument("--inputs", required=True, help="Carpeta 00_Inputs")
    parser.add_argument("--out", required=True, help="Carpeta de salida 00_Inputs/indexed")
    args = parser.parse_args()

    inputs_dir = Path(args.inputs)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    index_lines = [
        "# Indice Maestro de Documentos Indexados (`00_Inputs/indexed/`)\n",
        "> Usa este indice para saltar directamente a las paginas o lineas relevantes sin leer archivos enteros.\n",
    ]

    processed = 0

    # 1. PDFs y TXT directos en 00_Inputs/
    for file_path in sorted(inputs_dir.iterdir()):
        if not file_path.is_file():
            continue
        ext = file_path.suffix.lower()
        if ext == ".pdf":
            out_name, count, hits = index_pdf(file_path, out_dir)
            unit = "paginas"
        elif ext in {".txt", ".md"}:
            out_name, count, hits = index_text_file(file_path, out_dir)
            unit = "lineas"
        else:
            continue

        processed += 1
        index_lines.append(f"\n## `{out_name}` (Origen: `{file_path.name}`, {count} {unit})\n")
        for topic, refs in hits.items():
            ref_str = ", ".join(refs) if refs else "Sin coincidencias"
            index_lines.append(f"- **{topic}:** {ref_str}")

    # 2. Markdown ya descargados por fetch_sec_edgar.py en indexed/
    for md_path in sorted(out_dir.glob("sec_*.md")):
        out_name, count, hits = index_text_file(md_path, out_dir)
        processed += 1
        index_lines.append(f"\n## `{out_name}` (SEC EDGAR, {count} lineas)\n")
        for topic, refs in hits.items():
            ref_str = ", ".join(refs) if refs else "Sin coincidencias"
            index_lines.append(f"- **{topic}:** {ref_str}")

    index_path = out_dir / "INDEX_DOCUMENTOS.md"
    index_path.write_text("\n".join(index_lines) + "\n", encoding="utf-8")
    print(f"[OK] Indexados {processed} documento(s). Indice guardado en: {index_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
