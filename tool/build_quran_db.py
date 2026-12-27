#!/usr/bin/env python3
"""Build the bundled offline Quran index from quran_mushaf's local page asset."""

from __future__ import annotations

import argparse
import json
import os
import sqlite3
import sys
import unicodedata
from collections import defaultdict
from pathlib import Path
from urllib.parse import unquote, urlparse

EXPECTED_SURAHS = 114
EXPECTED_AYAHS = 6236
EXPECTED_PAGES = 604
BRAND = "quran_mushaf 0.2.1"
SURAH_HEADER_PREFIX = "سُورَةُ"
AYAH_MARK = "\u06dd"

SCHEMA = """
CREATE TABLE meta (
  key TEXT NOT NULL PRIMARY KEY,
  value TEXT NOT NULL
);
CREATE TABLE surahs (
  number INTEGER NOT NULL PRIMARY KEY,
  name_arabic TEXT NOT NULL,
  first_page INTEGER NOT NULL,
  ayah_count INTEGER NOT NULL
);
CREATE TABLE ayahs (
  surah INTEGER NOT NULL,
  ayah INTEGER NOT NULL,
  text_uthmani TEXT NOT NULL,
  text_search TEXT NOT NULL,
  first_page INTEGER NOT NULL,
  PRIMARY KEY (surah, ayah)
);
CREATE TABLE pages (
  number INTEGER NOT NULL PRIMARY KEY,
  surah INTEGER NOT NULL,
  ayah INTEGER NOT NULL
);
CREATE TABLE page_ayahs (
  page INTEGER NOT NULL,
  surah INTEGER NOT NULL,
  ayah INTEGER NOT NULL,
  PRIMARY KEY (page, surah, ayah)
);
CREATE INDEX idx_ayahs_first_page ON ayahs (first_page);
CREATE INDEX idx_page_ayahs_ref ON page_ayahs (surah, ayah);
"""

ALEF_VARIANTS = {"\u0622", "\u0623", "\u0625", "\u0671", "\u0672", "\u0673"}
DIGIT_MAP = str.maketrans("٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹", "01234567890123456789")


class ContentError(ValueError):
    pass


def normalize_search(text: str) -> str:
    output: list[str] = []
    for char in text:
        category = unicodedata.category(char)
        if category.startswith("M") or category == "Cf":
            continue
        if char in {"\u0640", "\u0621"}:
            continue
        if char in ALEF_VARIANTS:
            output.append("\u0627")
            continue
        if char == "\u0649":
            output.append("\u064a")
            continue
        if char == "\u0629":
            output.append("\u0647")
            continue
        if char == "\u0624":
            output.append("\u0648")
            continue
        if char == "\u0626":
            output.append("\u064a")
            continue
        output.append(char)
    normalized = "".join(output).translate(DIGIT_MAP).lower()
    return " ".join(normalized.split())


def find_installed_asset(project_root: Path) -> Path:
    config_path = project_root / ".dart_tool" / "package_config.json"
    if not config_path.is_file():
        raise ContentError("Run `flutter pub get` before generating the database.")
    config = json.loads(config_path.read_text(encoding="utf-8"))
    for package in config.get("packages", []):
        if package.get("name") != "quran_mushaf":
            continue
        root_uri = package.get("rootUri", "")
        if root_uri.startswith("file:"):
            path = unquote(urlparse(root_uri).path)
            if os.name == "nt" and len(path) > 2 and path[0] == "/" and path[2] == ":":
                path = path[1:]
            package_root = Path(path)
        else:
            package_root = (config_path.parent / root_uri).resolve()
        asset = package_root / "assets" / "madina_pages_v1.json"
        if not asset.is_file():
            raise ContentError(f"quran_mushaf page asset is missing: {asset}")
        return asset
    raise ContentError("The quran_mushaf package is not installed. Run `flutter pub get`.")


def parse_asset(asset_path: Path) -> dict:
    raw = json.loads(asset_path.read_text(encoding="utf-8"))
    pages = raw.get("pages")
    if not isinstance(pages, list) or len(pages) != EXPECTED_PAGES:
        actual = len(pages) if isinstance(pages, list) else "invalid"
        raise ContentError(f"Expected {EXPECTED_PAGES} pages, found {actual}.")

    surahs: list[dict] = []
    ayahs: dict[tuple[int, int], list[str]] = {}
    ayah_first_page: dict[tuple[int, int], int] = {}
    page_refs: dict[int, set[tuple[int, int]]] = defaultdict(set)
    page_first_ref: dict[int, tuple[int, int]] = {}

    current_surah = 0
    current_ayah = 1
    after_header = False
    ayah_open = False

    for page_number, raw_lines in enumerate(pages, start=1):
        if not isinstance(raw_lines, list) or not raw_lines:
            raise ContentError(f"Page {page_number} has no lines.")
        for line in raw_lines:
            if not isinstance(line, str) or not line.strip():
                raise ContentError(f"Page {page_number} contains an empty/invalid line.")
            if line.startswith(SURAH_HEADER_PREFIX):
                if ayah_open:
                    raise ContentError(
                        f"Ayah {current_surah}:{current_ayah} is not closed before surah {current_surah + 1}."
                    )
                current_surah += 1
                current_ayah = 1
                after_header = True
                ayah_open = False
                name = line[len(SURAH_HEADER_PREFIX):].strip()
                if not name:
                    raise ContentError(f"Surah header on page {page_number} has no name.")
                surahs.append(
                    {
                        "number": current_surah,
                        "name_arabic": name,
                        "first_page": page_number,
                        "ayah_count": 0,
                    }
                )
                continue

            if current_surah == 0:
                raise ContentError(f"Quran text appears before the first surah header on page {page_number}.")

            if after_header and line.startswith("بِسْمِ") and AYAH_MARK not in line:
                after_header = False
                current_ayah = 1
                ayah_open = False
                continue
            after_header = False

            for token in line.split(" "):
                if not token:
                    continue
                if token.startswith(AYAH_MARK):
                    digits = token[1:]
                    if not digits or any(ch < "\u0660" or ch > "\u0669" for ch in digits):
                        raise ContentError(f"Invalid ayah rosette {token!r} on page {page_number}.")
                    number = int(digits.translate(DIGIT_MAP))
                    if number != current_ayah or not ayah_open:
                        raise ContentError(
                            f"Expected rosette {current_ayah} on page {page_number}, found {number}."
                        )
                    ref = (current_surah, current_ayah)
                    if ref not in ayahs or not ayahs[ref]:
                        raise ContentError(f"Ayah {current_surah}:{current_ayah} has no words.")
                    surahs[-1]["ayah_count"] += 1
                    ayah_open = False
                    current_ayah += 1
                    page_refs[page_number].add(ref)
                    continue

                ref = (current_surah, current_ayah)
                words = ayahs.setdefault(ref, [])
                if not words:
                    ayah_first_page[ref] = page_number
                words.append(token)
                ayah_open = True
                page_refs[page_number].add(ref)
                page_first_ref.setdefault(page_number, ref)

    if ayah_open:
        raise ContentError(f"Final ayah {current_surah}:{current_ayah} is not closed.")
    if current_surah != EXPECTED_SURAHS:
        raise ContentError(f"Expected {EXPECTED_SURAHS} surahs, found {current_surah}.")
    if len(ayahs) != EXPECTED_AYAHS:
        raise ContentError(f"Expected {EXPECTED_AYAHS} ayahs, found {len(ayahs)}.")
    for number in range(1, EXPECTED_SURAHS + 1):
        if surahs[number - 1]["number"] != number:
            raise ContentError(f"Surah numbering mismatch at {number}.")
        if surahs[number - 1]["ayah_count"] <= 0:
            raise ContentError(f"Surah {number} has no ayahs.")
    for surah in surahs:
        for ayah in range(1, surah["ayah_count"] + 1):
            ref = (surah["number"], ayah)
            if ref not in ayahs:
                raise ContentError(f"Missing ayah {ref[0]}:{ref[1]}.")
            if ref not in ayah_first_page or not ayahs[ref]:
                raise ContentError(f"Empty ayah {ref[0]}:{ref[1]}.")
    for page_number in range(1, EXPECTED_PAGES + 1):
        if page_number not in page_first_ref or not page_refs.get(page_number):
            raise ContentError(f"Page {page_number} has no Quran text references.")

    return {
        "surahs": surahs,
        "ayahs": {ref: " ".join(words) for ref, words in ayahs.items()},
        "ayah_first_page": ayah_first_page,
        "page_refs": page_refs,
        "page_first_ref": page_first_ref,
    }


def write_database(parsed: dict, output_path: Path) -> None:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    temp_path = output_path.with_suffix(output_path.suffix + ".tmp")
    if temp_path.exists():
        temp_path.unlink()
    connection = sqlite3.connect(temp_path)
    try:
        connection.executescript(SCHEMA)
        with connection:
            connection.executemany(
                "INSERT INTO meta (key, value) VALUES (?, ?)",
                [
                    ("source", BRAND),
                    ("source_asset", "assets/madina_pages_v1.json"),
                    ("edition", "Madani 15-line Mushaf, Hafs Uthmani"),
                    ("schema_version", "1"),
                    ("total_surahs", str(EXPECTED_SURAHS)),
                    ("total_ayahs", str(EXPECTED_AYAHS)),
                    ("total_pages", str(EXPECTED_PAGES)),
                ],
            )
            connection.executemany(
                "INSERT INTO surahs (number, name_arabic, first_page, ayah_count) VALUES (?, ?, ?, ?)",
                [
                    (s["number"], s["name_arabic"], s["first_page"], s["ayah_count"])
                    for s in parsed["surahs"]
                ],
            )
            ayah_rows = []
            for (surah, ayah), text in sorted(parsed["ayahs"].items()):
                search_text = normalize_search(text)
                if not search_text:
                    raise ContentError(f"Ayah {surah}:{ayah} normalizes to empty text.")
                ayah_rows.append(
                    (surah, ayah, text, search_text, parsed["ayah_first_page"][(surah, ayah)])
                )
            connection.executemany(
                "INSERT INTO ayahs (surah, ayah, text_uthmani, text_search, first_page) "
                "VALUES (?, ?, ?, ?, ?)",
                ayah_rows,
            )
            connection.executemany(
                "INSERT INTO pages (number, surah, ayah) VALUES (?, ?, ?)",
                [
                    (page, *parsed["page_first_ref"][page])
                    for page in range(1, EXPECTED_PAGES + 1)
                ],
            )
            connection.executemany(
                "INSERT INTO page_ayahs (page, surah, ayah) VALUES (?, ?, ?)",
                [
                    (page, surah, ayah)
                    for page in range(1, EXPECTED_PAGES + 1)
                    for surah, ayah in sorted(parsed["page_refs"][page])
                ],
            )
        connection.execute("PRAGMA user_version = 1")
        connection.execute("VACUUM")
        integrity = connection.execute("PRAGMA integrity_check").fetchone()[0]
        if integrity != "ok":
            raise ContentError(f"Generated database failed integrity check: {integrity}")
    except Exception:
        connection.close()
        temp_path.unlink(missing_ok=True)
        raise
    connection.close()
    os.replace(temp_path, output_path)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--output",
        type=Path,
        default=Path(__file__).resolve().parent.parent / "assets" / "database" / "quran.sqlite",
    )
    args = parser.parse_args()
    project_root = Path(__file__).resolve().parent.parent
    try:
        asset_path = find_installed_asset(project_root)
        parsed = parse_asset(asset_path)
        write_database(parsed, args.output)
    except (ContentError, OSError, sqlite3.Error, json.JSONDecodeError) as error:
        print(f"Database generation failed: {error}", file=sys.stderr)
        return 1
    size_kb = args.output.stat().st_size / 1024
    print(
        f"Generated {args.output} ({size_kb:.1f} KiB): "
        f"{len(parsed['surahs'])} surahs, {len(parsed['ayahs'])} ayahs, {EXPECTED_PAGES} pages."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
