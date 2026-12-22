#!/usr/bin/env python3
"""Check links in the beginner program pages. Offline: nothing is fetched.

Fails on:
  - a relative link or image whose target file does not exist,
  - a #anchor that no heading or explicit id in the target page provides,
  - an absolute GitHub link (contextplay-ai/<repo>/blob|tree/main/<path>) or a
    handbook link whose file is missing from origin/main in a local checkout of that
    repository, or from the working tree when the link stays in the page's own
    repository. Run git fetch first: the checker reads the local origin/main ref.
    A checkout without that ref is checked in its working tree with a WARN line.
    A repository without a local checkout is reported and skipped.

Other external URLs are counted and listed with --list-external, never fetched.

Usage:
  python3 scripts/check_links.py [--list-external] [--tutorials-ref REF] [FILE_OR_DIR ...]

--tutorials-ref REF checks every contextplay-tutorials/blob/main link against the Git
ref REF of this repository, including links from this repository's own pages.

With no arguments it checks README.md, AUTHORING.md and every Markdown file under
start/, quickstarts/, gallery/, playbook/, reference/ and labs/. Local checkouts are found
in the parent directory of this repository, or through CONTEXTPLAY_<NAME>_DIR
(for example CONTEXTPLAY_EXAMPLES_DIR, CONTEXTPLAY_CORE_DIR, CONTEXTPLAY_DOCS_DIR).
"""
from __future__ import annotations

import argparse
import functools
import os
import re
import subprocess
import sys
import unicodedata
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parent.parent
PROGRAM_DIRS = ("start", "quickstarts", "gallery", "playbook", "reference", "labs")
TOP_FILES = ("README.md", "AUTHORING.md")

ORG = "contextplay-ai"
# GitHub repository name -> environment variable and default local folder name.
REPOS = {
    "contextplay": ("CONTEXTPLAY_CORE_DIR", "contextplay"),
    "contextplay-examples": ("CONTEXTPLAY_EXAMPLES_DIR", "contextplay-examples"),
    "contextplay-docs": ("CONTEXTPLAY_DOCS_DIR", "contextplay-docs"),
    "contextplay-tutorials": ("CONTEXTPLAY_TUTORIALS_DIR", "contextplay-tutorials"),
}
HANDBOOK = "https://contextplay-ai.github.io/contextplay/docs/handbook/"
TUTORIALS_REF: str | None = None

FENCE = re.compile(r"^\s{0,3}(`{3,}|~{3,})")
INLINE_CODE = re.compile(r"(`+)(?:(?!\1).)+?\1")
MD_LINK = re.compile(r"!?\[(?:[^\[\]]|\[[^\]]*\])*\]\(\s*<?([^)\s>]+)>?(?:\s+\"[^\"]*\")?\s*\)")
REF_DEF = re.compile(r"^\s{0,3}\[[^\]]+\]:\s*<?(\S+?)>?(?:\s|$)")
HTML_ATTR = re.compile(r"\b(?:src|srcset|href)\s*=\s*\"([^\"]+)\"")
HEADING = re.compile(r"^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$")
EXPLICIT_ID = re.compile(r"<a\s+(?:id|name)\s*=\s*\"([^\"]+)\"", re.I)


def local_repo(name: str) -> Path | None:
    env, folder = REPOS[name]
    if name == "contextplay-tutorials":
        return ROOT
    path = Path(os.environ.get(env) or ROOT.parent / folder)
    return path if path.is_dir() else None


def slugify(text: str) -> str:
    """GitHub heading anchor: strip markup, lowercase, drop punctuation, spaces to hyphens."""
    text = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"<[^>]+>", "", text)
    text = text.replace("`", "").lower()
    out = []
    for ch in text:
        cat = unicodedata.category(ch)
        if ch in " -_" or cat[0] in "LN" or cat == "Mn":
            out.append(ch)
    return "".join(out).replace(" ", "-")


def strip_code(lines: list[str]) -> list[tuple[int, str]]:
    """Return (line number, text) for lines outside fenced code, with inline code removed."""
    kept, fence = [], None
    for number, line in enumerate(lines, 1):
        match = FENCE.match(line)
        if fence:
            if match and match.group(1)[0] == fence[0] and len(match.group(1)) >= len(fence):
                fence = None
            continue
        if match:
            fence = match.group(1)
            continue
        kept.append((number, INLINE_CODE.sub("", line)))
    return kept


_anchor_cache: dict[Path, set[str]] = {}


def anchors_of(path: Path, text: str | None = None) -> set[str]:
    if text is None and path in _anchor_cache:
        return _anchor_cache[path]
    found: set[str] = set()
    counts: dict[str, int] = {}
    if text is None:
        text = path.read_text(encoding="utf-8")
    fence = None
    for line in text.splitlines():
        match = FENCE.match(line)
        if fence:
            if match and match.group(1)[0] == fence[0] and len(match.group(1)) >= len(fence):
                fence = None
            continue
        if match:
            fence = match.group(1)
            continue
        found.update(EXPLICIT_ID.findall(line))
        heading = HEADING.match(line)
        if heading:
            slug = slugify(heading.group(2))
            n = counts.get(slug, 0)
            counts[slug] = n + 1
            found.add(slug if n == 0 else f"{slug}-{n}")
    _anchor_cache[path] = found
    return found


@functools.cache
def git(repo: Path, *args: str) -> str | None:
    """Output of a read-only Git command in a checkout, or None when it fails."""
    done = subprocess.run(["git", "-C", str(repo), *args], capture_output=True, text=True, encoding="utf-8")
    return done.stdout if done.returncode == 0 else None


@functools.cache
def main_ref(repo: Path) -> str | None:
    """origin/main when this folder is a checkout holding that ref. A plain copy inside another repository is not."""
    top = git(repo, "rev-parse", "--show-toplevel")
    if top and Path(top.strip()).resolve() == repo.resolve() and git(repo, "rev-parse", "--verify", "origin/main^{commit}"):
        return "origin/main"
    print(f"WARN no origin/main ref in {repo}: checking its links in the working tree")
    return None


def check_at_ref(repo: Path, ref: str, rel: str, anchor: str | None, where: str, errors: list[str]) -> None:
    """Check a path (and anchor) as it exists at a Git ref, not in the working tree."""
    spec = f"{ref}:{rel}".rstrip("/")
    kind = git(repo, "cat-file", "-t", spec)
    if kind is None:
        errors.append(f"{where}: missing at {ref} in {repo.name}: {rel}")
        return
    if anchor and rel.endswith(".md") and kind.strip() == "blob":
        if unquote(anchor).lower() not in anchors_of(repo / spec, git(repo, "show", spec)):
            errors.append(f"{where}: no anchor #{anchor} in {rel} at {ref} in {repo.name}")


def check_main(name: str, repo: Path, rel: str, anchor: str | None, md: Path, where: str, errors: list[str]) -> None:
    """Check a link to a repository's main branch. A page's own repository merges with it, so use the working tree."""
    if name == "contextplay-tutorials" and TUTORIALS_REF:
        ref = TUTORIALS_REF
    else:
        ref = None if md.is_relative_to(repo.resolve()) else main_ref(repo)
    if ref:
        check_at_ref(repo, ref, rel, anchor, where, errors)
    else:
        check_target(repo / rel if rel else repo, anchor, where, errors)


def targets(line: str) -> list[str]:
    urls = [m.group(1) for m in MD_LINK.finditer(line)]
    ref = REF_DEF.match(line)
    if ref:
        urls.append(ref.group(1))
    for value in HTML_ATTR.findall(line):
        # srcset may hold "a.svg 1x, b.svg 2x"
        urls.extend(part.strip().split()[0] for part in value.split(",") if part.strip())
    return urls


def check_target(path: Path, anchor: str | None, where: str, errors: list[str]) -> None:
    if not path.exists():
        errors.append(f"{where}: missing file {path}")
        return
    if anchor and path.suffix == ".md" and path.is_file():
        if unquote(anchor).lower() not in anchors_of(path):
            errors.append(f"{where}: no anchor #{anchor} in {path}")


def check_github(url: str, md: Path, where: str, errors: list[str], skipped: set[str]) -> bool:
    """Handle known absolute links. Return True when the URL was recognised."""
    parts = urlsplit(url)
    if url.startswith(HANDBOOK):
        repo = local_repo("contextplay-docs")
        page = parts.path.rsplit("/", 1)[-1]
        if repo is None:
            skipped.add("contextplay-docs")
            return True
        if not page.endswith(".html"):
            errors.append(f"{where}: handbook link without a page: {url}")
            return True
        check_main("contextplay-docs", repo, page[:-5] + ".md", parts.fragment or None, md, where, errors)
        return True
    if parts.netloc != "github.com":
        return False
    segments = [s for s in parts.path.split("/") if s]
    if len(segments) < 2 or segments[0] != ORG or segments[1].removesuffix(".git") not in REPOS:
        return False
    name = segments[1].removesuffix(".git")
    if len(segments) == 2:
        if local_repo(name) is None:
            skipped.add(name)
        elif parts.fragment and name != "contextplay-tutorials":
            check_main(name, local_repo(name), "README.md", parts.fragment, md, where, errors)
        return True
    if len(segments) < 4 or segments[2] not in ("blob", "tree"):
        return True
    ref = segments[3]
    repo = local_repo(name)
    if repo is None:
        skipped.add(name)
        return True
    if ref != "main":
        # Pinned links point at history that a shallow checkout may not hold.
        return True
    rel = "/".join(unquote(s) for s in segments[4:])
    check_main(name, repo, rel, parts.fragment or None, md, where, errors)
    return True


def check_file(md: Path, errors: list[str], external: dict[str, list[str]], skipped: set[str]) -> int:
    lines = md.read_text(encoding="utf-8").splitlines()
    count = 0
    for number, line in strip_code(lines):
        for url in targets(line):
            count += 1
            where = f"{md.relative_to(ROOT) if md.is_relative_to(ROOT) else md}:{number}"
            if url.startswith(("http://", "https://")):
                if not check_github(url, md, where, errors, skipped):
                    external.setdefault(url, []).append(where)
                continue
            if url.startswith(("mailto:", "tel:")):
                errors.append(f"{where}: contact links are not allowed: {url}")
                continue
            parts = urlsplit(url)
            if parts.scheme:
                external.setdefault(url, []).append(where)
                continue
            if not parts.path:
                if parts.fragment and parts.fragment.lower() not in anchors_of(md):
                    errors.append(f"{where}: no anchor #{parts.fragment} in this page")
                continue
            if parts.path.startswith("/"):
                errors.append(f"{where}: use a relative link, not {url}")
                continue
            target = (md.parent / unquote(parts.path)).resolve()
            check_target(target, parts.fragment or None, where, errors)
    return count


def collect(args: list[str]) -> list[Path]:
    if not args:
        files = [ROOT / name for name in TOP_FILES if (ROOT / name).exists()]
        for folder in PROGRAM_DIRS:
            files.extend(sorted((ROOT / folder).rglob("*.md")))
        return files
    files = []
    for arg in args:
        path = Path(arg).resolve()
        files.extend(sorted(path.rglob("*.md")) if path.is_dir() else [path])
    return files


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("paths", nargs="*")
    parser.add_argument("--list-external", action="store_true", help="print every external URL")
    parser.add_argument("--tutorials-ref", metavar="REF", help="check contextplay-tutorials blob/main links at this Git ref")
    opts = parser.parse_args()
    global TUTORIALS_REF
    TUTORIALS_REF = opts.tutorials_ref

    errors: list[str] = []
    external: dict[str, list[str]] = {}
    skipped: set[str] = set()
    files = collect(opts.paths)
    links = sum(check_file(md, errors, external, skipped) for md in files)

    for error in errors:
        print(f"FAIL {error}")
    if opts.list_external:
        for url, places in sorted(external.items()):
            print(f"EXTERNAL {url} ({len(places)}x, first {places[0]})")
    for name in sorted(skipped):
        print(f"SKIP github.com/{ORG}/{name} links (no local checkout)")
    print(
        f"check_links: {len(files)} files, {links} links, {len(external)} external URLs not fetched, "
        f"{len(errors)} broken"
    )
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
