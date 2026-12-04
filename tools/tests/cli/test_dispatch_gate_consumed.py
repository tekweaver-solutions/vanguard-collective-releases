"""RELEASE-6 R6-1 and R6-2 (register row 651): a dispatch gate the runner consumes at spawn is shown consumed on the feed.

R6-1. When tools/lam/mission-dispatch.ps1 stamps a dispatch gate at spawn (Invoke-LamDispatchGateStamp,
tools/lam/lam-dispatch-gate.ps1), exactly ONE ``gate_consumed`` line reaches the feed of a registered checkout: its
gate_id the minted one (the gate file's base name, ``dispatch-<id>``, as Write-MissionGateEvent derives it at the mint),
its kind ``dispatch``, its consumed_at the stamp written onto the gate. A later spawn over the same consumed gate writes
none. An unregistered checkout gets no line and its spawn is unchanged. A line that cannot be written leaves the spawn
standing and is said in one runner line. On v1.3.3 the stamp is followed by a console line only: 0 lines.

R6-2. One structural member records, per gate kind of mission-gate.ps1's ValidateSet, whether its consume path writes
``gate_consumed``. Read from the code, not run: push, amendment-material and reclose are consumed by the console's
settle (and push also by the in-session hook) and each writes the line; dispatch is consumed by the runner at spawn and
writes it after R6-1; halt-ruling, witness-attested, supersession and completion-acceptance have no consume path (the
settle refuses them), and none is added. The halt-ruling gate's null consumed_at is its designed state.
"""

from __future__ import annotations

import re
import sys
import shutil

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


def _gate_field(path, key):
    m = re.search(r"(?m)^" + re.escape(key) + r":[ \t]*([^\r\n]*?)[ \t]*\r?$", path.read_text(encoding="utf-8"))
    return m.group(1) if m else None


def test_r6_1_a_registered_checkout_gets_one_gate_consumed_line_at_the_first_spawn_and_none_at_a_later_one(base) -> None:
    m = fx.Mission(base, registered=True, dispatches=("D-T1", "D-T2"))
    gate = m.mint_dispatch_gate("DG1", ("D-T1", "D-T2"))
    assert _gate_field(gate, "consumed_at") == "null"
    before = len(m.kind("gate_consumed"))

    r1 = m.dispatch("D-T1", "-DispatchGate", "DG1")
    said1 = r1.stdout + r1.stderr
    assert "CONSUMED by this spawn" in said1, said1[-3000:]
    assert (m.worktree("D-T1") / "worker-created.txt").is_file(), said1[-3000:]
    stamp = _gate_field(gate, "consumed_at")
    assert stamp and stamp != "null"

    lines = m.kind("gate_consumed")[before:]
    assert len(lines) == 1, f"gate_consumed lines after the first spawn: {len(lines)}\n" + said1[-3000:]
    p = lines[0]["payload"]
    assert p["gate_id"] == "dispatch-DG1" == gate.stem
    assert p["kind"] == "dispatch"
    assert p["consumed_at"] == stamp
    assert lines[0]["source_path"] == ".mission/gates/dispatch-DG1.yaml"
    assert not [x for x in said1.splitlines() if "gate_consumed" in x], said1[-3000:]

    r2 = m.dispatch("D-T2", "-DispatchGate", "DG1")
    said2 = r2.stdout + r2.stderr
    assert "this spawn recorded" in said2, said2[-3000:]
    assert (m.worktree("D-T2") / "worker-created.txt").is_file(), said2[-3000:]
    assert len(m.kind("gate_consumed")[before:]) == 1, said2[-3000:]


def test_r6_1_an_unregistered_checkout_gets_no_line_and_its_spawn_is_unchanged(base) -> None:
    m = fx.Mission(base, registered=False, dispatches=("D-T1",))
    gate = m.mint_dispatch_gate("DG1", ("D-T1",))
    r = m.dispatch("D-T1", "-DispatchGate", "DG1")
    said = r.stdout + r.stderr
    assert "CONSUMED by this spawn" in said, said[-3000:]
    assert (m.worktree("D-T1") / "worker-created.txt").is_file()
    assert _gate_field(gate, "consumed_at") not in (None, "null")
    assert not m.feed_path.exists()
    assert "gate_consumed" not in said


@pytest.mark.parametrize("push_line", ["", "push_id: null\n", "push_id: dispatch-DG1  # the id\n"])
def test_r6_1_the_read_back_takes_the_gate_id_as_the_sealed_writer_does(base, push_line) -> None:
    """The runner looks for its line by the gate_id the sealed writer gives it: the gate's push_id where it records one
    (a trailing comment is no part of it), else the file name. A gate whose push_id line is absent or null is written under
    its file name, and the runner, finding that line, says nothing (validator round 3)."""
    m = fx.Mission(base, registered=True, dispatches=("D-T1",))
    gate = m.mint_dispatch_gate("DG1", ("D-T1",))
    text = gate.read_text(encoding="utf-8")
    assert re.search(r"(?m)^push_id:", text), text
    gate.write_bytes(re.sub(r"(?m)^push_id:[^\n]*\n", push_line, text, count=1).encode("utf-8"))
    r = m.dispatch("D-T1", "-DispatchGate", "DG1")
    said = r.stdout + r.stderr
    assert "CONSUMED by this spawn" in said, said[-3000:]
    lines = m.kind("gate_consumed")
    assert [x["payload"]["gate_id"] for x in lines] == ["dispatch-DG1"], lines
    assert not [ln for ln in said.splitlines() if "gate_consumed" in ln], said[-3000:]


def test_r6_1_a_line_that_cannot_be_written_leaves_the_spawn_standing_and_is_said_in_one_line(base) -> None:
    m = fx.Mission(base, registered=True, dispatches=("D-T1",))
    gate = m.mint_dispatch_gate("DG1", ("D-T1",))
    # the host registry's host-id made unusable: the emitter refuses every append (no usable host-id), the checkout is
    # still a stream (its registry row stands), so the failed line is the runner's to say.
    (m.vhome / "host-id").write_bytes(b"not-a-uuid\n")
    r = m.dispatch("D-T1", "-DispatchGate", "DG1")
    said = r.stdout + r.stderr
    assert "CONSUMED by this spawn" in said, said[-3000:]
    assert (m.worktree("D-T1") / "worker-created.txt").is_file(), said[-3000:]
    assert _gate_field(gate, "consumed_at") not in (None, "null")
    told = [x for x in said.splitlines() if "gate_consumed" in x]
    assert len(told) == 1, said[-3000:]
    assert "spawn stands" in told[0]
    assert m.kind("gate_consumed") == []


# ---------------------------------------------------------------------------------------------------------------------
# R6-2 -- per gate kind, read from the code: whether its consume path writes gate_consumed
# ---------------------------------------------------------------------------------------------------------------------
LAM = fx.REPO / "tools" / "lam"
GATE = (LAM / "mission-gate.ps1").read_text(encoding="utf-8")
DGLIB = (LAM / "lam-dispatch-gate.ps1").read_text(encoding="utf-8")
RUNNER = fx.RUNNER.read_text(encoding="utf-8")
POST = (fx.REPO / "tools" / "evidence-hooks-next" / "hooks" / "evidence-post-tool-use.ps1").read_text(encoding="utf-8")

# kind -> the consume path that writes gate_consumed, or None where the kind has no consume path (by design)
KINDS = {
    "push": "the console's settle (mission-gate.ps1, push branch) and the in-session PostToolUse hook",
    "amendment-material": "the console's settle (mission-gate.ps1, governance branch)",
    "reclose": "the console's settle (mission-gate.ps1, governance branch)",
    "dispatch": "the runner at spawn (mission-dispatch.ps1, after Invoke-LamDispatchGateStamp)",
    "halt-ruling": None,
    "witness-attested": None,
    "supersession": None,
    "completion-acceptance": None,
}
COMPOSE = re.compile(r"-Kind '?gate_consumed'?|Kind = 'gate_consumed'")


def _validate_set_kinds() -> list:
    m = re.search(r"\[ValidateSet\(([^)]*'halt-ruling'[^)]*)\)\]", GATE)
    assert m, "mission-gate.ps1 carries no ValidateSet naming the gate kinds"
    return re.findall(r"'([a-z-]+)'", m.group(1))


def test_r6_2_every_gate_kind_is_recorded() -> None:
    assert sorted(_validate_set_kinds()) == sorted(KINDS)


def test_r6_2_settle_consumes_push_amendment_material_and_reclose_only() -> None:
    assert re.search(r"\(\$kindCanon -cne 'push'\) -and \(\$kindCanon -cne 'amendment-material'\) -and \(\$kindCanon -cne 'reclose'\)", GATE)
    sites = [m.start() for m in re.finditer(r"Send-LamGateTelemetry -Kind 'gate_consumed' -GatePath \$p", GATE)]
    assert len(sites) == 2, sites                                                 # the push branch, the governance branch
    assert GATE.rfind("post-push witness by console", 0, sites[0]) > GATE.rfind("'settle'", 0, sites[0])
    assert GATE.rfind("AMENDMENT-MATERIAL AND RECLOSE", 0, sites[1]) > sites[0]
    assert re.search(r"(?s)if \(\$r\.consumed\) \{.{0,600}?gate_consumed", POST)   # push, the in-session hook


def test_r6_2_dispatch_consumed_at_spawn_writes_gate_consumed() -> None:
    assert "Invoke-LamDispatchGateStamp -MissionRoot" in RUNNER
    assert re.search(r"Kind = 'gate_consumed'; GatePath", RUNNER), "the runner composes no gate_consumed line"
    assert re.search(r"(?s)Invoke-LamDispatchGateStamp -MissionRoot.{0,4000}?Send-LamGateConsumedLine", RUNNER), \
        "the runner's dispatch-gate stamp is followed by no gate_consumed line"
    assert not COMPOSE.search(DGLIB)                                              # the stamp library writes no feed line


@pytest.mark.parametrize("kind", ["halt-ruling", "witness-attested", "supersession", "completion-acceptance"])
def test_r6_2_a_kind_without_a_consume_path_gets_none_and_none_is_added(kind) -> None:
    assert KINDS[kind] is None and kind in _validate_set_kinds()
    # every gate_consumed composer in tools/lam is one of the consume paths above (the settle's two branches; the
    # runner's one, which the dispatch row reads), so no path composes the line for this kind
    sites = {}
    for f in sorted(LAM.rglob("*.ps1")):
        n = len(COMPOSE.findall(f.read_text(encoding="utf-8", errors="replace")))
        if n:
            sites[f.name] = n
    assert sites.get("mission-gate.ps1") == 2 and sites.get("mission-dispatch.ps1", 0) <= 1, sites
    assert set(sites) <= {"mission-gate.ps1", "mission-dispatch.ps1"}, sites
