#!/usr/bin/env python3
"""
vault_check.py - check an Obsidian vault for index drift and broken links.

What it checks, report only, it never edits the vault:
  1. Every folder (skipping hidden folders like .obsidian) has an INDEX.md.
  2. Each INDEX.md mentions every immediate child file and folder by name,
     so a file added, deleted, or renamed without an index update shows up.
  3. Wikilinks [[Note]], [[Note|alias]], embeds ![[file.png]], and relative
     markdown links [text](path) point at something that exists.
  4. Bare wikilinks like [[Note]] that match more than one note. Repeated
     names alone (SKILL.md, FINDINGS.md) are fine when links use full paths.

Links inside HTML comments and code are ignored, Obsidian does not render them.

Usage:
  python3 vault_check.py [VAULT_PATH] [--json]

VAULT_PATH defaults to ~/Obsidian_Vault. Exit code 0 means clean, 1 means
problems were found, 2 means the vault path does not exist.
"""

import json
import re
import sys
from pathlib import Path

SKIP_DIRS = {".obsidian", ".trash", ".git", "node_modules"}
WIKILINK = re.compile(r"!?\[\[([^\]|#]+)(?:#[^\]|]*)?(?:\|[^\]]*)?\]\]")
MDLINK = re.compile(r"!?\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
NOT_RENDERED = re.compile(
    r"<!--.*?-->|^(`{3,}|~{3,})[^\n]*\n.*?^\1[`~]*[ \t]*$|(?<!`)(`+)(?!`)[^\n]*?(?<!`)\2(?!`)",
    re.DOTALL | re.MULTILINE)


def usage() -> None:
    print(__doc__.strip())


def visible_dirs(root: Path):
    for path in sorted(root.rglob("*")):
        if path.is_dir() and not any(part in SKIP_DIRS or part.startswith(".")
                                     for part in path.relative_to(root).parts):
            yield path


def main(argv) -> int:
    args = [a for a in argv if a != "--json"]
    as_json = "--json" in argv
    if args and args[0] in ("-h", "--help"):
        usage()
        return 0
    root = Path(args[0]).expanduser() if args else Path("~/Obsidian_Vault").expanduser()
    if not root.is_dir():
        print(f"vault not found: {root}", file=sys.stderr)
        return 2

    problems = []

    # Index of every file by vault relative path and by bare name.
    all_files = [p for p in root.rglob("*")
                 if p.is_file() and not any(part in SKIP_DIRS or part.startswith(".")
                                            for part in p.relative_to(root).parts)]
    by_rel = {str(p.relative_to(root)).lower() for p in all_files}
    by_name = {}
    for p in all_files:
        by_name.setdefault(p.name.lower(), []).append(p)
        by_name.setdefault(p.stem.lower(), []).append(p)

    # 1 and 2: INDEX.md presence and coverage.
    for folder in [root, *visible_dirs(root)]:
        index = folder / "INDEX.md"
        rel_folder = "." if folder == root else str(folder.relative_to(root))
        if not index.is_file():
            problems.append(f"missing INDEX.md in {rel_folder}/")
            continue
        text = index.read_text(encoding="utf-8", errors="replace")
        for child in sorted(folder.iterdir()):
            if child.name.startswith(".") or child.name == "INDEX.md":
                continue
            if child.name not in text and child.stem not in text:
                problems.append(
                    f"{rel_folder}/INDEX.md does not mention {child.name}")

    # 3 and 4: broken links and ambiguous bare links.
    for note in [p for p in all_files if p.suffix.lower() == ".md"]:
        text = NOT_RENDERED.sub("", note.read_text(encoding="utf-8", errors="replace"))
        rel_note = str(note.relative_to(root))
        for target in WIKILINK.findall(text):
            target = target.strip()
            if not target:
                continue
            candidates = [target.lower(), target.lower() + ".md"]
            if "/" in target:
                # A link with folders must match the end of a real path.
                found = any(("/" + rel).endswith("/" + c.lstrip("/"))
                            for rel in by_rel for c in candidates)
            else:
                found = target.lower() in by_name or Path(target).stem.lower() in by_name
            if not found:
                problems.append(f"broken wikilink [[{target}]] in {rel_note}")
            elif "/" not in target and not any(c in by_rel for c in candidates):
                matches = [p for p in by_name.get(target.lower(), [])
                           if p.suffix.lower() == ".md"]
                if len(matches) > 1:
                    rel = ", ".join(str(p.relative_to(root)) for p in matches)
                    problems.append(
                        f"ambiguous wikilink [[{target}]] in {rel_note}: {rel}")
        for target in MDLINK.findall(text):
            if "://" in target or target.startswith(("#", "mailto:")):
                continue
            target = target.split("#")[0]
            if target and not (note.parent / target).exists() \
                    and not (root / target).exists():
                problems.append(f"broken markdown link ({target}) in {rel_note}")

    if as_json:
        print(json.dumps({"vault": str(root), "problems": problems}, indent=2))
    elif problems:
        print(f"{len(problems)} problem(s) in {root}:")
        for problem in problems:
            print(f"  - {problem}")
    else:
        print(f"clean: indexes complete, no broken links in {root}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
