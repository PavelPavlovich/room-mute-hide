#!/usr/bin/env python3
"""Compare upstream changes with this fork without applying upstream code."""
from __future__ import annotations

import os
import subprocess
from pathlib import Path

UPSTREAM = "upstream/main"
REPORT = Path("monitoring/upstream-report.md")


def git(*args: str, check: bool = True) -> str:
    result = subprocess.run(
        ["git", *args], text=True, stdout=subprocess.PIPE,
        stderr=subprocess.PIPE, check=False,
    )
    if check and result.returncode:
        raise RuntimeError(result.stderr.strip() or "git command failed")
    return result.stdout.strip()


def blob(revision: str, path: str) -> bytes | None:
    result = subprocess.run(
        ["git", "show", f"{revision}:{path}"],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
    )
    return result.stdout if result.returncode == 0 else None


def main() -> None:
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    base = git("merge-base", "HEAD", UPSTREAM)
    upstream_head = git("rev-parse", UPSTREAM)
    fork_head = git("rev-parse", "HEAD")
    commits = git("log", "--reverse", "--format=%h %ad %s", "--date=short", f"{base}..{UPSTREAM}")
    changed = git("diff", "--name-only", "--diff-filter=ACDMRT", f"{base}..{UPSTREAM}")
    paths = [p for p in changed.splitlines() if p.strip()]

    lines = [
        "# Upstream source review",
        "",
        f"- Upstream: https://github.com/vtitushyn/room-mute-hide",
        f"- Upstream HEAD: `{upstream_head}`",
        f"- Fork HEAD: `{fork_head}`",
        f"- Common base: `{base}`",
        "",
        "> This is a review report only. Upstream files are never copied or merged automatically.",
        "",
    ]
    if not commits:
        lines += ["No commits newer than the common base were found in upstream.", ""]
    else:
        lines += ["## New upstream commits", "", commits, "", "## Changed files and local comparison", ""]
        for path in paths:
            upstream_bytes = blob(UPSTREAM, path)
            local_path = Path(path)
            local_bytes = local_path.read_bytes() if local_path.is_file() else None
            if local_bytes is None and upstream_bytes is not None:
                status = "MISSING LOCALLY — review whether to add"
            elif upstream_bytes is None:
                status = "REMOVED UPSTREAM — review whether local copy is still needed"
            elif local_bytes == upstream_bytes:
                status = "IDENTICAL — already implemented exactly"
            else:
                status = "DIFFERENT — compare behavior and choose the better implementation"
            lines.append(f"- `{path}` — **{status}**")

        lines += ["", "## Focused diffs", ""]
        for path in paths:
            diff = subprocess.run(
                ["git", "diff", "--no-ext-diff", "--no-color", "--unified=3",
                 "HEAD", UPSTREAM, "--", path],
                text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
            ).stdout
            if diff:
                lines += [f"### `{path}`", "", "```diff", diff[:7000], "```", ""]
        if len("\n".join(lines)) > 45000:
            lines = lines[:]
            lines += ["", "_Report shortened to keep the review readable. Full changes are available in the upstream commit history._"]

    REPORT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    has_changes = "true" if commits else "false"
    output = os.environ.get("GITHUB_OUTPUT")
    if output:
        with open(output, "a", encoding="utf-8") as handle:
            handle.write(f"has_changes={has_changes}\n")
    print(f"Compared {len(paths)} changed paths; upstream commits present: {has_changes}")


if __name__ == "__main__":
    main()
