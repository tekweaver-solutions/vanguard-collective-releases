"""RELEASE-6 R6-6 (register row 649): THE RUNNER'S ADMISSION OF A VERIFY IS A FEED LINE.

When the LAM runner's ADR-022 gate admits a verify (PASS-DIB), it writes ONE line of kind verify_admitted. Its payload
names the verify it admitted by the identity the dashboard already joins an evaluator's reading to a verify_result by
(tools/ui/derive.py verify_reading: report_path and report_sha256 equal to the verify_result line's source_path and
sha256; against as the verify_result's against), and says word "PASS-DIB", exit_code, admits true, admitted (equal to
the verify's refused_by), by "runner-gate", dispatch_id. An unregistered checkout gets nothing; a write that fails never
changes the gate's decision.

The runner is driven for real through PASS-DIB: a prior anchors artifact to verify against, a dispatch that declares a
suite_command, and a verify seam that is verify's real emitted shape -- the report instrument-WP-2.ps1's R-11 prints
(three suite subjects ABSENT, each with verify's increment-boundary residual, gate REFUSE) -- with its verify_id, the
report written where verify writes it (.mission/evidence/<verify_id>/verify-report.yaml) and the verify_result line
appended through tools/lam/mission-telemetry.ps1 as tools/mission-verify.ps1 appends it.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _runner_fx as fx  # noqa: E402

SCHEMA = fx.REPO / "docs" / "framework" / "mission-event.schema.json"
VERIFY_ID = "verify-0123456789abcdef"
BOUNDARY = ("Suite EXECUTION is not implemented in increment 1; the tally has no derived side here and is reported "
            "ABSENT rather than assumed equal. This is an increment boundary, disclosed, not a scoped absence.")
REFUSED = ["ANCHOR/suite.passed", "ANCHOR/suite.failed", "ANCHOR/suite.skipped"]


def _report() -> str:
    arms = "".join(
        f"  - arm: ANCHOR\n    subject: suite.{s}\n    outcome: ABSENT\n    recorded: {n}\n    derived: ~\n"
        f"    residual: '{BOUNDARY}'\n" for s, n in (("passed", 1), ("failed", 0), ("skipped", 0)))
    return (f"verify_version: 1\nverify_id: {VERIFY_ID}\ndispatch_kind: build\narms:\n"
            "  - arm: ANCHOR\n    subject: suite.command\n    outcome: MATCHED\n    recorded: tests/suite-ok.ps1\n"
            "    derived: tests/suite-ok.ps1\n    residual: 'the canonical suite command from mission config'\n"
            + arms + "gate: REFUSE\nrefused_by:\n" + "".join(f"  - {r}\n" for r in REFUSED))


def _verify_seam(m: fx.Mission, feed: bool = True) -> Path:
    """verify's emitted shape, run where the runner runs verify (the mission root): the report written to the default
    evidence home and printed, the verify_result line appended as mission-verify.ps1 appends it, exit 1."""
    rep = fx.write(m.base / "verify-report.txt", _report())
    line = ""
    if feed:
        line = (
            f". '{fx.TELEMETRY}'\n"
            "$vAgainst = $against\n"
            "try { $vFull = [System.IO.Path]::GetFullPath($against); $vBase = [System.IO.Path]::GetFullPath($root).TrimEnd('\\', '/') + '\\'\n"
            "      if ($vFull.StartsWith($vBase, [System.StringComparison]::OrdinalIgnoreCase)) { $vAgainst = $vFull.Substring($vBase.Length) -replace '\\\\', '/' } } catch { }\n"
            "Invoke-MissionTelemetry -Root $root -Verb 'mission-verify' -Events @(@{ Kind = 'verify_result'; SourcePath = $out; "
            "Payload = [ordered]@{ verdict = 'REFUSE'; arms_run = @('ANCHOR'); against = $vAgainst; divergences = 0; "
            "refused_by = @(" + ", ".join(f"'{r}'" for r in REFUSED) + ") } })\n")
    return fx.write(m.base / "verify-dib.ps1", (
        "$against = $null\n"
        "for ($i = 0; $i -lt $args.Count; $i++) { if ($args[$i] -eq '--against') { $against = $args[$i + 1] } }\n"
        "$root = (Get-Location).Path\n"
        f"$text = [System.IO.File]::ReadAllText('{rep}')\n"
        f"$out = Join-Path $root '.mission\\evidence\\{VERIFY_ID}\\verify-report.yaml'\n"
        "$null = New-Item -ItemType Directory -Force -Path (Split-Path -Parent $out)\n"
        "[System.IO.File]::WriteAllText($out, $text, (New-Object System.Text.UTF8Encoding($false)))\n"
        + line +
        "Write-Output $text\nexit 1\n"))


def _pass_dib_mission(base: Path, registered: bool = True) -> fx.Mission:
    """A mission ready for PASS-DIB: a committed suite script, a dispatch that declares it, a prior anchors artifact."""
    m = fx.Mission(base, registered=registered, dispatches=())
    fx.write(m.root / "tests" / "suite-ok.ps1", "Write-Output 'SUITE-OK'\nexit 0\n")
    fx.git(m.root, "add", "-A")
    fx.git(m.root, "commit", "-q", "-m", "fixture suite")
    head = fx.git(m.root, "rev-parse", "HEAD").strip()
    fx.write(m.root / ".mission" / "dispatches" / "D-T1.yaml", fx.dispatch_text("D-T1") + "suite_command: tests\\suite-ok.ps1\n")
    fx.write(m.root / ".mission" / "dispatches" / "D-DIB.anchors.yaml",
             f"dispatch_id: D-DIB\nhead_sha: {head}\nworktree_tip_sha: {head}\ncapture_gaps_count: 0\n")
    return m


@pytest.fixture
def base():
    b = fx.scratch()
    yield b
    fx.remove(b)


def _said(r) -> str:
    return (r.stdout + r.stderr)[-4000:]


def test_r6_6_a_pass_dib_admission_writes_one_verify_admitted_line_joined_by_identity(base):
    m = _pass_dib_mission(base)
    r = m.dispatch("D-T1", verify=_verify_seam(m))
    said = _said(r)
    assert "PASS-DIB. Admitted:" in said, said
    assert r.returncode == 0, said
    vr = m.kind("verify_result")
    assert len(vr) == 1, [e["kind"] for e in m.feed()]
    va = m.kind("verify_admitted")
    assert len(va) == 1, f"verify_admitted lines after a PASS-DIB admission: {len(va)} -- kinds on the feed: {[e['kind'] for e in m.feed()]}"
    p, v = va[0]["payload"], vr[0]
    # the identity the dashboard joins by (derive.py verify_reading)
    assert p["report_path"] is not None and p["report_path"].replace("\\", "/").lower() == v["source_path"].replace("\\", "/").lower(), (p, v["source_path"])
    assert p["report_sha256"] == v["sha256"], (p, v["sha256"])
    assert p["against"] == v["payload"]["against"], (p, v["payload"])
    assert p["word"] == "PASS-DIB" and p["admits"] is True and p["by"] == "runner-gate" and p["dispatch_id"] == "D-T1", p
    assert p["exit_code"] == 1, p
    assert sorted(p["admitted"]) == sorted(v["payload"]["refused_by"]) == sorted(REFUSED), (p, v["payload"])
    assert set(p) >= {"report_path", "report_sha256", "against", "word", "exit_code", "admits", "admitted", "by", "dispatch_id"}, p
    assert va[0]["source_path"] == ".mission/dispatches/D-T1.yaml", va[0]
    assert not any("verify_admitted" in ln for ln in (r.stdout + r.stderr).splitlines()), said
    # the line is a valid mission-event, of a kind the dashboard's validator knows
    sys.path.insert(0, str(fx.REPO / "tools"))
    from ui.schema import Validator  # noqa: E402
    val = Validator.from_file(str(SCHEMA))
    assert "verify_admitted" in val.known_kinds()
    assert val.first_error(va[0]) is None, val.first_error(va[0])


def test_r6_6_b_the_join_is_by_identity_never_by_position(base):
    """The line names the run it admitted by that run's report and sha256: exactly one verify_result on the feed answers
    to that identity, so a reader pairs the two by it, wherever either lands on the feed."""
    m = _pass_dib_mission(base)
    r = m.dispatch("D-T1", verify=_verify_seam(m))
    assert r.returncode == 0, _said(r)
    va = m.kind("verify_admitted")
    assert len(va) == 1, [e["kind"] for e in m.feed()]
    vr = m.kind("verify_result")
    named = [v for v in vr if v["sha256"] == va[0]["payload"]["report_sha256"]
             and v["source_path"].lower() == va[0]["payload"]["report_path"].replace("\\", "/").lower()]
    assert len(named) == 1


def test_r6_6_c_unregistered_checkout_gets_nothing(base):
    m = _pass_dib_mission(base, registered=False)
    r = m.dispatch("D-T1", verify=_verify_seam(m, feed=False))
    said = _said(r)
    assert r.returncode == 0 and "PASS-DIB. Admitted:" in said, said
    assert not m.feed_path.exists()


def test_r6_6_d_a_failed_write_never_changes_the_gate_decision(base):
    m = _pass_dib_mission(base)
    # the host registry's host-id made unusable: the emitter refuses every append, the checkout is still a stream (its
    # registry row stands), so the admission goes ahead and the line that could not be written is the runner's to say.
    (m.vhome / "host-id").write_bytes(b"not-a-uuid\n")
    r = m.dispatch("D-T1", verify=_verify_seam(m, feed=False))
    said = r.stdout + r.stderr
    assert r.returncode == 0 and "PASS-DIB. Admitted:" in said, said[-4000:]
    assert (m.worktree("D-T1") / "worker-created.txt").is_file(), said[-4000:]
    assert m.kind("verify_admitted") == []
    told = [ln for ln in said.splitlines() if "verify_admitted" in ln]
    assert len(told) == 1 and "could not be written" in told[0], told


def test_r6_6_e_no_admission_no_line(base):
    """A plain PASS against a prior (no admission) writes no verify_admitted line."""
    m = _pass_dib_mission(base)
    r = m.dispatch("D-T1")
    assert r.returncode == 0, _said(r)
    assert m.kind("verify_admitted") == []
