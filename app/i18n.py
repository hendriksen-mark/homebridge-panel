"""Languages: current language, translation of texts and number/date formats.

Texts are written in English in the code: `tr("...")` in Python, `qsTr("...")` in QML.
Translations live in `translations/*.json`. Placeholders are `{name}` in Python and `%1`
in QML. `tests/test_i18n.py` checks that nothing is missing and placeholders are preserved.
"""
from __future__ import annotations

import os

from PySide6.QtCore import QLocale

from .i18n_catalog import CATALOG, LANGS


def _locale(code: str) -> QLocale:
    locale = QLocale(code.replace("-", "_"))
    if locale.language() == QLocale.Language.C:
        raise ValueError(f"Unsupported translation locale: {code}")
    return locale


LANGUAGES = {"en": "English"}
for code in LANGS:
    name = _locale(code).nativeLanguageName()
    LANGUAGES[code] = name[0].upper() + name[1:]

# Preserve the existing display formats; Qt supplies formats for new locales.
_EXISTING_FORMATS = {
    "en": ("en_GB", ".", ",", "dddd, d MMMM"),
    "de": ("de_DE", ",", ".", "dddd, d. MMMM"),
    "fr": ("fr_FR", ",", " ", "dddd d MMMM"),
    "it": ("it_IT", ",", ".", "dddd d MMMM"),
    "es": ("es_ES", ",", ".", "dddd, d 'de' MMMM"),
    "pt": ("pt_PT", ",", " ", "dddd, d 'de' MMMM"),
}


def _format(code: str) -> tuple[str, str, str, str]:
    if code in _EXISTING_FORMATS:
        return _EXISTING_FORMATS[code]
    locale = _locale(code)
    return (code.replace("-", "_"), locale.decimalPoint(), locale.groupSeparator(),
            locale.dateFormat(QLocale.FormatType.LongFormat))


FORMATS = {code: _format(code) for code in LANGUAGES}
_language = "en"


def system_language() -> str:
    """Language of the operating system (LANGUAGE/LC_ALL/LC_MESSAGES/LANG), English if unsupported."""
    available = {language.replace("-", "_").lower(): language for language in LANGUAGES}
    for var in ("LANGUAGE", "LC_ALL", "LC_MESSAGES", "LANG"):
        value = os.environ.get(var, "")
        for part in value.split(":"):
            code = part.split(".", 1)[0].split("@", 1)[0].replace("-", "_").lower()
            if code in available:
                return available[code]
            if code.split("_", 1)[0] in available:
                return available[code.split("_", 1)[0]]
    return "en"


def resolve(setting: str) -> str:
    """Setting value ("auto" or a language code) -> language code."""
    return system_language() if setting == "auto" or setting not in LANGUAGES else setting


def set_language(code: str) -> None:
    global _language
    _language = code if code in LANGUAGES else "en"


def language() -> str:
    return _language


def lookup(text: str) -> str:
    """Translation of `text` in the current language, or "" if there is none (English)."""
    if _language == "en":
        return ""
    return CATALOG.get(text, {}).get(_language, "")


def tr(text: str) -> str:
    """Translates an English text; use `.format(...)` afterwards for {placeholders}."""
    return lookup(text) or text


def decimal_point() -> str:
    return FORMATS[_language][1]


def fmt_number(value: float, decimals: int = 0, group: bool = True) -> str:
    """Number with the decimal point (and thousands separator if group) of the current language."""
    s = f"{value:,.{decimals}f}" if group else f"{value:.{decimals}f}"
    _, point, sep, _ = FORMATS[_language]
    return s.replace(",", "\x00").replace(".", point).replace("\x00", sep)


def locale_name() -> str:
    return FORMATS[_language][0]


def date_format() -> str:
    return FORMATS[_language][3]
