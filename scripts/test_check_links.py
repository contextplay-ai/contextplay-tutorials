#!/usr/bin/env python3
"""Check which copy of a repository check_links.py reads, using throwaway Git repositories."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

SCRIPT = Path(__file__).resolve().with_name("check_links.py")
BLOB = "https://github.com/contextplay-ai/{}/blob/main/{}"


def git(repo: Path, *args: str) -> None:
    subprocess.run(["git", "-C", str(repo), "-c", "user.name=t", "-c", "user.email=t", "-c", "commit.gpgsign=false",
                    *args], check=True, capture_output=True)


def main() -> None:
    with TemporaryDirectory() as folder:
        root = Path(folder).resolve()
        docs, tutorials = root / "contextplay-docs", root / "contextplay-tutorials"
        for repo in (docs, tutorials):
            repo.mkdir()
            git(repo, "init", "-q")
            (repo / "old.md").write_text("# Old\n")
            git(repo, "add", ".")
            git(repo, "commit", "-qm", "main")
            git(repo, "update-ref", "refs/remotes/origin/main", "HEAD")
            (repo / "new.md").write_text("# New\n")
            (repo / "old.md").write_text("# Old\n\n## Added\n")
        (tutorials / "scripts").mkdir()
        shutil.copy(SCRIPT, tutorials / "scripts")

        def check(page: Path, repo: str, target: str) -> tuple[int, str]:
            page.write_text(f"[link]({BLOB.format(repo, target)})\n")
            env = {k: v for k, v in os.environ.items() if not k.startswith("CONTEXTPLAY_")}
            done = subprocess.run([sys.executable, "-B", str(tutorials / "scripts/check_links.py"), str(page)],
                                  env=env, capture_output=True, text=True)
            return done.returncode, done.stdout + done.stderr

        ours, theirs = tutorials / "page.md", docs / "page.md"
        assert check(ours, docs.name, "old.md#old")[0] == 0
        for target in ("new.md", "old.md#added"):
            code, out = check(ours, docs.name, target)
            assert code == 1 and "at origin/main" in out, (target, out)
            assert check(theirs, tutorials.name, target)[0] == 1, target
            assert check(ours, tutorials.name, target)[0] == 0, target
        git(docs, "update-ref", "-d", "refs/remotes/origin/main")
        code, out = check(ours, docs.name, "new.md")
        assert code == 0 and "WARN no origin/main ref" in out, out
    print("check_links reads origin/main for other repositories")


if __name__ == "__main__":
    main()
