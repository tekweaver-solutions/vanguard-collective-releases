"""RELEASE-6 R6-4 (register row 641, detect): a worker's commit that carries an attribution line is a named finding.

Row 641: nothing in the installed machinery prevented or detected an attribution trailer on a dispatched worker's commit
-- no tool read a worker's commit message between its `git commit` and the seat's integration, and a trailered commit
passed the runner ("handoff valid", exit 0).

After the worker exits, tools/lam/mission-dispatch.ps1 reads the WHOLE message of every commit the worker made (the
commits in its tree from the tip the tree stood at before the spawn to the tree's tip). A commit carrying an attribution
line -- a line beginning ``Co-Authored-By:`` in any letter case, or a line naming ``noreply@anthropic.com`` or
"Generated with [Claude Code]" -- is a named finding, WORKER-COMMIT-ATTRIBUTION: the handoff is not placed, the run ends
non-zero (the R-3 rejection, exit 3), and the commits stay exactly as made. The control: the same stub committing
without such a line ends "handoff valid", exit 0, before the cure and after it.

The worker is the stub seam of tools/tests/cli/_runner_fx.py; its commits are made by the stub itself in its tree, from
a message file. The lines below are synthetic and name no real commit.
"""

from __future__ import annotations

import shutil
import subprocess
import sys

import pytest

import _runner_fx as fx

pytestmark = pytest.mark.skipif(
    sys.platform != "win32" or fx.POWERSHELL is None or shutil.which("git") is None,
    reason="the LAM toolchain runs under Windows PowerShell 5.1, with git",
)


@pytest.fixture
def base():
    b = fx.scratch()
    yield b
    fx.remove(b)


def _commit_body(*messages: str) -> str:
    """PowerShell for the stub: one empty commit per message, each from a message file written byte for byte."""
    out = ""
    for i, msg in enumerate(messages):
        lit = msg.replace("'", "''")
        out += (
            f"$mf = Join-Path $env:TEMP ('r6-msg-' + $PID + '-{i}.txt')\n"
            f"[System.IO.File]::WriteAllText($mf, '{lit}', (New-Object System.Text.UTF8Encoding($false)))\n"
            "& git -C $root commit -q --allow-empty -F $mf\n"
            "Remove-Item -LiteralPath $mf -Force\n"
        )
    return out


def _messages(tree, base_sha: str) -> dict:
    shas = subprocess.run(["git", "-C", str(tree), "rev-list", "--reverse", f"{base_sha}..HEAD"],
                          check=True, capture_output=True, text=True).stdout.split()
    return {s: subprocess.run(["git", "-C", str(tree), "cat-file", "commit", s], check=True, capture_output=True).stdout
            for s in shas}


PLAIN = "w: change\n\nThe work, described.\n"
ATTRIBUTED = {
    "co-authored-by, the trailer form": "w: change\n\nThe work.\n\nCo-Authored-By: Example Model <noreply@anthropic.com>\n",
    "co-authored-by, any letter case": "w: change\n\nThe work.\n\nco-authored-by: Someone Else <someone@example.invalid>\n",
    "a line naming the no-reply address": "w: change\n\nThe work.\n\nReviewed-by: noreply@anthropic.com\n",
    "a line naming the generated-with mark": "w: change\n\nThe work.\n\nGenerated with [Claude Code](https://claude.com/claude-code)\n",
}


def _run(base, *messages, handoff_in_worktree=False):
    m = fx.Mission(base, registered=False, dispatches=("D-T1",))
    seam = m.worker_seam("worker-commits.ps1", _commit_body(*messages), handoff_in_worktree=handoff_in_worktree)
    r = m.dispatch("D-T1", worker=seam)
    tree = m.worktree("D-T1")
    assert tree is not None and (tree / "worker-created.txt").is_file(), (r.stdout + r.stderr)[-3000:]
    return m, r, tree


def test_r6_4_control_a_worker_commit_without_an_attribution_line_ends_handoff_valid(base) -> None:
    m, r, tree = _run(base, PLAIN)
    said = r.stdout + r.stderr
    assert r.returncode == 0, said[-3000:]
    assert "handoff valid" in said
    assert "WORKER-COMMIT-ATTRIBUTION" not in said
    assert list(_messages(tree, m.seed).values()) and all(b"Co-Authored-By" not in v for v in _messages(tree, m.seed).values())


@pytest.mark.parametrize("form", sorted(ATTRIBUTED))
def test_r6_4_a_worker_commit_with_an_attribution_line_is_a_named_finding_and_stays_as_made(base, form) -> None:
    msg = ATTRIBUTED[form]
    m, r, tree = _run(base, msg)
    said = r.stdout + r.stderr
    before = _messages(tree, m.seed)
    assert r.returncode != 0, f"exit {r.returncode}: " + said[-3000:]
    assert "handoff valid" not in said, said[-3000:]
    assert "WORKER-COMMIT-ATTRIBUTION" in said, said[-3000:]
    (sha, raw), = before.items()
    assert sha[:12] in said
    # the commit stays exactly as made: its message bytes are the stub's, and the tree's tip is that commit
    assert raw.split(b"\n\n", 1)[1] == msg.encode("utf-8")
    assert subprocess.run(["git", "-C", str(tree), "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip() == sha
    rejected = (m.root / ".mission" / "dispatches" / "D-T1.handoff.yaml").read_text(encoding="utf-8")
    assert rejected.startswith("status: rejected") and "WORKER-COMMIT-ATTRIBUTION" in rejected


def test_r6_4_every_commit_the_worker_made_is_read_not_only_the_tip(base) -> None:
    m, r, tree = _run(base, ATTRIBUTED["co-authored-by, the trailer form"], PLAIN)
    said = r.stdout + r.stderr
    shas = list(_messages(tree, m.seed))
    assert len(shas) == 2
    assert r.returncode != 0 and "WORKER-COMMIT-ATTRIBUTION" in said, said[-3000:]
    assert shas[0][:12] in said and shas[1][:12] not in said


def test_r6_4_a_line_that_only_mentions_the_words_mid_line_is_no_finding(base) -> None:
    m, r, tree = _run(base, "w: change\n\nThe rule says a Co-Authored-By: line is never written.\n")
    said = r.stdout + r.stderr
    assert r.returncode == 0 and "handoff valid" in said, said[-3000:]


def test_r6_4_a_worktree_handoff_is_not_placed_when_a_commit_carries_an_attribution_line(base) -> None:
    m, r, tree = _run(base, ATTRIBUTED["co-authored-by, the trailer form"], handoff_in_worktree=True)
    said = r.stdout + r.stderr
    assert r.returncode != 0 and "WORKER-COMMIT-ATTRIBUTION" in said, said[-3000:]
    assert "the runner PLACED it" not in said, said[-3000:]
    assert (tree / ".mission" / "dispatches" / "D-T1.handoff.yaml").is_file()   # the worker's bytes stay where it wrote them
    shared = (m.root / ".mission" / "dispatches" / "D-T1.handoff.yaml").read_text(encoding="utf-8")
    assert shared.startswith("status: rejected")


def test_r6_4_control_a_worktree_handoff_is_placed_when_no_commit_carries_one(base) -> None:
    m, r, tree = _run(base, PLAIN, handoff_in_worktree=True)
    said = r.stdout + r.stderr
    assert r.returncode == 0 and "handoff valid" in said and "the runner PLACED it" in said, said[-3000:]
