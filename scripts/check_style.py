#!/usr/bin/env python3
"""Check the beginner program against the authoring rules in AUTHORING.md.

Markdown rules (prose only: fenced code blocks and inline code are skipped):
  - no em dashes, no emojis, no GitHub alert blocks (> [!NOTE] and friends)
  - no banned words (hype words and "simply", "just", "obviously", "easy");
    the template heading "What you just saw" and its anchor are allowed
  - no exclamation marks, no "Context Play"
  - the unverified marker is written exactly **Not verified here.**
  - one H1, no heading deeper than H3
  - every code fence has a language; sh blocks carry no "$ " prompts
  - UTF-8, LF line endings, final newline, no trailing spaces
  - prose word limits (code blocks, tables, HTML lines and URLs excluded):
    quickstart pages and plays 900 words, start pages other than the hub 600

SVG rules (the program diagrams in brand/):
  - valid XML, role="img", <title> and <desc>, no <script> or <foreignObject>
  - colours from the brand palette only, no gradients, filters or animation
  - under 6 KB

Usage: python3 scripts/check_style.py [FILE ...]
With no arguments it checks README.md, AUTHORING.md, every Markdown file under start/,
quickstarts/, gallery/, playbook/ and reference/, and the program SVGs.
"""
from __future__ import annotations

import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROGRAM_DIRS = ("start", "quickstarts", "gallery", "playbook", "reference")
PROGRAM_SVGS = (
    "brand/learning-path.svg",
    "brand/observe-vs-replay.svg",
    "brand/quickstart-steps.svg",
    "brand/playbook-loop.svg",
    "brand/scope-ladder.svg",
)
PALETTE = {
    "#faf9f6",  # Paper
    "#252033",  # Ink
    "#5137a4",  # Violet
    "#b5a0ee",  # Lilac
    "#f0eafb",  # Mist
    "#ffffff", "#fff", "white",  # White
    "#605970",  # Muted
    "#ded7e7",  # Rule
    "none", "currentcolor", "transparent",
}
SVG_MAX_BYTES = 6 * 1024

BANNED = [
    r"powerful(?:ly)?", r"seamless(?:ly)?", r"effortless(?:ly)?", r"magic(?:al|ally)?",
    r"blazing(?:ly)?", r"revolutionary", r"supercharg(?:e|es|ed|ing)", r"unlock(?:s|ed|ing)?",
    r"game[- ]changing", r"simply", r"just", r"obviously", r"eas(?:y|ier|iest|ily)",
]
BANNED_RE = re.compile(r"\b(" + "|".join(BANNED) + r")\b", re.I)
ALLOWED_PHRASES = re.compile(r"what you just saw|what-you-just-saw", re.I)
EMOJI_RE = re.compile(
    "[\U0001F000-\U0001FAFF\U00002600-\U000027BF\U00002B00-\U00002BFF\U0000FE0F\U0000200D\U000020E3]"
)
FENCE = re.compile(r"^(\s{0,3})(`{3,}|~{3,})\s*([^\s`]*)")
INLINE_CODE = re.compile(r"(`+)(?:(?!\1).)+?\1")
HEADING = re.compile(r"^\s{0,3}(#{1,6})\s")
URL_RE = re.compile(r"\]\([^)]*\)|<[^>]+>|https?://\S+")


def word_limit(rel: str) -> int | None:
    parts = rel.split("/")
    if len(parts) != 2 or parts[1] == "README.md":
        return None
    if parts[0] == "quickstarts" and parts[1].endswith(".md"):
        return 900
    if parts[0] == "playbook" and re.match(r"\d\d-", parts[1]):
        return 900
    if parts[0] == "start" and parts[1].endswith(".md"):
        return 600
    return None


def prose_words(text: str) -> int:
    count = 0
    for line in text.splitlines():
        stripped = line.strip()
        if stripped.startswith("|") or stripped.startswith("<"):
            continue
        line = URL_RE.sub(" ", line)
        count += len(re.findall(r"[A-Za-z0-9][\w'.:/+-]*", line))
    return count


def check_markdown(path: Path, rel: str, errors: list[str]) -> None:
    raw = path.read_bytes()
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        errors.append(f"{rel}: not UTF-8")
        return
    if b"\r" in raw:
        errors.append(f"{rel}: CRLF line endings")
    if raw and not raw.endswith(b"\n"):
        errors.append(f"{rel}: no final newline")

    fence = None
    fence_lang = ""
    h1 = 0
    prose_lines: list[str] = []
    for number, line in enumerate(text.splitlines(), 1):
        where = f"{rel}:{number}"
        if line != line.rstrip():
            errors.append(f"{where}: trailing whitespace")
        match = FENCE.match(line)
        if fence:
            if match and match.group(2)[0] == fence[0] and len(match.group(2)) >= len(fence) and not match.group(3):
                fence = None
                continue
            if fence_lang in ("sh", "bash", "shell", "console") and re.match(r"\s*\$ ", line):
                errors.append(f"{where}: drop the '$ ' prompt in command blocks")
            continue
        if match:
            fence, fence_lang = match.group(2), match.group(3).lower()
            if not fence_lang:
                errors.append(f"{where}: code fence without a language")
            continue

        prose = INLINE_CODE.sub("", line)
        prose_lines.append(line)
        heading = HEADING.match(line)
        if heading:
            level = len(heading.group(1))
            h1 += level == 1
            if level > 3:
                errors.append(f"{where}: heading deeper than H3")
        if "\u2014" in prose:
            errors.append(f"{where}: em dash")
        emoji = EMOJI_RE.search(prose)
        if emoji:
            errors.append(f"{where}: emoji or pictograph U+{ord(emoji.group(0)):04X}")
        if re.match(r"\s*>\s*\[!", prose):
            errors.append(f"{where}: GitHub alert block")
        for word in BANNED_RE.findall(ALLOWED_PHRASES.sub("", URL_RE.sub(" ", prose))):
            errors.append(f"{where}: banned word '{word}'")
        if "!" in re.sub(r"!\[|\[!|<!--|!=", "", URL_RE.sub(" ", prose)):
            errors.append(f"{where}: exclamation mark")
        if re.search(r"\bContext Play\b", prose):
            errors.append(f"{where}: write ContextPlay, not Context Play")
        if re.search(r"not verified here", prose, re.I) and "**Not verified here.**" not in prose:
            errors.append(f"{where}: write the marker exactly as **Not verified here.**")
    if fence:
        errors.append(f"{rel}: unclosed code fence")
    if h1 != 1:
        errors.append(f"{rel}: {h1} H1 headings, expected 1")
    limit = word_limit(rel)
    if limit:
        words = prose_words("\n".join(prose_lines))
        if words > limit:
            errors.append(f"{rel}: {words} prose words, limit {limit}")


def check_svg(path: Path, rel: str, errors: list[str]) -> None:
    raw = path.read_bytes()
    if len(raw) > SVG_MAX_BYTES:
        errors.append(f"{rel}: {len(raw)} bytes, limit {SVG_MAX_BYTES}")
    try:
        root = ET.fromstring(raw)
    except ET.ParseError as exc:
        errors.append(f"{rel}: invalid XML ({exc})")
        return
    ns = "{http://www.w3.org/2000/svg}"
    if root.tag != f"{ns}svg":
        errors.append(f"{rel}: root is not an SVG element")
    if root.get("role") != "img":
        errors.append(f'{rel}: missing role="img"')
    for tag in ("title", "desc"):
        if root.find(f"{ns}{tag}") is None:
            errors.append(f"{rel}: missing <{tag}>")
    forbidden = {"script", "foreignObject", "linearGradient", "radialGradient", "filter",
                 "animate", "animateTransform", "animateMotion", "image"}
    colours = set()
    for el in root.iter():
        name = el.tag.replace(ns, "")
        if name in forbidden:
            errors.append(f"{rel}: <{name}> is not allowed")
        for attr in ("fill", "stroke", "stop-color", "color"):
            if el.get(attr):
                colours.add(el.get(attr).strip().lower())
        style = el.get("style") or ""
        colours.update(v.strip().lower() for v in re.findall(r"(?:fill|stroke|color)\s*:\s*([^;]+)", style))
    for colour in sorted(colours - PALETTE):
        errors.append(f"{rel}: colour {colour} is outside the brand palette")


def collect(args: list[str]) -> list[Path]:
    if args:
        return [Path(a).resolve() for a in args]
    files = [ROOT / name for name in ("README.md", "AUTHORING.md") if (ROOT / name).exists()]
    for folder in PROGRAM_DIRS:
        files.extend(sorted((ROOT / folder).rglob("*.md")))
    files.extend(ROOT / svg for svg in PROGRAM_SVGS if (ROOT / svg).exists())
    return files


def main() -> int:
    errors: list[str] = []
    files = collect(sys.argv[1:])
    for path in files:
        rel = str(path.relative_to(ROOT)) if path.is_relative_to(ROOT) else str(path)
        if path.suffix == ".svg":
            check_svg(path, rel, errors)
        else:
            check_markdown(path, rel, errors)
    for error in errors:
        print(f"FAIL {error}")
    print(f"check_style: {len(files)} files, {len(errors)} problems")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
