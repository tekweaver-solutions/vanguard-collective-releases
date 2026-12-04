"""RELEASE-6 R6-3a (register row 638, amendment 1 article A5): a worker can check its own handoff before it exits.

One standalone entry, tools/lam/handoff-check.ps1, beside the runner's other handoff tool (handoff-strict-parse.py),
applies the runner's own definition -- Get-HandoffProblems in tools/lam/mission-dispatch.ps1, with the functions it
calls, lifted by the parser exactly as the runner holds them (Get-MissionLiftedModule, tools/lam/mission-telemetry.ps1)
-- to one handoff file. It exits 1 and prints the runner's own problem lines (the "  - <problem>" lines the runner
prints under "handoff REJECTED"), which name the field and the allowed words; it exits 0 on a valid file; it writes
nothing. ONE definition: the parity members drive the real runner over each file of a corpus and hold the entry's
verdict and lines equal to the runner's.

RED on v1.3.3 (and on this tree before the entry): the gap the contract names -- over a copy of the smoke mission's
D-1b.handoff.yaml with procedure_adherence "followed", the only standalone check (handoff-strict-parse.py) prints its
OK line -- and these members, which call an entry that does not exist.

Where the subject is absent: an installed project carries the entry where it carries the runner (tools/lam); the
entry needs no registry, no feed and no mission state, and reads only the file it is given.
"""

from __future__ import annotations

import fnmatch
import json
import re
import shutil
import subprocess
import sys

import pytest

import _runner_fx as fx

pytestmark = pytest.mark.skipif(
    sys.platform != "win32" or fx.POWERSHELL is None or shutil.which("git") is None,
    reason="the LAM toolchain runs under Windows PowerShell 5.1, with git",
)

ENTRY = fx.REPO / "tools" / "lam" / "handoff-check.ps1"
STRICT = fx.REPO / "tools" / "lam" / "handoff-strict-parse.py"
D1B = fx.REPO / "tools" / "lam" / "smoke-mission" / "dot-mission" / "dispatches" / "D-1b.handoff.yaml"
WORKER_SETTINGS = fx.REPO / "tools" / "lam" / "settings" / "worker.json"
# the command a dispatch's author gives its worker (docs: the line the guide names), run from the project's root
WORKER_COMMAND = "powershell -NoProfile -ExecutionPolicy Bypass -File tools/lam/handoff-check.ps1 .mission/dispatches/{id}.handoff.yaml"
FOLLOWED = "  - field procedure_adherence has value 'followed', outside the closed enum (confirmed|deviated)"


@pytest.fixture
def base():
    b = fx.scratch()
    yield b
    fx.remove(b)


def check(path) -> subprocess.CompletedProcess:
    return fx.ps(ENTRY, fx.env(), str(path), timeout=120)


def problem_lines(text: str) -> list:
    return [ln.rstrip() for ln in text.splitlines() if ln.startswith("  - ")]


def d1b() -> str:
    return D1B.read_bytes().decode("utf-8")


def test_r6_3a_the_entry_exists_beside_the_runners_handoff_tool() -> None:
    assert ENTRY.is_file(), f"no standalone handoff check at {ENTRY}"
    assert ENTRY.parent == STRICT.parent == fx.RUNNER.parent


def test_r6_3a_the_gap_the_strict_parse_alone_passes_followed(base) -> None:
    """The RED evidence the contract names, kept as a standing fact: the parse tool has no opinion on the schema."""
    copy = fx.write(base / "D-1b.handoff.yaml", d1b().replace("procedure_adherence: confirmed", "procedure_adherence: followed"))
    py = shutil.which("python")
    if py is None:
        pytest.skip("no python on PATH")
    r = subprocess.run([py, str(STRICT), str(copy)], capture_output=True, text=True)
    if r.stdout.startswith("ROW155-PARSE-UNAVAILABLE"):
        pytest.skip("no PyYAML for the python on PATH: " + r.stdout.strip())
    assert r.returncode == 0 and r.stdout.strip() == "ROW155-PARSE-OK", r.stdout


def test_r6_3a_the_entry_rejects_followed_with_the_runners_message(base) -> None:
    copy = fx.write(base / "D-1b.handoff.yaml", d1b().replace("procedure_adherence: confirmed", "procedure_adherence: followed"))
    before = copy.read_bytes()
    r = check(copy)
    said = r.stdout + r.stderr
    assert r.returncode == 1, said
    assert problem_lines(said) == [FOLLOWED], said
    assert "REJECTED" in said
    assert copy.read_bytes() == before                                   # the entry writes nothing


def test_r6_3a_the_entry_accepts_the_unchanged_file() -> None:
    before = D1B.read_bytes()
    r = check(D1B)
    said = r.stdout + r.stderr
    assert r.returncode == 0, said
    assert problem_lines(said) == [], said
    assert "handoff valid" in said
    assert D1B.read_bytes() == before


def test_r6_3a_a_file_that_is_not_there_is_no_verdict(base) -> None:
    r = check(base / "absent.handoff.yaml")
    assert r.returncode == 2, r.stdout + r.stderr
    assert problem_lines(r.stdout + r.stderr) == []


def test_r6_3a_one_definition_the_entry_restates_no_rule() -> None:
    """The entry lifts Get-HandoffProblems from the runner by name; no field, enum word or rule is written in it."""
    text = ENTRY.read_text(encoding="utf-8")
    code = "\n".join(ln for ln in text.splitlines() if not ln.lstrip().startswith("#"))
    code = re.sub(r"(?s)<#.*?#>", "", code)
    assert re.search(r"Get-MissionLiftedModule\s+-Path\s+\(Join-Path \$PSScriptRoot 'mission-dispatch\.ps1'\)\s+-Roots\s+@\('Get-HandoffProblems'\)", code), code
    for word in ("procedure_adherence", "terminated_reason", "confirmed", "deviated", "runner_anchors", "requiredFields",
                 "ROW155", "Read-FlatYaml", "Test-HandoffStrictYaml"):
        assert word not in code, f"the entry restates part of the runner's rule: {word}"
    # the one runner value the entry sets in the lifted module, because a lift has no $PSScriptRoot: the probe beside
    # the runner. The runner's own assignment is pinned here so a moved probe refuses this member.
    runner = fx.RUNNER.read_text(encoding="utf-8")
    assert "$script:StrictYamlProbeScript = Join-Path $PSScriptRoot 'handoff-strict-parse.py'" in runner
    assert "Join-Path $PSScriptRoot 'handoff-strict-parse.py'" in code


def test_r6_3a_it_runs_under_the_permissions_worker_json_already_grants() -> None:
    """No deny rule of the worker template matches the command a worker runs, and no rule was added for it; the sealed
    guard's worker-plane rule admits the command over the worker's OWN handoff and refuses it over a peer's."""
    perms = json.loads(WORKER_SETTINGS.read_text(encoding="utf-8"))["permissions"]
    cmd = WORKER_COMMAND.format(id="D-1b")
    for rule in perms["deny"]:
        m = re.fullmatch(r"(Bash|PowerShell)\((.*)\)", rule)
        if m:
            assert not fnmatch.fnmatchcase(cmd, m.group(2)), (rule, cmd)
    assert not [r for r in perms.get("allow", []) if "handoff-check" in r]
    probe = (
        "param([string]$Lib, [string]$Cmd, [string]$Own, [string]$Peer)\n$ErrorActionPreference = 'Stop'\n. $Lib\n"
        "Write-Output ('own=' + [bool](Test-EvidenceWorkerPlanePath -Path $Cmd -DispatchId $Own))\n"
        "Write-Output ('peer=' + [bool](Test-EvidenceWorkerPlanePath -Path $Cmd -DispatchId $Peer))\nexit 0\n")
    b = fx.scratch()
    try:
        script = fx.write(b / "plane.ps1", probe)
        r = fx.ps(script, fx.env(), "-Lib", str(fx.GUARD_LIB), "-Cmd", cmd, "-Own", "D-1b", "-Peer", "D-2", timeout=120)
    finally:
        fx.remove(b)
    said = r.stdout + r.stderr
    assert r.returncode == 0, said
    assert "own=False" in said, said                                    # not refused: the worker's own handoff
    assert "peer=True" in said, said                                    # control: another dispatch's handoff is


# ---------------------------------------------------------------------------------------------------------------------
# R6-3b (amendment 1 A5) -- how a worker learns of it: the dispatch's AUTHOR writes the line into the dispatch. The
# shipped guide says so, in two sentences at most, where it tells an author what a dispatch carries (section 3, the
# dispatches entry). The runner adds nothing to a worker's prompt, and the practice mission's dispatches are not edited.
# ---------------------------------------------------------------------------------------------------------------------
GUIDE = fx.REPO / "docs" / "framework" / "vanguard-collective-user-guide.md"


def _dispatches_entry(text: str) -> str:
    m = re.search(r"(?ms)^- `dispatches\\` -- one immutable artifact per worker dispatch:.*?(?=^- `)", text)
    assert m, "the guide's section 3 has no dispatches entry"
    return m.group(0)


def test_r6_3b_the_guide_tells_the_author_to_give_the_worker_the_check() -> None:
    entry = _dispatches_entry(GUIDE.read_text(encoding="utf-8"))
    flat = " ".join(entry.split())
    assert WORKER_COMMAND.format(id="<id>") in flat, flat
    added = flat.split("supersession marker beside it.", 1)[1].strip()
    assert added and len(re.findall(r"[.!?](?:\s|$)", added)) <= 2, added       # two sentences at most


def test_r6_3b_the_runner_adds_nothing_and_the_practice_dispatches_are_not_edited() -> None:
    assert "handoff-check" not in fx.RUNNER.read_text(encoding="utf-8")
    r = subprocess.run(["git", "-C", str(fx.REPO), "diff", "--name-only", "v1.3.3", "--", "tools/lam/smoke-mission"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        pytest.skip("no v1.3.3 tag in this checkout: " + r.stderr.strip())
    assert r.stdout.strip() == "", r.stdout


# ---------------------------------------------------------------------------------------------------------------------
# PARITY -- the runner and the entry cannot disagree: the real runner is driven over each file, and the entry's verdict
# and problem lines are held equal to the runner's.
# ---------------------------------------------------------------------------------------------------------------------
def _corpus() -> dict:
    t = d1b()
    return {
        "unchanged": t,
        "followed": t.replace("procedure_adherence: confirmed", "procedure_adherence: followed"),
        "terminated-other": t.replace("terminated_reason: completed", "terminated_reason: done"),
        "missing-field": re.sub(r"(?m)^commits:.*\n", "", t),
        "deviated-no-notes": t.replace("procedure_adherence: confirmed", "procedure_adherence: deviated"),
        "deviated-with-notes": t.replace("procedure_adherence: confirmed", "procedure_adherence: deviated\ndeviation_notes: one step taken out of order"),
        "unfinished-completed": t.replace("unfinished: []", "unfinished: [A-3]"),
        "runner-anchors": t + "runner_anchors: x\n",
        "strict-refused": t.replace("terminated_reason: completed", "terminated_reason: completed\nnote: RED at the base: the sample check"),
        "crlf": t.replace("\n", "\r\n"),
        "empty": "",
    }


@pytest.mark.parametrize("case", sorted(_corpus()))
def test_r6_3a_parity_the_runner_and_the_entry_give_one_answer(base, case) -> None:
    text = _corpus()[case]
    m = fx.Mission(base, registered=False, dispatches=("D-1b",))
    hand = fx.write(base / "case.handoff.yaml", text) if text else (base / "case.handoff.yaml")
    if not text:
        hand.write_bytes(b"")
    seam = fx.write(base / "case-worker.ps1", (
        "param()\n$root = $env:LAM_WORKTREE\n"
        "[System.IO.File]::WriteAllText((Join-Path $root 'worker-created.txt'), 'created by the worker stub')\n"
        "$hp = $env:LAM_HANDOFF\n$null = New-Item -ItemType Directory -Force -Path (Split-Path -Parent $hp)\n"
        f"[System.IO.File]::WriteAllBytes($hp, [System.IO.File]::ReadAllBytes('{hand}'))\nexit 0\n"))
    run = m.dispatch("D-1b", worker=seam)
    rsaid = run.stdout + run.stderr
    assert run.returncode in (0, 3), rsaid[-3000:]
    ent = check(hand)
    esaid = ent.stdout + ent.stderr
    if run.returncode == 0:
        assert "handoff valid" in rsaid, rsaid[-3000:]
        assert ent.returncode == 0, (case, esaid, rsaid[-3000:])
        assert problem_lines(esaid) == []
    else:
        tail = rsaid[rsaid.index("handoff REJECTED for D-1b"):]
        assert ent.returncode == 1, (case, esaid, rsaid[-3000:])
        assert problem_lines(esaid) == problem_lines(tail), (case, esaid, tail)
