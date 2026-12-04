"""RELEASE-6, row 633 (R6-9): THE WAIT LINE BY A TOOL -- `tools/lam/seat.py head --place-wait`.

ADR-046's stop form is read by one reader, the stop evaluator (tools/lam/mission-goal-check.ps1,
Get-OperatorWaitDecision): line 1 of .mission-runtime/lam/STATUS.md, `OPERATOR WAIT gate <kind> <id> <state>`. Until
this mode no installed tool wrote that line; seat.py's two head modes refuse it. The mode ADDS A WRITER and changes no
reader: it places the line under the head writer's own law (one temporary file, one replace, `new == placed + old`
proved), by THE EVALUATOR's GRAMMAR, ONE DEFINITION -- read at each run from the evaluator beside seat.py, never
restated in it.

THE MEMBERS.
  PARITY, the evaluator's side: every line the mode places on falsify-operator-wait.ps1 W-1's shape (a goal declaring
    operator_wait_present, its other detector unmet, no gate, no record) is read by the real evaluator, run as the Stop
    hook runs it under Windows PowerShell 5.1, as AWAITING_OPERATOR and admitted -- each of the reader's six kinds
    minted, push settled, and an id at the reader's bound.
  PARITY, the writer's side: every head falsify-operator-wait.ps1 W-4 builds (read from that file by the PowerShell
    parser, never copied here) is refused by the mode, STATUS.md untouched.
  WHERE THE LINE MAY GO: a wait over a HANDOFF head, and a second wait over a standing wait line, are refused; a
    STATUS.md that opens with a UTF-16 or UTF-32 mark is refused by name and never rewritten; where STATUS.md is absent
    the existing writer's refusal governs and nothing is made.
  ONE DEFINITION: seat.py names no kind and no condition; a copy of seat.py beside a copy of the evaluator whose kinds
    and id bound are changed follows the copy; an evaluator absent, or one whose statement cannot be read once, refuses
    the wait by name.
  CONTROLS, green before the mode existed: --replace-handoff and --place-handoff still refuse a wait line.

HERMETIC: every mission root is a scratch folder under tmp_path; the evaluator is run in place over it (it reads the
root it is given and this repository's tools only) and seat.py is run by this interpreter. Every id is invented.
"""

import base64
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

_REPO = Path(__file__).resolve().parents[3]                        # the repository root
_LAM = _REPO / "tools" / "lam"
_SEAT = _LAM / "seat.py"
_EVALUATOR = _LAM / "mission-goal-check.ps1"
_FALSIFIER = _REPO / "tests" / "lam" / "falsify-operator-wait.ps1"
_STATUS_REL = Path(".mission-runtime") / "lam" / "STATUS.md"
_TEMP_NAME = "STATUS.md.seat.tmp"
_PRIOR = b"SEATED, the plain head a wait is placed above\n\nthe seat's edition body\n"
_W1_HEAD = "OPERATOR WAIT gate dispatch w1-r1 minted"           # W-1's head, as falsify-operator-wait.ps1 writes it
_KINDS = ("push", "amendment-material", "dispatch", "supersession", "completion-acceptance", "reclose")
_REFUSED_KINDS = ("halt-ruling", "witness-attested")


def _ps51():
    if os.name != "nt":
        pytest.skip("the stop evaluator runs under Windows PowerShell 5.1, which is Windows'")
    path = Path(os.environ.get("SystemRoot", r"C:\Windows")) / "System32" / "WindowsPowerShell" / "v1.0" / "powershell.exe"
    if not path.is_file():
        pytest.skip("no Windows PowerShell 5.1 at " + str(path))
    return str(path)


def _child_env():
    """This process's environment without a dispatch's identity (the worker guard would answer for the evaluator) and
    without PSModulePath (a 5.1 child builds its own, as the framework's default run gives it)."""
    drop = {"LAM_DISPATCH", "MISSION_DISPATCH_ID", "PSMODULEPATH"}
    return {key: value for key, value in os.environ.items() if key.upper() not in drop}


def _mission(base, tag, status=_PRIOR):
    """W-1's shape (falsify-operator-wait.ps1 New-Fx, Write-FxGoal -Wait): .mission/goals/G-W.yaml declaring
    operator_wait_present and a file_exists that is unmet, evidence/built.txt, no gate, no record; STATUS.md holding
    STATUS's bytes, or none where STATUS is None."""
    root = base / tag / "m"
    (root / ".mission" / "goals").mkdir(parents=True)
    (root / "evidence").mkdir()
    (root / "evidence" / "built.txt").write_bytes(b"built\n")
    (root / ".mission" / "goals" / "G-W.yaml").write_bytes(
        b"id: G-W\ndetectors:\n  - type: operator_wait_present\n  - type: file_exists\n    path: evidence/absent.txt\n")
    if status is not None:
        (root / _STATUS_REL).parent.mkdir(parents=True)
        (root / _STATUS_REL).write_bytes(status)
    return root


def _seat(root, line, *mode, seat=_SEAT):
    """One `seat.py head` over ROOT with LINE (bytes, or text written as UTF-8) as its line file: (exit, stdout)."""
    line_file = root.parent / "line.txt"
    line_file.write_bytes(line if isinstance(line, bytes) else line.encode("utf-8"))
    done = subprocess.run([sys.executable, str(seat), "head", "--root", str(root), "--line-file", str(line_file)] +
                          list(mode), capture_output=True, env=_child_env(), timeout=120)
    return done.returncode, done.stdout.decode("ascii", "replace") + done.stderr.decode("ascii", "replace")


def _evaluate(root, hook=True):
    """The real evaluator over ROOT's goal G-W: as the Stop hook runs it (a Stop payload on stdin, -AsStopHook), or by
    hand. (exit, verdict word, the hook's decision)."""
    verdict_file = root / ".mission" / "goals" / "G-W.verdict.yaml"
    if verdict_file.exists():
        verdict_file.unlink()
    args = [_ps51(), "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(_EVALUATOR), "-Goal", "G-W",
            "-MissionRoot", str(root)]
    if hook:
        args.append("-AsStopHook")
    payload = json.dumps({"session_id": "fx-seat-wait", "hook_event_name": "Stop"}).encode("ascii") if hook else b""
    done = subprocess.run(args, input=payload, capture_output=True, env=_child_env(), timeout=300)
    text = verdict_file.read_text(encoding="utf-8") if verdict_file.exists() else ""
    found = re.search(r"(?m)^verdict:[ \t]*(\S+)", text)
    decision = ""
    for line in done.stdout.decode("utf-8", "replace").splitlines():
        if '"decision"' in line:
            try:
                decision = json.loads(line.strip()).get("decision", "")
            except ValueError:
                pass
    return done.returncode, (found.group(1) if found else "(no verdict file)"), decision


def _refused(code, out, root, before, *words):
    """A refusal by name: exit 2, ONE REFUSED line holding WORDS, STATUS.md's bytes (or its absence) as BEFORE, and no
    temporary file left."""
    status = root / _STATUS_REL
    assert code == 2, out
    assert out.startswith("REFUSED: ") and out.count("REFUSED: ") == 1, out
    for word in words:
        assert word in out, (word, out)
    assert (status.read_bytes() if status.exists() else None) == before, out
    assert not (status.parent / _TEMP_NAME).exists(), out


def _w4_heads(tmp_path):
    """The heads W-4 builds, read from falsify-operator-wait.ps1 by the PowerShell parser: its one assignment to $heads
    that holds the unknown kind `permit`, evaluated there, each head handed back as base64 of its UTF-8."""
    script = tmp_path / "w4-heads.ps1"
    script.write_text(
        "$ErrorActionPreference = 'Stop'\n"
        "$t = $null; $e = $null\n"
        "$ast = [System.Management.Automation.Language.Parser]::ParseFile($args[0], [ref]$t, [ref]$e)\n"
        "$hits = @($ast.FindAll({ param($n) ($n -is [System.Management.Automation.Language.AssignmentStatementAst]) -and "
        "($n.Left.Extent.Text -ceq '$heads') -and $n.Right.Extent.Text.Contains('OPERATOR WAIT gate permit') }, $true))\n"
        "if ($hits.Count -ne 1) { throw ('W-4 heads: ' + $hits.Count + ' assignment(s)') }\n"
        "$heads = @(Invoke-Expression $hits[0].Right.Extent.Text)\n"
        "[Console]::Out.Write((@($heads | ForEach-Object { [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes([string]$_)) }) -join ' '))\n",
        encoding="ascii")
    done = subprocess.run([_ps51(), "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(script), str(_FALSIFIER)],
                          capture_output=True, env=_child_env(), timeout=120)
    assert done.returncode == 0, done.stderr.decode("ascii", "replace")
    return [base64.b64decode(item).decode("utf-8") for item in done.stdout.decode("ascii").split()]


# ---- PARITY, the evaluator's side --------------------------------------------------------------------------------

def test_the_w1_head_placed_by_the_mode_is_admitted_awaiting_operator(tmp_path):
    root = _mission(tmp_path, "w1")
    code, out = _seat(root, _W1_HEAD + "\nWAITING since {CLOCKMS}\n", "--place-wait")
    assert code == 0, out
    assert "LINE 1 PLACED IS AN OPERATOR WAIT line in the evaluator's grammar" in out, out
    assert "new == placed + old: True" in out, out
    now = (root / _STATUS_REL).read_bytes()
    head, beneath = now.split(b"\n", 1)
    assert head == _W1_HEAD.encode("ascii"), now
    assert beneath.endswith(_PRIOR), now                                          # every prior byte, beneath
    assert re.fullmatch(rb"WAITING since \d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z\n", beneath[:-len(_PRIOR)]), now
    assert not (root / _STATUS_REL).parent.joinpath(_TEMP_NAME).exists()
    code, verdict, decision = _evaluate(root, hook=True)
    assert (code, verdict, decision) == (0, "AWAITING_OPERATOR", "approve"), (code, verdict, decision)
    code, verdict, _ = _evaluate(root, hook=False)
    assert (code, verdict) == (7, "AWAITING_OPERATOR"), (code, verdict)


@pytest.mark.parametrize("line", [
    *["OPERATOR WAIT gate %s w1-%s minted" % (kind, kind[:4]) for kind in _KINDS],
    "OPERATOR WAIT gate push w1-push settled",
    "OPERATOR WAIT gate supersession w1-" + "x" * 197 + " minted",               # an id of 200 characters, the bound
])
def test_every_line_the_mode_places_on_the_w1_shape_reads_awaiting_operator(tmp_path, line):
    root = _mission(tmp_path, "w1s")
    code, out = _seat(root, line + "\n", "--place-wait")
    assert code == 0, out
    assert "new == placed + old: True" in out, out
    assert (root / _STATUS_REL).read_bytes() == line.encode("ascii") + b"\n" + _PRIOR
    code, verdict, decision = _evaluate(root, hook=True)
    assert (code, verdict, decision) == (0, "AWAITING_OPERATOR", "approve"), (line, code, verdict, decision)


# ---- PARITY, the writer's side -------------------------------------------------------------------------------------

def test_every_w4_head_is_refused_by_the_mode(tmp_path):
    heads = _w4_heads(tmp_path)
    assert len(heads) >= 17 and "OPERATOR WAIT gate permit w4-r1 minted" in heads, heads
    for number, head in enumerate(heads):
        root = _mission(tmp_path, "w4-%d" % number)
        code, out = _seat(root, head + "\n", "--place-wait")
        _refused(code, out, root, _PRIOR)


def test_the_refusals_name_the_evaluators_rule(tmp_path):
    for number, (head, words) in enumerate([
            ("OPERATOR WAIT gate halt-ruling HALT-W4 minted", ("halt-ruling", "not one a wait may name")),
            ("OPERATOR WAIT gate permit w4-r1 minted", ("permit", "not one of push, amendment-material")),
            ("OPERATOR WAIT gate dispatch w4-" + "x" * 198 + " minted", ("at most 200 characters",)),
            ("OPERATOR WAIT gate dispatch w4-r1 pushed", ("pushed", "none of minted, settled")),
            ("OPERATOR WAIT gate reclose w4-c1 settled", ("settled is a condition of push gates only",)),
            ("OPERATOR WAIT the operator recreates the container", ("is not in the form",)),
            ("SEATED, no wait at all", ("does not begin OPERATOR WAIT",))]):
        root = _mission(tmp_path, "rule-%d" % number)
        code, out = _seat(root, head + "\n", "--place-wait")
        _refused(code, out, root, _PRIOR, "by the evaluator's own grammar", *words)


# ---- WHERE THE LINE MAY GO ------------------------------------------------------------------------------------------

def test_a_wait_over_a_handoff_head_is_refused(tmp_path):
    prior = b"HANDOFF AT 40% " + b"a" * 64 + b"; " + b"b" * 64 + b" briefs/brief.md\n\nbody\n"
    root = _mission(tmp_path, "handoff", status=prior)
    code, out = _seat(root, _W1_HEAD + "\n", "--place-wait")
    _refused(code, out, root, prior, "line 1 of STATUS.md begins HANDOFF")


@pytest.mark.parametrize("standing", [_W1_HEAD, "OPERATOR WAIT the operator recreates the container"])
def test_a_second_wait_over_a_standing_wait_line_is_refused(tmp_path, standing):
    prior = standing.encode("ascii") + b"\n" + _PRIOR
    root = _mission(tmp_path, "second", status=prior)
    code, out = _seat(root, "OPERATOR WAIT gate push w5-p1 settled\n", "--place-wait")
    _refused(code, out, root, prior, "a wait line already", "a second wait is not placed over a standing one")


@pytest.mark.parametrize("mark,encoding", [
    (b"\xff\xfe", "utf-16-le"), (b"\xfe\xff", "utf-16-be"), (b"\xff\xfe\x00\x00", "utf-32-le"), (b"\x00\x00\xfe\xff", "utf-32-be")])
def test_a_status_with_a_wide_mark_is_refused_by_name_and_never_rewritten(tmp_path, mark, encoding):
    prior = mark + "SEATED\n\nbody\n".encode(encoding)
    root = _mission(tmp_path, "wide", status=prior)
    code, out = _seat(root, _W1_HEAD + "\n", "--place-wait")
    _refused(code, out, root, prior, "byte-order mark", "STATUS.md is not rewritten")


def test_where_status_is_absent_the_existing_writers_refusal_governs(tmp_path):
    root = _mission(tmp_path, "absent", status=None)
    code, out = _seat(root, _W1_HEAD + "\n", "--place-wait")
    _refused(code, out, root, None, "no STATUS.md at")
    assert not (root / ".mission-runtime").exists()


# ---- ONE DEFINITION ------------------------------------------------------------------------------------------------

def test_seat_py_names_no_kind_and_no_condition():
    text = _SEAT.read_text(encoding="utf-8")
    named = [word for word in _KINDS + _REFUSED_KINDS + ("minted", "settled") if re.search(r"\b" + re.escape(word) + r"\b", text)]
    assert named == [], named


def _copied_tools(tmp_path, edit=None, evaluator=True):
    lam = tmp_path / "copy" / "tools" / "lam"
    lam.mkdir(parents=True)
    shutil.copy2(_SEAT, lam / "seat.py")
    if evaluator:
        text = _EVALUATOR.read_bytes()
        for old, new in (edit or []):
            assert text.count(old) == 1, old
            text = text.replace(old, new)
        (lam / "mission-goal-check.ps1").write_bytes(text)
    return lam / "seat.py"


def test_the_grammar_is_the_evaluators_beside_the_tool(tmp_path):
    seat = _copied_tools(tmp_path, edit=[
        (b"'completion-acceptance', 'reclose')", b"'completion-acceptance')"),
        (b"$script:WaitIdMax = 200", b"$script:WaitIdMax = 12")])
    root = _mission(tmp_path, "one-def-reclose")
    code, out = _seat(root, "OPERATOR WAIT gate reclose w6-c1 minted\n", "--place-wait", seat=seat)
    _refused(code, out, root, _PRIOR, "reclose", "not one of push, amendment-material, dispatch, supersession, completion-acceptance --")
    root = _mission(tmp_path, "one-def-long")
    code, out = _seat(root, "OPERATOR WAIT gate dispatch abcdefghijklm minted\n", "--place-wait", seat=seat)
    _refused(code, out, root, _PRIOR, "at most 12 characters")
    root = _mission(tmp_path, "one-def-fits")
    code, out = _seat(root, "OPERATOR WAIT gate dispatch abcdefghijkl minted\n", "--place-wait", seat=seat)
    assert code == 0 and "new == placed + old: True" in out, out
    root = _mission(tmp_path, "one-def-repo")                  # the repository's own pair places what the copy refused
    code, out = _seat(root, "OPERATOR WAIT gate reclose w6-c1 minted\n", "--place-wait")
    assert code == 0 and "new == placed + old: True" in out, out


def test_an_evaluator_absent_or_unread_refuses_the_wait_by_name(tmp_path):
    root = _mission(tmp_path, "no-evaluator")
    code, out = _seat(root, _W1_HEAD + "\n", "--place-wait", seat=_copied_tools(tmp_path / "a", evaluator=False))
    _refused(code, out, root, _PRIOR, "no stop evaluator at", "holds none of its own")
    root = _mission(tmp_path, "unread")
    seat = _copied_tools(tmp_path / "b", edit=[(b"$script:WaitIdMax = 200", b"$script:WaitIdMax = $script:Unset")])
    code, out = _seat(root, _W1_HEAD + "\n", "--place-wait", seat=seat)
    _refused(code, out, root, _PRIOR, "could not be read from the stop evaluator", "its id bound ($script:WaitIdMax), found 0 time(s)")


# ---- CONTROLS: the two existing modes keep refusing a wait line ---------------------------------------------------

def test_replace_handoff_still_refuses_a_wait_line(tmp_path):
    prior = b"HANDOFF AT 40% " + b"a" * 64 + b"; " + b"b" * 64 + b" briefs/brief.md\n\nbody\n"
    root = _mission(tmp_path, "ctl-replace", status=prior)
    code, out = _seat(root, _W1_HEAD + "\n", "--replace-handoff")
    _refused(code, out, root, prior, "the new line 1 begins OPERATOR WAIT")


def test_place_handoff_still_refuses_a_wait_line(tmp_path):
    root = _mission(tmp_path, "ctl-place")
    code, out = _seat(root, _W1_HEAD + "\n", "--place-handoff")
    _refused(code, out, root, _PRIOR, "is not in the form \"HANDOFF AT")
