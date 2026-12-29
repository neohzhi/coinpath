#!/usr/bin/env python3
"""Generates the hosted copies of Coinpath's Terms of Service and Privacy Policy.

Reads lib/features/legal/domain/legal_documents.dart (the same file the in-app
viewer renders) and writes docs/legal/{privacy-policy,terms-of-service}.{md,html}
and docs/legal/index.html.

    python3 tool/generate_legal_docs.py          # regenerate
    python3 tool/generate_legal_docs.py --check  # exit 1 if the files are stale
"""
import datetime
import html
import re
import sys
from pathlib import Path

MONTHS = (
    "",
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
)

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "lib/features/legal/domain/legal_documents.dart"
OUT = ROOT / "docs/legal"

CSS = """
:root{color-scheme:light dark;--bg:#f4f7fa;--card:#fff;--fg:#14202e;--muted:#475569;--accent:#2b4c7e;--line:#d5dde6}
@media (prefers-color-scheme:dark){:root{--bg:#0f141c;--card:#17202d;--fg:#e6edf5;--muted:#a9b6c6;--accent:#8fb4e0;--line:#2a3646}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:16px/1.6 system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
main{max-width:760px;margin:0 auto;padding:24px 16px 64px}h1{font-size:1.6rem;margin:0 0 4px}
.meta{color:var(--muted);margin:0 0 20px;font-size:.9rem}section{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:14px 18px;margin:14px 0}
h2{font-size:1.05rem;margin:0 0 8px;color:var(--accent)}p{margin:.5em 0}ul{margin:.5em 0;padding-left:1.2em}a{color:var(--accent)}
""".strip()


def tokenize(text):
    """Yields ('str', value) for each run of adjacent literals, plus idents and punctuation."""
    i, n, tokens = 0, len(text), []
    while i < n:
        c = text[i]
        if c == "/" and text.startswith("//", i):
            i = text.index("\n", i) if "\n" in text[i:] else n
        elif c == "'":
            j, buf = i + 1, []
            while True:
                if text[j] == "\\":
                    nxt = text[j + 1]
                    buf.append({"n": "\n", "'": "'", "\\": "\\", "$": "$", '"': '"'}.get(nxt, nxt))
                    j += 2
                elif text[j] == "'":
                    break
                else:
                    buf.append(text[j])
                    j += 1
            value = "".join(buf)
            if tokens and tokens[-1][0] == "str":
                tokens[-1] = ("str", tokens[-1][1] + value)
            else:
                tokens.append(("str", value))
            i = j + 1
        elif c.isalpha() or c == "_":
            m = re.compile(r"[A-Za-z_]\w*").match(text, i)
            tokens.append(("id", m.group(0)))
            i = m.end()
        elif c in "()[]:,;=":
            tokens.append(("p", c))
            i += 1
        else:
            i += 1
    return tokens


def parse_string_list(tokens, k):
    """Parses `[ '...', '...' ]` starting at `[` and returns (list, next_index)."""
    assert tokens[k] == ("p", "["), f"Expected '[' at {k}, got {tokens[k]}"
    k += 1
    items = []
    while tokens[k] != ("p", "]"):
        if tokens[k][0] == "str":
            items.append(tokens[k][1])
        k += 1
    return items, k + 1


def parse(text):
    version_match = re.search(r"const int kLegalPolicyVersion = (\d+);", text)
    if version_match is None:
        raise ValueError("Missing const int kLegalPolicyVersion")
    version = int(version_match.group(1))

    date_match = re.search(
        r"(?:final|const) DateTime kLegalLastUpdatedDate = DateTime\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\);",
        text,
    )
    if date_match is None:
        raise ValueError("Missing kLegalLastUpdatedDate = DateTime(YYYY, M, D)")
    d = datetime.date(int(date_match.group(1)), int(date_match.group(2)), int(date_match.group(3)))
    updated = f"{d.day} {MONTHS[d.month]} {d.year}"

    tokens = tokenize(text)
    docs = {}
    k = 0
    while k < len(tokens):
        kind, val = tokens[k]
        if kind == "id" and val in ("privacyPolicy", "termsOfService") and k + 1 < len(tokens) and tokens[k + 1] == ("p", "="):
            doc = {"sections": []}
            doc_key = val
            k += 2
            depth = 0
            while True:
                kind, val = tokens[k]
                if (kind, val) == ("p", "("):
                    depth += 1
                elif (kind, val) == ("p", ")"):
                    depth -= 1
                    if depth == 0:
                        break
                elif kind == "id" and val == "LegalSection" and k + 1 < len(tokens) and tokens[k + 1] == ("p", "("):
                    doc["sections"].append({"heading": "", "paragraphs": [], "bullets": []})
                elif kind == "id" and val in ("title", "summary") and tokens[k + 1] == ("p", ":"):
                    doc[val] = tokens[k + 2][1]
                    k += 2
                elif kind == "id" and val == "heading" and tokens[k + 1] == ("p", ":"):
                    doc["sections"][-1]["heading"] = tokens[k + 2][1]
                    k += 2
                elif kind == "id" and val in ("paragraphs", "bullets") and tokens[k + 1] == ("p", ":"):
                    items, k = parse_string_list(tokens, k + 2)
                    doc["sections"][-1][val] = items
                    continue
                k += 1
            docs[doc_key] = doc
        k += 1
    return docs, version, updated


def to_markdown(doc, updated, version):
    lines = [f"# Coinpath {doc['title']}", "", f"Last updated: {updated} (version {version})", "", doc["summary"], ""]
    for idx, s in enumerate(doc["sections"], start=1):
        lines += [f"## {idx}. {s['heading']}", ""]
        for p in s["paragraphs"]:
            lines += [p, ""]
        for b in s["bullets"]:
            lines.append(f"- {b}")
        if s["bullets"]:
            lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def page(title, body):
    return (
        "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n"
        "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n"
        f"<title>{html.escape(title)}</title>\n<style>{CSS}</style>\n</head>\n<body>\n<main>\n{body}</main>\n</body>\n</html>\n"
    )


def to_html(doc, updated, version):
    title = f"Coinpath {doc['title']}"
    body = [
        f"<h1>{html.escape(title)}</h1>\n",
        f"<p class=\"meta\">Last updated: {html.escape(updated)} (version {version})</p>\n",
        f"<p>{html.escape(doc['summary'])}</p>\n",
    ]
    for idx, s in enumerate(doc["sections"], start=1):
        body.append(f"<section>\n<h2>{idx}. {html.escape(s['heading'])}</h2>\n")
        for p in s["paragraphs"]:
            body.append(f"<p>{html.escape(p)}</p>\n")
        if s["bullets"]:
            body.append("<ul>\n")
            for b in s["bullets"]:
                body.append(f"<li>{html.escape(b)}</li>\n")
            body.append("</ul>\n")
        body.append("</section>\n")
    return page(title, "".join(body))


def build():
    docs, version, updated = parse(SRC.read_text(encoding="utf8"))
    assert version and updated and set(docs) == {"privacyPolicy", "termsOfService"}, "could not read legal_documents.dart"
    files = {}
    names = {"privacyPolicy": "privacy-policy", "termsOfService": "terms-of-service"}
    for key, stem in names.items():
        files[f"{stem}.md"] = to_markdown(docs[key], updated, version)
        files[f"{stem}.html"] = to_html(docs[key], updated, version)
    index = (
        f"<h1>Coinpath</h1>\n<p class=\"meta\">Last updated: {html.escape(updated)}</p>\n"
        "<ul>\n<li><a href=\"privacy-policy.html\">Privacy Policy</a></li>\n"
        "<li><a href=\"terms-of-service.html\">Terms of Service</a></li>\n</ul>\n"
    )
    files["index.html"] = page("Coinpath: legal", index)
    return files


def main():
    files = build()
    if "--check" in sys.argv:
        stale = [n for n, c in files.items() if not (OUT / n).exists() or (OUT / n).read_text(encoding="utf8") != c]
        if stale:
            print("Out of date:", ", ".join(stale))
            sys.exit(1)
        print("Hosted legal copies are up to date.")
        return
    OUT.mkdir(parents=True, exist_ok=True)
    for name, content in files.items():
        (OUT / name).write_text(content, encoding="utf8")
        print("wrote", (OUT / name).relative_to(ROOT))


if __name__ == "__main__":
    main()
