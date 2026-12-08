#!/usr/bin/env python3
"""
Indexador local determinista bilingue (EN + ES) de documentos en 00_Inputs/:
- Convierte PDFs locales a texto Markdown paginado ([PAGE X]) usando pypdf.
- Copia/normaliza archivos TXT/MD existentes.
- Genera INDEX_DOCUMENTOS.md cubriendo TANTO la primera mitad como las Notas a los Estados
  Financieros (Item 7 / Item 8 / Notas de la Memoria) al final de informes largos de 150-300 paginas,
  priorizando bloques con tablas numericas o encabezados de Nota contable.
"""

import argparse
import re
import sys
from pathlib import Path

from pypdf import PdfReader


TOPIC_PATTERNS = {
    "Segmentos y Geografia": (
        r"\b(segment|disaggregation|geographic|revenues by|operating segments|"
        r"segmentos|informaci[oó]n segmentada|distribuci[oó]n geogr[aá]fica|ventas por zona)\b"
    ),
    "Deuda, Leases y Vencimientos": (
        r"\b(long-term debt|debt maturities|credit facilit|senior notes|interest rate|covenant|moody|standard & poor|"
        r"deuda financiera|vencimientos|pasivos financieros|obligaciones y bonos|calificaci[oó]n crediticia|arrendamientos)\b"
    ),
    "Goodwill y M&A": (
        r"\b(goodwill|acquisitions|intangible assets|business combinations|impairment|"
        r"fondo de comercio|combinaciones de negocios|activos intangibles|adquisiciones|deterioro)\b"
    ),
    "Dividendos y Recompras": (
        r"\b(share repurchase|buyback|treasury stock|dividends declared|capital allocation|"
        r"recompra de acciones|autocartera|dividendos|retribuci[oó]n al accionista)\b"
    ),
    "SBC y Non-GAAP": (
        r"\b(stock-based compensation|share-based compensation|non-gaap|adjusted operating|"
        r"remuneraci[oó]n basada en acciones|medidas alternativas de rendimiento|resultado ajustado)\b"
    ),
    "Directiva e Insiders": (
        r"\b(beneficial ownership|executive compensation|proxy|chief executive|incentive plan|"
        r"consejo de administraci[oó]n|remuneraciones|participaci[oó]n accionarial|alta direcci[oó]n)\b"
    ),
    "Riesgos (Item 1A / Riesgos)": (
        r"\b(risk factors|item 1a|litigation|regulatory risk|cybersecurity|"
        r"factores de riesgo|litigios|riesgos regulatorios|gesti[oó]n de riesgos)\b"
    ),
    "Guidance, Trimestre y KPIs": (
        r"\b(guidance|outlook|full year|recurring revenue|arr\b|rpo\b|backlog|"
        r"perspectivas|previsiones|ingresos recurrentes|cartera de pedidos)\b"
    ),
}

FOOTNOTE_BOOST_RE = re.compile(r"\b(note\s+\d+|nota\s+\d+|item\s+7|item\s+8|\$\s*\d|€\s*\d|\d{1,3},\d{3})\b", re.IGNORECASE)


def select_balanced_hits(scored_labels: list[tuple[int, int, str]], total_chunks: int, max_hits: int = 20) -> list[str]:
    """
    Evita que las primeras 15 menciones en el Indice / Item 1A oculten las Notas Financieras
    de la segunda mitad del 10-K / Memoria Anual.
    Reserva hasta la mitad de los slots para la primera mitad y al menos la mitad para el tramo final (50%-100%).
    """
    if len(scored_labels) <= max_hits:
        return [lbl for _, _, lbl in scored_labels]

    midpoint = total_chunks // 2
    first_half = [item for item in scored_labels if item[0] < midpoint]
    second_half = [item for item in scored_labels if item[0] >= midpoint]

    # Ordenar cada mitad por relevancia (notas contables y bloques con cifras primero), manteniendo luego orden de aparicion
    first_half_sorted = sorted(first_half, key=lambda t: (-t[1], t[0]))[: max_hits // 2]
    second_half_sorted = sorted(second_half, key=lambda t: (-t[1], t[0]))[: max_hits - len(first_half_sorted)]

    combined = sorted(first_half_sorted + second_half_sorted, key=lambda t: t[0])
    return [lbl for _, _, lbl in combined]


def scan_topics_in_chunks(chunks: list[tuple[str, str]]) -> dict[str, list[str]]:
    raw_hits: dict[str, list[tuple[int, int, str]]] = {k: [] for k in TOPIC_PATTERNS}
    total = max(len(chunks), 1)

    for idx, (label, text) in enumerate(chunks):
        low = text.lower()
        boost = len(FOOTNOTE_BOOST_RE.findall(text))
        for topic, pattern in TOPIC_PATTERNS.items():
            matches = re.findall(pattern, low)
            if matches:
                score = len(matches) * 2 + min(boost, 6)
                raw_hits[topic].append((idx, score, label))

    return {topic: select_balanced_hits(items, total, max_hits=20) for topic, items in raw_hits.items()}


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
    parser = argparse.ArgumentParser(description="Indexa PDFs y TXT locales (EN/ES) para extractores OpenSpec.")
    parser.add_argument("--inputs", required=True, help="Carpeta 00_Inputs")
    parser.add_argument("--out", required=True, help="Carpeta de salida 00_Inputs/indexed")
    args = parser.parse_args()

    inputs_dir = Path(args.inputs)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    index_lines = [
        "# Indice Maestro de Documentos Indexados (`00_Inputs/indexed/`)\n",
        "> Incluye referencias equilibradas entre la primera mitad (Negocio/Riesgos) y la segunda mitad (MD&A y Notas Financieras).\n",
    ]

    processed = 0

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
