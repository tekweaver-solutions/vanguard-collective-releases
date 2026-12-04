"""A mission the LAM runner (tools/lam/mission-dispatch.ps1) dispatches into, for the RELEASE-6 runner members.

The runner is driven for real, in a Windows PowerShell 5.1 child, with seams for the verify, the login probe and the
worker (as tools/tests/cli/test_auth_mode.py drives it): no test reaches a real CLI. The mission root is a git
repository with one commit, the shipped pre-push decider installed by the guard library (the runner refuses a root
without it), and -- when ``registered`` -- a row in a per-test host registry (VANGUARD_HOME), written by
tools/lam/mission-telemetry.ps1's Register-MissionCheckout, the function `mission init` calls: that makes the root a
telemetry stream whose feed is <root>/.mission-runtime/telemetry/events.jsonl. Unregistered, the same root is no
stream and nothing reaches any feed.

Every scratch folder is made under the system's temporary folder with a short name (the runner's worktree home and
evidence paths lengthen it) and removed by the caller's fixture; nothing is written into the repository.
"""

from __future__ import annotations

import base64
import hashlib
import json
import os
import re
import shutil
import stat
import subprocess
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
RUNNER = REPO / "tools" / "lam" / "mission-dispatch.ps1"
GATE_TOOL = REPO / "tools" / "lam" / "mission-gate.ps1"
TELEMETRY = REPO / "tools" / "lam" / "mission-telemetry.ps1"
GUARD_LIB = REPO / "tools" / "evidence-hooks-next" / "hooks" / "lib" / "evidence-common.ps1"
DECIDER = REPO / "tools" / "evidence-hooks-next" / "hooks" / "evidence-pre-push.ps1"
POWERSHELL = shutil.which("powershell")

MISSION_ID = "mission-r6-fx"
CREDENTIALS = (
    "VANGUARD_AUTH_MODE", "ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "CLAUDE_CODE_OAUTH_TOKEN",
    "CLAUDE_CODE_USE_BEDROCK", "CLAUDE_CODE_USE_VERTEX", "CLAUDE_CODE_USE_FOUNDRY",
)

# A full LAM handoff in the shape tools/lam/smoke-mission/dot-mission/dispatches/D-1b.handoff.yaml carries (twelve
# fields), the shape instrument-WP-2.ps1's R5x worker stub writes.
HANDOFF = (
    "id: handoff-r6\nfrom_worker: w-r6\ndispatch_id: {dispatch}\nfeature_id: F-001\nspec_version: 1\n"
    "completed_assertions: [A-001]\nunfinished: []\ncommits: []\ncommands_run: []\nissues_observed: []\n"
    "procedure_adherence: confirmed\nterminated_reason: completed\n"
)


def dispatch_text(did: str) -> str:
    return (
        f"id: {did}\nmission_id: {MISSION_ID}\nworker_id: w-r6\nkind: mainline\nfeature_id: F-001\n"
        "assertion_targets: [A-001]\nspec_version: 1\nworktree_id: wt-r6\nmodel_class: coding-strong\n"
        f'goal_condition: "the {did} fixture dispatch"\n'
    )


def env(vhome: Path | None = None, **values: str) -> dict:
    """A child's environment: this one, every credential and session variable removed, VANGUARD_HOME set."""
    drop = set(CREDENTIALS) | {"CLAUDE_PROJECT_DIR", "MISSION_DISPATCH_ID", "VANGUARD_HOME", "PSMODULEPATH"}
    e = {k: v for k, v in os.environ.items() if k.upper() not in drop}
    if vhome is not None:
        e["VANGUARD_HOME"] = str(vhome)
    e.update(values)
    return e


def ps(script: Path, child_env: dict, *args: str, timeout: int = 300) -> subprocess.CompletedProcess:
    return subprocess.run(
        [POWERSHELL, "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(script), *args],
        capture_output=True, text=True, encoding="utf-8", errors="replace", env=child_env, timeout=timeout,
    )


def git(cwd: Path, *args: str) -> str:
    r = subprocess.run(["git", "-C", str(cwd), *args], check=True, capture_output=True, text=True)
    return r.stdout


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def scratch() -> Path:
    return Path(tempfile.mkdtemp(prefix="r6", dir=tempfile.gettempdir()))


def remove(base: Path) -> None:
    def onerror(func, p, _exc):
        os.chmod(p, stat.S_IWRITE)
        func(p)
    shutil.rmtree(base, onerror=onerror)


def write(path: Path, text: str) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(text.encode("utf-8"))
    return path


class Mission:
    """One mission root under ``base``: ``root`` (the repository), ``vhome`` (its host registry), ``seams``."""

    def __init__(self, base: Path, registered: bool = True, dispatches: tuple = ("D-T1",), worker_body: str = ""):
        self.base = base
        self.root = base / "m"
        self.vhome = base / "h"
        self.vhome.mkdir()
        write(self.root / ".mission" / "mission.yaml", f"id: {MISSION_ID}\nstate: executing\n")
        write(self.root / "src" / "seed.txt", "seed\n")
        write(self.root / ".gitignore", ".mission-runtime/\n")
        git(base, "init", "-q", str(self.root))
        for k, v in (("user.name", "r6-fixture"), ("user.email", "r6-fixture@localhost"), ("core.autocrlf", "false"),
                     ("core.longpaths", "true")):
            git(self.root, "config", k, v)
        git(self.root, "add", "-A")
        git(self.root, "commit", "-q", "-m", "fixture seed")
        self.seed = git(self.root, "rev-parse", "HEAD").strip()
        installer = write(base / "install-decider.ps1", (
            "param([string]$Library, [string]$Decider, [string]$Hook)\n$ErrorActionPreference = 'Stop'\n. $Library\n"
            "[System.IO.File]::WriteAllText($Hook, (Get-EvidencePrePushWrapperText -DeciderPath $Decider), "
            "(New-Object System.Text.UTF8Encoding($false)))\nexit 0\n"))
        r = ps(installer, env(), "-Library", str(GUARD_LIB), "-Decider", str(DECIDER),
               "-Hook", str(self.root / ".git" / "hooks" / "pre-push"))
        assert r.returncode == 0, r.stdout + r.stderr
        for did in dispatches:
            write(self.root / ".mission" / "dispatches" / f"{did}.yaml", dispatch_text(did))
        if registered:
            reg = write(base / "register.ps1", (
                "param([string]$Telemetry, [string]$Root)\n$ErrorActionPreference = 'Stop'\n. $Telemetry\n"
                "$null = Register-MissionCheckout -Root $Root\nexit 0\n"))
            r = ps(reg, env(self.vhome), "-Telemetry", str(TELEMETRY), "-Root", str(self.root))
            assert r.returncode == 0, r.stdout + r.stderr
            assert self.feed_dir.is_dir()
        self.seams = {
            "verify": write(base / "verify-seam.ps1", "Write-Output 'gate: PASS'\nexit 0\n"),
            "probe": write(base / "probe-seam.ps1", "Write-Output 'OK'\nexit 0\n"),
            "worker": self.worker_seam("worker-seam.ps1", worker_body),
        }

    def worker_seam(self, name: str, body: str = "", handoff_in_worktree: bool = False) -> Path:
        """A worker stub: marks its tree, runs ``body`` (PowerShell, in the tree), then writes a valid handoff at the
        shared path LAM_HANDOFF -- or, with ``handoff_in_worktree``, at the same relative path inside its own tree,
        where the runner places it (row 116)."""
        target = ("(Join-Path $root ('.mission\\dispatches\\' + $env:LAM_DISPATCH + '.handoff.yaml'))"
                  if handoff_in_worktree else "$env:LAM_HANDOFF")
        return write(self.base / name, (
            "$root = $env:LAM_WORKTREE\n"
            "[System.IO.File]::WriteAllText((Join-Path $root 'worker-created.txt'), 'created by the worker stub')\n"
            + body +
            f"$hp = {target}\n"
            "$null = New-Item -ItemType Directory -Force -Path (Split-Path -Parent $hp)\n"
            "[System.IO.File]::WriteAllText($hp, (\"" + HANDOFF.replace("\n", "`n").replace(
                "{dispatch}", "\" + $env:LAM_DISPATCH + \"") + "\"))\nexit 0\n"))

    @property
    def feed_dir(self) -> Path:
        return self.root / ".mission-runtime" / "telemetry"

    @property
    def feed_path(self) -> Path:
        return self.feed_dir / "events.jsonl"

    def feed(self) -> list:
        if not self.feed_path.is_file():
            return []
        return [json.loads(x) for x in self.feed_path.read_text(encoding="utf-8").splitlines() if x.strip()]

    def kind(self, kind: str) -> list:
        return [e for e in self.feed() if e.get("kind") == kind]

    def dispatch(self, did: str, *extra: str, worker: Path | None = None, verify: Path | None = None) -> subprocess.CompletedProcess:
        args = ["-MissionRoot", str(self.root), "-Dispatch", did, "-AllowIdReuse",
                "-VerifyCommand", str(verify or self.seams["verify"]),
                "-LoginProbeCommand", str(self.seams["probe"]),
                "-WorkerCommand", str(worker or self.seams["worker"]), *extra]
        return ps(RUNNER, env(self.vhome), *args, timeout=500)

    def worktree(self, did: str) -> Path | None:
        """The dispatch's own tree, read from the runner's anchors (worktree_path), else None."""
        an = self.root / ".mission" / "dispatches" / f"{did}.anchors.yaml"
        if not an.is_file():
            return None
        m = re.search(r"(?m)^worktree_path:\s*'?(.*?)'?\s*$", an.read_text(encoding="utf-8"))
        return Path(m.group(1)) if m else None

    def mint_dispatch_gate(self, gate_id: str, round_ids: tuple, minutes: int = 120) -> Path:
        """A dispatch gate written from the bytes `mission-gate.ps1 approve -Kind dispatch -ComposeOnly` composes (the
        mint's own bytes; the tool writes nothing), binding a round manifest that names ``round_ids`` in spawn_order
        with each artifact's sha256 -- the shape instrument-WP-2.ps1's New-DGGate and Write-DGManifest build."""
        rel = f".mission/dispatches/{gate_id}.manifest.yaml"
        rows = "".join(
            f"- path: .mission/dispatches/{d}.yaml\n  sha256: {sha256(self.root / '.mission' / 'dispatches' / f'{d}.yaml')}\n"
            for d in round_ids)
        order = "".join(f"- {d}\n" for d in round_ids)
        write(self.root / rel, f"id: {gate_id}\nkind: validator-manifest\nround: R-{gate_id}\nspawn_order:\n{order}artifacts:\n{rows}")
        r = ps(GATE_TOOL, env(self.vhome), "approve", "-Kind", "dispatch", "-Id", gate_id, "-Binds", rel.replace("/", "\\"),
               "-MissionRoot", str(self.root), "-ExpiresMinutes", str(minutes), "-ComposeOnly")
        said = r.stdout + r.stderr
        ws = re.findall(r"(?m)^LAMCOMPOSE write (\S+) (\d+) (\S+)\s*$", said)
        assert r.returncode == 0 and len(ws) == 1, said[-2000:]
        name = base64.b64decode(ws[0][0]).decode("utf-8")
        path = self.root / ".mission" / "gates" / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(base64.b64decode(ws[0][2]))
        return path
