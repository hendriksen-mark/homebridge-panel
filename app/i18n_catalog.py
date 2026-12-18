"""Load Weblate-compatible JSON translations for the application."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Any


_TRANSLATIONS_DIR = Path(__file__).with_name("translations")


def _unique_object(pairs: list[tuple[str, Any]]) -> dict[str, Any]:
    result: dict[str, Any] = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"Duplicate translation key: {key}")
        result[key] = value
    return result


def _load(language: str) -> dict[str, str]:
    path = _TRANSLATIONS_DIR / f"{language}.json"
    data: Any = json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=_unique_object)
    if not isinstance(data, dict) or not all(
        isinstance(source, str) and isinstance(translation, str)
        for source, translation in data.items()
    ):
        raise ValueError(f"Invalid translation catalog: {path}")
    return data


SOURCE = _load("en")
LANGS = tuple(path.stem for path in sorted(_TRANSLATIONS_DIR.glob("*.json")) if path.stem != "en")
TRANSLATIONS = {language: _load(language) for language in LANGS}

CATALOG: dict[str, dict[str, str]] = {
    source: {language: TRANSLATIONS[language].get(source, "") for language in LANGS}
    for source in SOURCE
}
