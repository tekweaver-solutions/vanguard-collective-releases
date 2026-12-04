#Requires -Version 5.1
<#
.SYNOPSIS
  LAM-ACCEPT WP-7 instrument -- "ui": the mission-event telemetry feed (UI-1 S1, falsifiers U-1..U-16; UI-1 S2-AM1, U-17),
  the service (UI-1 S2, V-1..V-15; S2-AM1, V-16..V-20) and the dashboard (UI-1 S3, L-1..L-16).

.DESCRIPTION
  THE EXIT CODE IS THE CONTRACT: 0 = every member passed, non-zero = the failure count.

  WHAT IT MEASURES. The UI-1 S0 contract's sixteen falsifiers (s1-falsifiers.md, ruled 2026-11-01)
  against expanded-schemas SS14 "Mission Event" and ADR-045: the schema file, the emitter in the
  next-generation hooks' library, the hook and verb emitters, the snapshot writer, host_id and the host
  registry, the ignore rule. E below is a fixture's .mission-runtime/telemetry/events.jsonl, and "one
  line" means exactly one new line that validates against docs/framework/mission-event.schema.json.

  THE FIXTURE (contract ruling (a)). Everything lives under ONE per-run root %TEMP%\w7<8 hex>, kept short
  because a deep fixture has failed on "Filename too long":
    s\   a smoke mission built by tools\lam\build-smoke-mission.ps1, then given the framework files its
         verbs run (copied byte for byte to the paths the installer gives them, and committed), then
         registered by Register-MissionCheckout -- the function mission init calls. VANGUARD_HOME = h\.
    f\   a fresh checkout made by `mission.ps1 init` under its own home h2\, for the members that are
         about minting and registering (U-13, U-14, U-15) and for spec-accept / spec-bump, which a smoke
         mission's spec layout cannot take (its current.txt names spec-v1.yaml, not v001).
    w\   a linked worktree of s\ (U-10).
    x\   a fresh checkout made by `mission init` under h2\ for the verbs whose cores are Python or git -- the LOM
         dispatch entry (tools\mission-dispatch.ps1), the validator result writer (transcribe-validator-results),
         the commit-ledger composer (commit_ledger.py) -- and for the push settle's tip_observed, which is
         driven end to end: a push gate, the real pre-push decider installed as git's hook, a real `git push` to
         a bare origin under the per-run root, then PostToolUse settling it.
  The hooks are driven from THIS checkout's tools\evidence-hooks-next\hooks with CLAUDE_PROJECT_DIR set to
  the fixture, exactly as the smoke builder drives them; the verbs run from the fixture's own copies.

  WHAT THIS INSTRUMENT CANNOT DRIVE, STATED. mission-gate.ps1's mint (approve/reapprove) and settle are
  admitted only through lam-console.ps1 in an operator's own interactive terminal: its NOT-INTERACTIVE and
  HARNESS-SESSION conditions fire in any agent session by design, and this instrument does not defeat a
  human touchpoint to measure a log line. So for gate_minted, gate_consumed and halt_resolved U-4 drives the
  shared emit functions those verbs call (Write-MissionGateEvent / Write-MissionHaltEvent) over fixture
  gate artifacts and READS the verbs' code for the call after each write; gate_expired IS driven end to
  end, through `mission-gate.ps1 list`, which needs no operator. revoke is admitted the same way, so U-5 writes
  revoke's own stamp onto a halt-ruling gate, runs revoke's own Send-LamGateTelemetry -Snapshot -- lifted out of
  mission-gate.ps1 by the PowerShell parser, its text unchanged but for $PSScriptRoot -- and READS revoke's code for
  that call after its write. The LAM runner's close (a handoff landing beside <id>.yaml) is measured the same way:
  its own Send-LamDispatchSnapshot, lifted from tools\lam\mission-dispatch.ps1, and the runner read for its calls.
  The LOM dispatch entry's Python core spawns a real worker, so x\ carries a STUB core (dispatch_entry.py) that
  writes the committed brief the real runner writes before its spawn, then -- standing in for the worker's run --
  waits to SEE its dispatch_opened in the feed while it still runs (validator round 1: a substitute that returned
  at once hid exactly that interval), and prints the DispatchResult the real core prints; the entry under test --
  tools\mission-dispatch.ps1, the emitter -- is the fixture's copy of the real one.

  THE AMENDMENT, U-17 and V-16..V-20 (UI-1 S2-AM1, s2-amendment-1.md, ruled 2026-11-03): U-17 beside U-16 reads the
  snapshot writer's milestones map over this fixture; V-16..V-20 beside V-15 are pytest members like V-2..V-14, over
  the dated fixture feeds l.jsonl and d.jsonl (series.yaml) as well as the S2 ones.

  THE SERVICE, V-1..V-15 (UI-1 S2, s2-falsifiers.md, ruled 2026-11-03): `vanguard ui` in tools\ui, read through
  its pytest suite tools\ui\tests\test_vNN.py -- one file per member, run ONCE for the wanted members by
  tools\ui\.venv's interpreter, each test starting the service on an ephemeral 127.0.0.1 port over its own per-test
  home under %TEMP% and stopping it after. A V-member's verdict is WP-7's own: its file ran at least one test and
  every test passed, the fixture feeds tests\lam\fixtures\ui\*.jsonl validated line by line against the schema here
  (F3; the four V-4 plants in p.jsonl lines 9..12 must each be a rejection), and the member's own reading where it
  has one (V-1 the shim, V-15 the pattern scan). The V-members need none of the fixture below: when -Only names V-
  members alone, the fixture is not built. -HardPatternFile names the HARD-class pattern file (one literal per
  line); this host's computer name, user name, profile path and host-id are read against tools\ui as well. Where
  tools\ui\tests is not in the checkout -- an installed framework: the release ships tools\ui without its tests (UI-1
  S4 P-2) -- every V-member SKIPS BY NAME; the skip is counted, never passed. Likewise, where mission.ps1 or VERSION is
  not in the checkout (the release tree keeps them; an installed framework has neither), F-0's fresh init checkouts f\
  and x\ cannot be made: F-0 and U-4, U-5, U-10, U-13, U-14, U-15 and U-16 SKIP BY NAME, and the members that read only
  the smoke mission are measured.

  THE DASHBOARD, L-1..L-16 (UI-1 S3, s3-falsifiers.md, ruled 2026-11-03): ui\ (Vite + React + TypeScript), read through
  `npm ci --offline` and `npm run build` (twice from clean for L-1), its Playwright smoke ui\tests\lNN.spec.ts -- one
  file per browser member, run ONCE for the wanted members, each file over its own fixture home (the three registries
  of tests\lam\fixtures\ui) and its own `vanguard ui` serving ui\dist -- `npm run screenshots` twice (L-16), and this
  instrument's own readings: tests\lam\wp7-ui-audit.mjs (routes, no-ratio, the one tile, colours; parsed with the
  TypeScript the lockfile pins) and the scans of L-1, L-2, L-10, L-15. An L-member that needs Node or the Playwright
  browser SKIPS BY NAME on a host without them; the skip is counted, never passed. L-15 reads -HardPatternFile too.

  THE 1.1.0 DASHBOARD PATCH, U-18..U-30 (RELEASE-4 S1, group P: s1-falsifiers.md and its amendment 1, ruled 2026-11-05),
  one member per falsifier, each title naming its F-id and register row: U-18 F-P1a, U-19 F-P1b, U-20 F-P1c, U-21 F-P2a,
  U-22 F-P2b, U-23 F-P3, U-24 F-P4, U-25 F-P5a, U-26 F-P5b, U-27 F-P6, U-28 F-P7a, U-29 F-P7b, U-30 F-P7c. They read the
  real-feed fixture tests\lam\fixtures\real-feed (F-P0: two feeds of a real 1.1.0 upgrade, neutralised; never edited to
  make a member pass) through tests\lam\wp7-real-feed.py, the dashboard through ui\tests\uNN.spec.ts (skipped by name as
  the L-members are), and U-18, U-21 and U-25 the fixture above; the rest need none of it.

  UI-2 S1 (1.2.0 -> 1.3.0, group A; the S1 contract of UI-2 S0, sections B and C): U-31 (B-1) the shape of the
  real-feed fixture's 1.2.0 slice rec-q-1.2.0.events.jsonl, U-32 (B-2) its HARD scan by the release gate's patterns
  (-HardPatternFile; a named skip without it), U-33 (A-1, register row 500) the defect's shape over it, U-34 (A-2) the
  stop rule over composed feeds and the schema's subagent_stop, U-35 (A-4) the dashboard (the API through the reader,
  the browser through ui\tests\u35.spec.ts) -- each with its planted copy in the run's own folder, fixture-free like
  U-19..U-30. U-21 (F-P2a) is amended by A-2: SubagentStop appends subagent_stop, never session_stop, and the parent's
  Stop with a running background task writes neither session_stop nor dispatch_finalized (the live harness's shape,
  read at A-3). U-36 (A-6, register row 526) compares the project's host registry row's framework_version with its
  framework.lock (a named skip in a checkout with no lock or no row), its comparator held to a fixture trio first.
  U-37 (A-10, register row 512) reads the gate console's preview face (tools\lam\lam-console.ps1 in library mode):
  one line stating created_at is composed at preview and the feed's gate_minted ts may trail it.

  UI-2 S2 (1.2.0 -> 1.3.0, group B; the S2 contract B-1..B-11, register rows 501, 498): U-39 (B-1) the feature ->
  assertion roll-up, U-40 (B-2) its API shape, U-42 (B-4) the validator rounds, U-44 (B-6) the HALT card, U-46 (B-8)
  elapsed per milestone, U-48 (B-10) the verify card's divergences, U-49 (B-11) the per-mission Stats face -- read by
  tests\lam\wp7-group-b.py, which derives every figure from the fixture itself; the browser halves U-41 (B-3), U-43
  (B-5), U-45 (B-7), U-47 (B-9), U-48, U-49 are ui\tests\uNN.spec.ts, each with a planted face (a scratch build of
  ui\src with one literal broken) that must fail it. The fixture of B-1, B-4, B-8 and B-11 is the smoke mission
  (LAM_SMOKE_ROOT when it names one, else built here by tools\lam\build-smoke-mission.ps1) replayed into a feed by
  tests\lam\wp7-smoke-feed.ps1 -- the snapshot writer over each commit; B-6's and B-10's are hand-composed
  (tests\lam\fixtures\ui\h6.jsonl, v10.jsonl, v10-clean.jsonl).

  -Only runs the fixture and the named members (planted-breakage passes use it); a member -Only names that this
  instrument does not have reads FAIL on its own line, never "all 0 checks passed". -KeepFixture leaves the
  per-run root on disk.
#>
[CmdletBinding()]
param(
    [string[]]$Only,
    [switch]$KeepFixture,
    [string]$HardPatternFile
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$hooksDir = Join-Path $repoRoot 'tools\evidence-hooks-next\hooks'
$schemaPath = Join-Path $repoRoot 'docs\framework\mission-event.schema.json'
# Windows PowerShell 5.1 by its own path, never $PSHOME's: under PowerShell 7 $PSHOME holds pwsh.exe and no powershell.exe,
# and the framework's scripts and hooks run under 5.1 as the harness runs them (UI-2 S1c A-13, register row 522).
$psExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
# A process variable set, or removed when the value is $null: a bare $null reaches SetEnvironmentVariable as '' and under
# PowerShell 7 leaves the variable set and empty; [NullString]::Value removes it under 5.1 and 7 alike (row 522).
# Every JSON line this instrument reads, read as Windows PowerShell 5.1 reads it: PowerShell 7's ConvertFrom-Json turns an
# ISO timestamp into a [datetime], and the schema then reads ts as "not string". This proxy asks 7 (7.5 and later) for
# -DateKind String; under 5.1 it is the cmdlet itself (UI-2 S1c A-13, register row 522).
$script:W7JsonDateKind = (Get-Command Microsoft.PowerShell.Utility\ConvertFrom-Json).Parameters.ContainsKey('DateKind')
function ConvertFrom-Json {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true, ValueFromPipeline = $true, Position = 0)][AllowEmptyString()][string]$InputObject, [switch]$AsHashtable, [int]$Depth = 1024)
    begin { $w7Buf = New-Object System.Collections.Generic.List[string] }
    process { $w7Buf.Add($InputObject) }
    end {
        $w7P = @{}
        if ($AsHashtable) { $w7P['AsHashtable'] = $true }
        if ($PSBoundParameters.ContainsKey('Depth') -and $PSVersionTable.PSVersion.Major -ge 6) { $w7P['Depth'] = $Depth }
        if ($script:W7JsonDateKind) { $w7P['DateKind'] = 'String' }
        # the cmdlet's own rule for several piped strings: each its own document when the first one parses, else one joined
        if ($w7Buf.Count -le 1) { foreach ($w7S in $w7Buf) { Microsoft.PowerShell.Utility\ConvertFrom-Json -InputObject $w7S @w7P } ; return }
        $w7First = $null; $w7Ok = $true
        try { $w7First = Microsoft.PowerShell.Utility\ConvertFrom-Json -InputObject $w7Buf[0] @w7P } catch { $w7Ok = $false }
        if ($w7Ok) { $w7First; for ($w7I = 1; $w7I -lt $w7Buf.Count; $w7I++) { Microsoft.PowerShell.Utility\ConvertFrom-Json -InputObject $w7Buf[$w7I] @w7P } }
        else { Microsoft.PowerShell.Utility\ConvertFrom-Json -InputObject ($w7Buf -join [Environment]::NewLine) @w7P }
    }
}
# A Windows PowerShell child that Start-Process makes from PowerShell 7 inherits 7's PSModulePath (7's module folders first),
# which `&` corrects and Start-Process does not; measured 2026-11-08. Under 7 this proxy hands such a child the module path
# 5.1 itself reports; under 5.1 it is the cmdlet itself (UI-2 S1c A-13, register row 522).
$script:W7WinPsModulePath = $null
if ($PSVersionTable.PSEdition -eq 'Core') { $script:W7WinPsModulePath = ((& $psExe -NoProfile -NonInteractive -Command '$env:PSModulePath') | Out-String).Trim() }
function Start-Process {
    [CmdletBinding()]
    param([Parameter(Position = 0)][string]$FilePath, [Parameter(Position = 1)]$ArgumentList, [switch]$PassThru, [switch]$NoNewWindow, [switch]$Wait,
          [string]$WindowStyle, [string]$RedirectStandardOutput, [string]$RedirectStandardError, [string]$RedirectStandardInput, [string]$WorkingDirectory)
    $w7Mp = $null
    if ($script:W7WinPsModulePath -and ($FilePath -eq $psExe)) { $w7Mp = $env:PSModulePath; $env:PSModulePath = $script:W7WinPsModulePath }
    try { Microsoft.PowerShell.Management\Start-Process @PSBoundParameters } finally { if ($null -ne $w7Mp) { $env:PSModulePath = $w7Mp } }
}
function Set-W7Env { param([string]$Name, $Value)
    if ($null -eq $Value) { [Environment]::SetEnvironmentVariable($Name, [NullString]::Value) } else { [Environment]::SetEnvironmentVariable($Name, [string]$Value) }
}

$failures  = 0
$checksRun = 0
$skips     = 0
$checkedIds = @{}
function Check {
    param([string]$Id, [string]$Title, [bool]$Ok, [string]$Detail, [switch]$Skipped)
    $script:checksRun++
    $script:checkedIds[$Id] = $true
    $tag = if ($Skipped) { 'SKIP' } elseif ($Ok) { 'PASS' } else { 'FAIL' }
    Write-Host ""
    Write-Host "[$tag] $Id -- $Title"
    if ($Detail) { Write-Host $Detail }
    if ($Skipped) { $script:skips++ }
    elseif (-not $Ok) { $script:failures++ }
}
# `powershell -File ... -Only U-4,U-15` hands the list over as ONE string, so it is split here.
$Only = @(@($Only) | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
function Want { param([string]$Id)
    if ($script:VSkipped -and $Id -match '^V-\d+$') { return $false }
    if ($script:MSkipped -and $script:MSkipIds -contains $Id) { return $false }
    return ($Only.Count -eq 0) -or ($Only -contains $Id)
}
$script:VSkipped = $false
# The members whose subject is made or read by the release tree's mission.ps1 (init, register) or VERSION, which no
# installed framework carries (UI-1 S4 P-6, operator ruling of 2026-11-04): F-0's f\ and x\ checkouts, and the members
# that read them -- U-16 reads U-2..U-5's lines; U-25 reads f\'s record and snapshot (RELEASE-4 S3 F-P1-fix: once WP-7 ran
# to its end in a project, U-25 threw on the absent f\).
$script:MSkipped = $false
$script:MSkipIds = @('U-4', 'U-5', 'U-10', 'U-13', 'U-14', 'U-15', 'U-16', 'U-25')
# A MEMBER THAT THROWS READS RED ON ITS OWN LINE and the reading goes on: one member's broken subject must
# not take the other fifteen readings with it.
function Write-W7Threw { param([string]$Id, $E)
    Check -Id $Id -Title 'the member threw before reaching its own check' -Ok $false `
          -Detail ("    THREW: " + $E.Exception.Message + " (instrument line " + $E.InvocationInfo.ScriptLineNumber + ")")
}
# AND A THROW OUTSIDE EVERY MEMBER's OWN CATCH (RELEASE-4 S3 F-P1-fix; S2's P-1: the U fixture's venv call ended the reading
# with no tally line) READS RED ON A LINE OF ITS OWN, named by the region it stopped -- the V and L members, the P members, the
# U fixture, the U members -- and the next region runs; the closing lines are always printed.
function Write-W7TopThrew { param([string]$Region, $E)
    Check -Id 'TOP' -Title "the instrument's top level threw in $Region, outside every member's own catch; the next region runs" -Ok $false `
          -Detail ("    THREW: " + $E.Exception.Message + " (instrument line " + $E.InvocationInfo.ScriptLineNumber + ")")
}
# THE CLOSING LINES: the count is every check that ran. A member -Only named that ran no check -- one this instrument
# does not have -- is a FAIL of its own first, so a reading of absent members is RED, not "all 0 checks passed".
function Write-W7Close {
    foreach ($id in @($Only)) {
        if (-not $script:checkedIds.ContainsKey($id)) {
            Check -Id $id -Title 'named by -Only, but this instrument has no such member' -Ok $false -Detail "    members: F-0, U-1..U-54, V-1..V-20, L-1..L-16"
        }
    }
    Write-Host ""
    Write-Host "------------------------------------------------------------------------------"
    if ($script:failures -eq 0 -and $script:skips -eq 0) { Write-Host " WP-7: all $script:checksRun checks passed." }
    elseif ($script:failures -eq 0) {
        Write-Host " WP-7: $($script:checksRun - $script:skips) of $script:checksRun checks passed, $script:skips SKIPPED -- a skip is not a pass; see the [SKIP] line(s) above."
    }
    else { Write-Host (" WP-7: $script:failures of $script:checksRun checks FAILED." + $(if ($script:skips -gt 0) { '  (' + $script:skips + ' SKIPPED.)' } else { '' })) }
    Write-Host "------------------------------------------------------------------------------"
    Write-Host "EXIT: $script:failures"
}

Write-Host "=============================================================================="
Write-Host " LAM WP-7 INSTRUMENT -- ui (the mission-event telemetry feed, U-1..U-17; the service, V-1..V-20; the dashboard, L-1..L-16; the 1.1.0 dashboard patch, U-18..U-30; UI-2 S1, U-31..U-37; UI-2 S1c, U-38 (where it is read: UI-2 S2 B-13); UI-2 S2, U-39..U-52; UI-3 (1.3.3), U-53; RELEASE-6 (1.3.4), U-54)"
Write-Host "=============================================================================="
Write-Host "repo root : $repoRoot"
Write-Host "HEAD      : $((& git -C $repoRoot rev-parse HEAD 2>$null))"
if ($Only.Count) { Write-Host "only      : $($Only -join ', ')" }

# =================================================================================================
# helpers
# =================================================================================================
$utf8 = New-Object System.Text.UTF8Encoding($false)
function Get-W7Sha { param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '' }
    return (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}
# THE LOCK'S BASIS (framework.lock eol_rule fold-crlf-text, install.ps1 Get-JudgedForm): a file holding no 0x00 byte is
# TEXT and is hashed with every CR LF made LF; a file holding one is BINARY and is hashed raw. The basis a pin is read on
# where a checkout's line endings are not the repository's to decide (RELEASE-4 S1, F-P3).
function Get-W7FoldSha { param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '' }
    $b = [System.IO.File]::ReadAllBytes($Path)
    if ([Array]::IndexOf($b, [byte]0) -ge 0) { return (Get-W7Sha $Path) }
    $o = New-Object System.Collections.Generic.List[byte]($b.Length)
    for ($i = 0; $i -lt $b.Length; $i++) { if ($b[$i] -eq 13 -and ($i + 1) -lt $b.Length -and $b[$i + 1] -eq 10) { continue }; $o.Add($b[$i]) }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return (($sha.ComputeHash($o.ToArray()) | ForEach-Object { $_.ToString('x2') }) -join '') } finally { $sha.Dispose() }
}
function Write-W7File { param([string]$Path, [string]$Text)
    $d = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Text, $utf8)
}

# ONE CHILD-PROCESS DRIVER. Environment is set for the child and restored; stdin is piped when given.
function Invoke-W7 {
    param([string]$File, [string[]]$Argv = @(), [hashtable]$Env = @{}, [string]$Stdin = $null, [string]$Cwd = $null, [string]$Exe = $null)
    if (-not $Exe) { $Exe = $psExe }
    $saved = @{}
    foreach ($k in $Env.Keys) { $saved[$k] = [Environment]::GetEnvironmentVariable($k); Set-W7Env $k $Env[$k] }
    $prevEap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    if ($Cwd) { Push-Location -LiteralPath $Cwd }
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $argList = @('-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-File', $File) + $Argv
        if ($null -ne $Stdin) { $o = @($Stdin | & $Exe @argList 2>&1) } else { $o = @(& $Exe @argList 2>&1) }
        $code = $LASTEXITCODE
    } finally {
        $sw.Stop()
        if ($Cwd) { Pop-Location }
        $ErrorActionPreference = $prevEap
        foreach ($k in $saved.Keys) { Set-W7Env $k $saved[$k] }
    }
    return [pscustomobject]@{ out = @($o | ForEach-Object { "$_" }); code = $code; ms = [int]$sw.ElapsedMilliseconds }
}
# A NATIVE EXECUTABLE (python, git push), driven the same way: environment set and restored, output captured.
function Invoke-W7Native {
    param([string]$Exe, [string[]]$Argv = @(), [hashtable]$Env = @{}, [string]$Cwd = $null)
    $saved = @{}
    foreach ($k in $Env.Keys) { $saved[$k] = [Environment]::GetEnvironmentVariable($k); Set-W7Env $k $Env[$k] }
    $prevEap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    if ($Cwd) { Push-Location -LiteralPath $Cwd }
    try { $o = @(& $Exe @Argv 2>&1); $code = $LASTEXITCODE }
    finally {
        if ($Cwd) { Pop-Location }
        $ErrorActionPreference = $prevEap
        foreach ($k in $saved.Keys) { Set-W7Env $k $saved[$k] }
    }
    return [pscustomobject]@{ out = @($o | ForEach-Object { "$_" }); code = $code }
}
function Invoke-W7Git { param([string]$Dir, [string[]]$Argv)
    $prevEap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $o = @(& git -C $Dir -c core.autocrlf=false -c commit.gpgsign=false -c user.name=w7-fixture -c user.email=w7-fixture@example.invalid @Argv 2>&1 | ForEach-Object { "$_" }); $c = $LASTEXITCODE }
    finally { $ErrorActionPreference = $prevEap }
    return [pscustomobject]@{ out = $o; code = $c }
}

# A HOOK, driven as the harness drives it: one JSON payload on stdin, the project dir in the environment.
function Invoke-W7Hook {
    param([string]$Hook, [hashtable]$Payload, [string]$Root, [string]$Dispatch, [string]$VHome, [string]$Exe = $null, [hashtable]$ExtraEnv = @{})
    $env2 = @{ CLAUDE_PROJECT_DIR = $Root; MISSION_DISPATCH_ID = $Dispatch; VANGUARD_HOME = $VHome; LAM_DISPATCH = $null }
    foreach ($k in $ExtraEnv.Keys) { $env2[$k] = $ExtraEnv[$k] }
    $json = ($Payload | ConvertTo-Json -Compress -Depth 8)
    return (Invoke-W7 -File (Join-Path $hooksDir $Hook) -Env $env2 -Stdin $json -Exe $Exe)
}
function New-W7ToolPayload { param([string]$Session, [string]$Tool = 'Write', [hashtable]$ToolInput = @{}, $ToolResponse = $null)
    $p = @{ session_id = $Session; hook_event_name = 'PostToolUse'; tool_name = $Tool; tool_input = $ToolInput }
    if ($null -ne $ToolResponse) { $p['tool_response'] = $ToolResponse }
    return $p
}

# THE FEED, read as lines. A line that does not parse is kept as {_raw} so a validator can count it.
function Get-W7Feed { param([string]$Root)
    $p = Join-Path $Root '.mission-runtime\telemetry\events.jsonl'
    $res = New-Object System.Collections.Generic.List[object]
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return ,$res }
    $text = [System.IO.File]::ReadAllText($p)
    foreach ($ln in ($text -split "`n")) {
        if ($ln -eq '') { continue }
        $o = $null
        try { $o = $ln | ConvertFrom-Json } catch { $o = $null }
        [void]$res.Add([pscustomobject]@{ raw = $ln; obj = $o })
    }
    return ,$res
}
function Get-W7FeedPath { param([string]$Root) Join-Path $Root '.mission-runtime\telemetry\events.jsonl' }
function Get-W7Kind { param($Lines, [string]$Kind) @($Lines | Where-Object { $_.obj -and $_.obj.kind -eq $Kind }) }
function Get-W7LastSeq { param([string]$Root)
    $f = Get-W7Feed -Root $Root
    $m = 0
    foreach ($l in $f) { if ($l.obj -and ($l.obj.PSObject.Properties.Name -contains 'seq')) { if ([int64]$l.obj.seq -gt $m) { $m = [int64]$l.obj.seq } } }
    return $m
}
function Get-W7Has { param($O, [string]$Name)
    if ($null -eq $O -or -not ($O -is [System.Management.Automation.PSCustomObject])) { return $false }
    return (@($O.PSObject.Properties | ForEach-Object { $_.Name }) -contains $Name)
}
function Get-W7Rows { param([string]$VHome)
    $p = Join-Path $VHome 'projects.yaml'
    if (-not (Test-Path -LiteralPath $p)) { return @() }
    $rows = @(); $cur = $null
    foreach ($ln in [System.IO.File]::ReadAllLines($p)) {
        if ($ln -match '^- host_id:\s*(\S+)') { if ($cur) { $rows += [pscustomobject]$cur }; $cur = [ordered]@{ host_id = $Matches[1] }; continue }
        if ($cur -and $ln -match "^  ([a-z_]+):\s*'?(.*?)'?\s*$") { $cur[$Matches[1]] = $Matches[2] }
    }
    if ($cur) { $rows += [pscustomobject]$cur }
    return $rows
}
function Get-W7ErrCount { param([string]$Root, [string]$Dispatch)
    $p = Join-Path $Root (".mission-runtime\evidence\$Dispatch\hook-errors.log")
    if (-not (Test-Path -LiteralPath $p)) { return 0 }
    return @([System.IO.File]::ReadAllLines($p) | Where-Object { $_ -match 'events\.jsonl' }).Count
}

# -------------------------------------------------------------------------------------------------
# THE VALIDATOR: a draft-07 SUBSET, the repo's own precedent (tools\mission-verify.ps1 SS8c, hand-written
# because PowerShell 5.1 ships no Test-Json), extended by the two keywords the mission-event schema uses
# and that one lacks -- if/then/else and anyOf -- and made CASE-SENSITIVE for pattern/const/enum (a
# lowercase-hex pattern must refuse upper case). No dependency is added. Returns $null or the first failure.
# -------------------------------------------------------------------------------------------------
function Test-W7Type { param($V, [string]$T)
    switch ($T) {
        'null'    { return ($null -eq $V) }
        'object'  { return ($V -is [System.Management.Automation.PSCustomObject]) }
        'array'   { return ($V -is [System.Array]) }
        'string'  { return ($V -is [string]) }
        'boolean' { return ($V -is [bool]) }
        'integer' { return (($V -is [int]) -or ($V -is [long]) -or ($V -is [int16]) -or ($V -is [byte]) -or ($V -is [decimal] -and [decimal]::Truncate($V) -eq $V)) }
        'number'  { return (($V -is [int]) -or ($V -is [long]) -or ($V -is [double]) -or ($V -is [decimal]) -or ($V -is [single])) }
    }
    return $false
}
function Test-W7Equal { param($A, $B)
    if ($null -eq $A -or $null -eq $B) { return ($null -eq $A -and $null -eq $B) }
    if ($A -is [string] -or $B -is [string]) { return (($A -is [string]) -and ($B -is [string]) -and ($A -ceq $B)) }
    return ($A -eq $B)
}
function Test-W7Schema {
    param([AllowNull()]$I, $S, [string]$P = '')
    if ($S -is [bool]) { if ($S) { return $null } else { return "$P : false schema" } }
    if (-not (Get-W7Has $S '__dummy__') -and -not ($S -is [System.Management.Automation.PSCustomObject])) { return $null }
    if (Get-W7Has $S 'type') {
        $ok = $false
        foreach ($t in @($S.type)) { if (Test-W7Type $I ([string]$t)) { $ok = $true } }
        if (-not $ok) { return "$P : type is not $(@($S.type) -join '|')" }
    }
    if (Get-W7Has $S 'const') { if (-not (Test-W7Equal $I $S.const)) { return "$P : not const $($S.const)" } }
    if (Get-W7Has $S 'enum') {
        $hit = $false; foreach ($e in @($S.enum)) { if (Test-W7Equal $I $e) { $hit = $true } }
        if (-not $hit) { return "$P : not in enum ($(@($S.enum) -join ', '))" }
    }
    if ($I -is [string]) {
        if ((Get-W7Has $S 'pattern') -and -not [regex]::IsMatch($I, [string]$S.pattern)) { return "$P : does not match $($S.pattern)" }
        if ((Get-W7Has $S 'minLength') -and $I.Length -lt [int]$S.minLength) { return "$P : shorter than $($S.minLength)" }
    }
    if ((Test-W7Type $I 'number') -and (Get-W7Has $S 'minimum')) { if ([double]$I -lt [double]$S.minimum) { return "$P : below $($S.minimum)" } }
    if ($I -is [System.Management.Automation.PSCustomObject]) {
        if (Get-W7Has $S 'required') { foreach ($r in @($S.required)) { if (-not (Get-W7Has $I ([string]$r))) { return "$P : required '$r' absent" } } }
        $declared = @()
        if (Get-W7Has $S 'properties') {
            foreach ($pp in @($S.properties.PSObject.Properties)) {
                $declared += $pp.Name
                if (Get-W7Has $I $pp.Name) { $f = Test-W7Schema -I ($I.($pp.Name)) -S $pp.Value -P "$P/$($pp.Name)"; if ($f) { return $f } }
            }
        }
        if ((Get-W7Has $S 'additionalProperties') -and ($S.additionalProperties -is [bool]) -and (-not $S.additionalProperties)) {
            foreach ($n in @($I.PSObject.Properties | ForEach-Object { $_.Name })) { if ($declared -notcontains $n) { return "$P : additional property '$n'" } }
        }
        # a SCHEMA as additionalProperties (RELEASE-4 S1, F-P1b: the milestones map's entries) judges every undeclared member
        if ((Get-W7Has $S 'additionalProperties') -and ($S.additionalProperties -is [System.Management.Automation.PSCustomObject])) {
            foreach ($pp in @($I.PSObject.Properties)) { if ($declared -notcontains $pp.Name) { $f = Test-W7Schema -I $pp.Value -S $S.additionalProperties -P "$P/$($pp.Name)"; if ($f) { return $f } } }
        }
    }
    if (($I -is [System.Array]) -and (Get-W7Has $S 'items')) {
        $k = 0; foreach ($it in $I) { $f = Test-W7Schema -I $it -S $S.items -P "$P/$k"; if ($f) { return $f }; $k++ }
    }
    if (Get-W7Has $S 'allOf') { foreach ($sub in @($S.allOf)) { $f = Test-W7Schema -I $I -S $sub -P $P; if ($f) { return $f } } }
    if (Get-W7Has $S 'anyOf') {
        $any = $false; foreach ($sub in @($S.anyOf)) { if (-not (Test-W7Schema -I $I -S $sub -P $P)) { $any = $true } }
        if (-not $any) { return "$P : matches no anyOf branch" }
    }
    if (Get-W7Has $S 'oneOf') {
        $n1 = 0; foreach ($sub in @($S.oneOf)) { if (-not (Test-W7Schema -I $I -S $sub -P $P)) { $n1++ } }
        if ($n1 -ne 1) { return "$P : matches $n1 oneOf branches" }
    }
    if (Get-W7Has $S 'not') { if (-not (Test-W7Schema -I $I -S $S.not -P $P)) { return "$P : matches a 'not' schema" } }
    if (Get-W7Has $S 'if') {
        if (-not (Test-W7Schema -I $I -S $S.if -P $P)) {
            if (Get-W7Has $S 'then') { $f = Test-W7Schema -I $I -S $S.then -P $P; if ($f) { return $f } }
        } elseif (Get-W7Has $S 'else') { $f = Test-W7Schema -I $I -S $S.else -P $P; if ($f) { return $f } }
    }
    return $null
}
$schemaObj = $null
try { $schemaObj = [System.IO.File]::ReadAllText($schemaPath) | ConvertFrom-Json } catch { $schemaObj = $null }
function Test-W7Line { param($Line)
    if ($null -eq $schemaObj) { return 'the schema file is absent or unparsable' }
    if ($null -eq $Line.obj) { return 'the line is not JSON' }
    return (Test-W7Schema -I $Line.obj -S $schemaObj -P '')
}
# "One line": exactly one new line of the kind, and it validates.
function Test-W7OneLine { param($Before, $After, [string]$Kind)
    $new = @(Get-W7Kind ($After | Select-Object -Skip $Before.Count) $Kind)
    $bad = @($new | ForEach-Object { Test-W7Line $_ } | Where-Object { $_ })
    return [pscustomobject]@{ ok = ($new.Count -eq 1 -and $bad.Count -eq 0); count = $new.Count; bad = $bad; line = $(if ($new.Count -ge 1) { $new[-1].obj } else { $null }) }
}

try {   # TOP-LEVEL REGION 1 of 4: the V and L members (Write-W7TopThrew)
# =================================================================================================
# THE SERVICE -- V-1..V-15 (UI-1 S2), V-16..V-20 (UI-1 S2-AM1): tools\ui read through tools\ui\tests\test_vNN.py,
# one file per member
# =================================================================================================
$vWant = @(1..20 | ForEach-Object { "V-$_" } | Where-Object { Want $_ })
# An installed framework carries tools\ui without its tests (UI-1 S4 P-2: the release leaves tools/ui/tests in the
# development repository): no suite, no reading -- every wanted V-member SKIPS BY NAME, counted, never passed.
if ($vWant.Count -and -not (Test-Path -LiteralPath (Join-Path $repoRoot 'tools\ui\tests') -PathType Container)) {
    foreach ($id in $vWant) {
        Check -Id $id -Title 'the service, read through its pytest suite tools\ui\tests' -Ok $false -Skipped `
              -Detail "    SKIPPED BY NAME: the service's tests tools\ui\tests are not in this checkout (an installed framework ships tools\ui without them; UI-1 S4 P-2)"
    }
    $script:VSkipped = $true
    $vWant = @()
}
if ($vWant.Count) {
    $vPy = Join-Path $repoRoot 'tools\ui\.venv\Scripts\python.exe'
    $vUi = Join-Path $repoRoot 'tools\ui'
    $vRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('v7' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $vRoot -Force | Out-Null

    # F3: every fixture line validates against the schema, by THIS instrument's validator. The four V-4 plants
    # (p.jsonl lines 9..12) must each be what they plant: no sha256, schema-invalid, not JSON, a repeated seq.
    $vfxLines = 0; $vfxBad = @(); $vfxPlant = @()
    foreach ($ff in @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'tests\lam\fixtures\ui') -Filter '*.jsonl' -File | Sort-Object Name)) {
        $n = 0; $seqs = @{}
        foreach ($ln in ([System.IO.File]::ReadAllText($ff.FullName) -split "`n")) {
            if ($ln -eq '') { continue }
            $n++; $vfxLines++
            $o = $null; try { $o = $ln | ConvertFrom-Json } catch { $o = $null }
            $why = Test-W7Line ([pscustomobject]@{ raw = $ln; obj = $o })
            $dup = ($null -ne $o) -and (Get-W7Has $o 'seq') -and $seqs.ContainsKey([string]$o.seq)
            if (($null -ne $o) -and (Get-W7Has $o 'seq')) { $seqs[[string]$o.seq] = $true }
            if ($ff.Name -eq 'p.jsonl' -and $n -ge 9 -and $n -le 12) {
                $planted = (@{ 9 = ([string]$why -match "required 'sha256' absent"); 10 = ([bool]$why -and $null -ne $o -and (Get-W7Has $o 'sha256')); 11 = ($null -eq $o); 12 = ((-not $why) -and $dup) })[$n]
                $vfxPlant += "p.jsonl:$n $(if ($planted) { 'planted as meant' } else { 'NOT AS PLANTED' }) ($(if ($why) { $why } elseif ($dup) { 'valid line, repeated seq' } else { 'valid' }))"
                if (-not $planted) { $vfxBad += "p.jsonl:$n is not the rejection it plants" }
                continue
            }
            if ($why) { $vfxBad += "$($ff.Name):$n $why" }
            elseif ($dup) { $vfxBad += "$($ff.Name):$n repeats a seq" }
        }
    }
    $vfxOk = ($vfxLines -gt 0) -and ($vfxBad.Count -eq 0) -and ($vfxPlant.Count -eq 4)
    $vfxDetail = "    fixture feeds (F3): $vfxLines line(s) read against the schema; outside the four plants $($vfxBad.Count) failing$(if ($vfxBad.Count) { ': ' + (($vfxBad | Select-Object -First 3) -join '; ') }); plants: $($vfxPlant -join '; ')`n"

    # ONE pytest run for the wanted members; each member reads its own file's cases from the junit XML.
    $vXml = Join-Path $vRoot 'junit.xml'
    $vFiles = @($vWant | ForEach-Object { 'tools\ui\tests\test_v{0:00}.py' -f [int]$_.Substring(2) })
    $vArgv = @('-m', 'pytest') + $vFiles + @('-q', '-p', 'no:cacheprovider', '--junitxml', $vXml)
    $vPt = Invoke-W7Native -Exe $vPy -Argv $vArgv -Cwd $repoRoot -Env @{ PYTHONDONTWRITEBYTECODE = '1'; VANGUARD_HOME = $null; VANGUARD_UI_DIST = $null; VANGUARD_HARD_PATTERNS = $(if ($HardPatternFile) { $HardPatternFile } else { $null }) }
    Write-Host "v-root    : $vRoot (pytest exit $($vPt.code); $(@($vPt.out | Select-Object -Last 1)))"
    $vCases = @{}
    if (Test-Path -LiteralPath $vXml -PathType Leaf) {
        $jx = New-Object System.Xml.XmlDocument
        $jx.Load($vXml)
        foreach ($tc in @($jx.SelectNodes('//testcase'))) {
            if ([string]$tc.GetAttribute('classname') -notmatch 'test_v(\d\d)') { continue }
            $num = [int]$Matches[1]
            $out = 'passed'; $msg = ''
            foreach ($tag in @('failure', 'error', 'skipped')) {
                $node = $tc.SelectSingleNode($tag)
                if ($node) { $out = $tag; $msg = ([string]$node.GetAttribute('message') -split "`n")[0]; break }
            }
            if (-not $vCases.ContainsKey($num)) { $vCases[$num] = @() }
            $vCases[$num] += [pscustomobject]@{ name = $tc.GetAttribute('name'); outcome = $out; msg = $msg }
        }
    }
}
# A V-member: its file's cases, every one passed, at least one; and the fixture feeds as F3 asks.
function Get-W7VReading { param([string]$Id)
    $num = [int]$Id.Substring(2)
    $cs = @(); if ($vCases.ContainsKey($num)) { $cs = @($vCases[$num]) }
    $pass = @($cs | Where-Object { $_.outcome -eq 'passed' }).Count
    $d = "    pytest tools\ui\tests\test_v{0:00}.py: {1} of {2} test(s) passed`n" -f $num, $pass, $cs.Count
    foreach ($c in $cs) { $d += "      [$($c.outcome)] $($c.name)$(if ($c.msg) { ' -- ' + $c.msg })`n" }
    if (-not $cs.Count) { $d += "      (no case ran: pytest said $(@($vPt.out | Select-Object -Last 3) -join ' | '))`n" }
    return [pscustomobject]@{ ok = ($cs.Count -gt 0 -and $pass -eq $cs.Count -and $vfxOk); detail = ($d + $vfxDetail) }
}

if (Want 'V-1') { try {
    $r = Get-W7VReading 'V-1'
    $sh = Invoke-W7Native -Exe 'cmd.exe' -Argv @('/c', (Join-Path $vUi 'vanguard.cmd'), 'ui', '--help') -Env @{ PYTHONDONTWRITEBYTECODE = '1' }
    $shOk = ($sh.code -eq 0) -and ((@($sh.out) -join "`n") -match 'Usage: vanguard ui')
    $reqText = [System.IO.File]::ReadAllText((Join-Path $vUi 'requirements.txt')) -replace "\\\r?\n", ' '
    $reqs = @($reqText -split "`n" | Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith('#') })
    $unhashed = @($reqs | Where-Object { $_ -notmatch '^[A-Za-z0-9._-]+==\S+\s+--hash=sha256:[0-9a-f]{64}' })
    $d = $r.detail + "    tools\ui\vanguard.cmd ui --help: exit $($sh.code), usage line 'Usage: vanguard ui': $shOk`n"
    $d += "    requirements.txt: $($reqs.Count) pinned requirement(s), $($unhashed.Count) without ==version and a sha256 --hash`n"
    Check -Id 'V-1' -Title 'package: tools/ui importable from tools\ui\.venv; requirements.txt hash-pinned; vanguard ui --help exits 0; imports only the pinned set and the stdlib' `
          -Ok ($r.ok -and $shOk -and $reqs.Count -ge 3 -and $unhashed.Count -eq 0) -Detail $d
} catch { Write-W7Threw 'V-1' $_ } }
if (Want 'V-2') { try { $r = Get-W7VReading 'V-2'
    Check -Id 'V-2' -Title 'registry: four rows load; the stale row listed stale, never removed; the malformed row counted, never fatal; a row added while running appears within 2 s' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-2' $_ } }
if (Want 'V-3') { try { $r = Get-W7VReading 'V-3'
    Check -Id 'V-3' -Title 'tailer: an appended line is in /events within 2 s; a restart resumes at the last ingested seq, no re-ingest, no gap' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-3' $_ } }
if (Want 'V-4') { try { $r = Get-W7VReading 'V-4'
    Check -Id 'V-4' -Title 'ingest rejection: the four plants counted per stream with reason and seq or line, none an event; the seq gap reported with its range' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-4' $_ } }
if (Want 'V-5') { try { $r = Get-W7VReading 'V-5'
    Check -Id 'V-5' -Title 'disposable: delete ui.db, vanguard ui --rebuild, the four responses byte-identical (no clock value)' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-5' $_ } }
if (Want 'V-6') { try { $r = Get-W7VReading 'V-6'
    Check -Id 'V-6' -Title '/api/missions: one entry per mission_id, the worktree grouped with both identities, values from the snapshot and the feed, needs-attention order' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-6' $_ } }
if (Want 'V-7') { try { $r = Get-W7VReading 'V-7'
    Check -Id 'V-7' -Title '/api/missions/{id}: five header values, feature -> assertion, spec timeline, errors ranked with source_path@sha256, unknown kinds with counts' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-7' $_ } }
if (Want 'V-8') { try { $r = Get-W7VReading 'V-8'
    Check -Id 'V-8' -Title '/api/missions/{id}/events: paged, seq order, every line its feed line re-serialised canonically' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-8' $_ } }
if (Want 'V-9') { try { $r = Get-W7VReading 'V-9'
    Check -Id 'V-9' -Title '/api/missions/{id}/stats: Green, pass rate of evaluated, dispatches, validator rounds, HALTs and MTTR, exit rate or "not captured", elapsed per milestone; formula and window on every value' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-9' $_ } }
if (Want 'V-10') { try { $r = Get-W7VReading 'V-10'
    # UI-1 S4 C-7, a static reading in V-10's manner: no row of provenance\manifest.jsonl states an eol its blob does not
    # carry. Every row (the manifest's own, sha256 null, aside) is read against git's own reading of the blob in the index
    # (ls-files --eol, its i/ column: lf, crlf, mixed, none), one call for the tree.
    $gEol = @{}
    $gl = Invoke-W7Git -Dir $repoRoot -Argv @('-c', 'core.quotePath=false', 'ls-files', '--eol')
    foreach ($ln in @($gl.out)) { $tab = $ln.IndexOf("`t"); if ($tab -lt 0) { continue }; $gEol[$ln.Substring($tab + 1)] = (($ln.Substring(0, $tab).Trim() -split '\s+')[0]).Substring(2) }
    $eolWord = @{ 'lf' = 'LF'; 'crlf' = 'CRLF'; 'mixed' = 'MIXED'; 'none' = 'NONE'; '' = 'NONE' }
    $eolRows = 0; $eolBad = @()
    foreach ($ml in @([System.IO.File]::ReadAllLines((Join-Path $repoRoot 'provenance\manifest.jsonl')) | Select-Object -Skip 1 | Where-Object { $_ })) {
        $mr = $ml | ConvertFrom-Json
        if ($null -eq $mr.sha256) { continue }
        $eolRows++
        $g = $gEol[[string]$mr.destination]
        $want = if ($null -eq $g) { '(not tracked)' } elseif ($eolWord.ContainsKey($g)) { $eolWord[$g] } else { $g }
        if ([string]$mr.eol -cne $want) { $eolBad += "$($mr.destination): the row says $($mr.eol), the blob carries $want" }
    }
    $d = $r.detail + "    manifest eol (UI-1 S4 C-7): $eolRows row(s) read against git's index reading of their blobs (git ls-files exit $($gl.code)); $($eolBad.Count) disagreeing$(if ($eolBad.Count) { ': ' + (($eolBad | Select-Object -First 5) -join '; ') })`n"
    Check -Id 'V-10' -Title 'query-time stats: no table holds a computed statistic; only tools/ui/metrics.py computes a ratio; every manifest row''s eol is its blob''s' `
          -Ok ($r.ok -and $gl.code -eq 0 -and $eolRows -ge 400 -and $eolBad.Count -eq 0) -Detail $d
} catch { Write-W7Threw 'V-10' $_ } }
if (Want 'V-11') { try { $r = Get-W7VReading 'V-11'
    Check -Id 'V-11' -Title 'staleness: as_of {seq, commit, ts} per stream on every response; an unmoved stream keeps its as_of' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-11' $_ } }
if (Want 'V-12') { try { $r = Get-W7VReading 'V-12'
    Check -Id 'V-12' -Title 'error set closed: seven streams one class each, and nothing else; the eighth reports zero' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-12' $_ } }
if (Want 'V-13') { try { $r = Get-W7VReading 'V-13'
    Check -Id 'V-13' -Title 'SSE: an event within 2 s of the append with mission_id, stream identity and seq; Last-Event-ID receives what was missed' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-13' $_ } }
if (Want 'V-14') { try { $r = Get-W7VReading 'V-14'
    Check -Id 'V-14' -Title 'localhost: 127.0.0.1 by default, another address only by --host; no outbound socket in a full ingest and query pass' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-14' $_ } }
if (Want 'V-15') { try {
    $r = Get-W7VReading 'V-15'
    $pats = @()
    if ($HardPatternFile) { $pats += @([System.IO.File]::ReadAllLines($HardPatternFile) | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }) }
    foreach ($v in @($env:COMPUTERNAME, $env:USERNAME, $env:USERPROFILE)) { if ($v -and $v.Length -ge 4) { $pats += $v } }
    $hidF = Join-Path $env:USERPROFILE '.vanguard\host-id'
    if (Test-Path -LiteralPath $hidF -PathType Leaf) { $pats += ([System.IO.File]::ReadAllText($hidF)).Trim() }
    $pats = @($pats | Sort-Object -Unique)
    # V-15 READS WHAT A RELEASE SHIPS (RELEASE-5 group A amendment 2, RA-22). tools\ui\.venv is the dashboard's Python set,
    # built on the host by install.ps1, ignored (tools\ui\.gitignore) and never shipped; its own files (pyvenv.cfg, the
    # activate scripts, the Scripts launchers) hold the host's paths. The scan passes over EXACTLY that one folder --
    # <repo>\tools\ui\.venv\, by its full path, not a .venv anywhere else -- and says so below with the count it passed
    # over. Every other file under tools\ui, tracked or not, is read: a host word in one still fails V-15. (The compile
    # caches, __pycache__, are passed over as before 1.3.1.)
    $vEnvDir = (Join-Path $vUi '.venv') + '\'
    $hits = @(); $nf = 0; $nEnv = 0
    foreach ($fi in @(Get-ChildItem -LiteralPath $vUi -Recurse -File -Force | Where-Object { $_.FullName -notmatch '\\__pycache__\\' })) {
        if ($fi.FullName.StartsWith($vEnvDir, [System.StringComparison]::OrdinalIgnoreCase)) { $nEnv++; continue }
        $nf++
        $txt = [System.IO.File]::ReadAllText($fi.FullName)
        foreach ($p in $pats) { if ($txt.IndexOf($p, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) { $hits += "$($fi.FullName.Substring($repoRoot.Length + 1)): pattern #$([array]::IndexOf($pats, $p))" } }
    }
    $d = $r.detail + "    HARD-class scan of tools\ui ($nf file(s) read; passed over: tools\ui\.venv, $nEnv file(s) -- the dashboard's environment, built on the host, ignored, never shipped -- and __pycache__): $($pats.Count) pattern(s) ($(if ($HardPatternFile) { 'the file ' + $HardPatternFile + ' plus' } else { 'no pattern file given:' }) this host's computer name, user name, profile path, host-id); hits: $(if ($hits.Count) { $hits -join '; ' } else { '(none)' })`n"
    Check -Id 'V-15' -Title 'no host knowledge in tools/ui (tools\ui\.venv, the environment built on the host and never shipped, passed over: that one folder); dist/ served when present, a plain 404 when absent; the SPA path the only non-/api route' `
          -Ok ($r.ok -and $pats.Count -gt 0 -and $nf -ge 10 -and $hits.Count -eq 0) -Detail $d
} catch { Write-W7Threw 'V-15' $_ } }
# UI-1 S2-AM1 (s2-amendment-1.md): the figures the dashboard shows, each computed in tools\ui\metrics.py
if (Want 'V-16') { try { $r = Get-W7VReading 'V-16'
    Check -Id 'V-16' -Title '/stats series: green and pass rate per day, carried forward; dispatches and HALTs in 7-day buckets ending on the feed''s last ts, the first flagged partial_bucket; formula and window; computed at query time' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-16' $_ } }
if (Want 'V-17') { try { $r = Get-W7VReading 'V-17'
    Check -Id 'V-17' -Title '/api/missions fleet (in flight, open errors, active sessions, assertions green) and fleet_stats (four tiles, four series over every mission); formula and window; byte-identical across --rebuild' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-17' $_ } }
if (Want 'V-18') { try { $r = Get-W7VReading 'V-18'
    Check -Id 'V-18' -Title 'per-mission assertions, top_error, last_verify on /api/missions; the five header tiles on /api/missions/{id} with formula and window; every age against the feed''s last ts' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-18' $_ } }
if (Want 'V-19') { try { $r = Get-W7VReading 'V-19'
    Check -Id 'V-19' -Title 'live sessions (role, tool_calls, failed_calls or "not captured", elapsed) and dispatches (kind, feature, milestone, elapsed), counted in metrics.py' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-19' $_ } }
if (Want 'V-20') { try { $r = Get-W7VReading 'V-20'
    Check -Id 'V-20' -Title 'milestones[] from the latest snapshot''s map, ordered by id, with elapsed; milestone_progress; null with reason for a feed that predates the field' -Ok $r.ok -Detail $r.detail
} catch { Write-W7Threw 'V-20' $_ } }
if ($vWant.Count -and -not $KeepFixture) { Remove-Item -LiteralPath $vRoot -Recurse -Force -ErrorAction SilentlyContinue }

# =================================================================================================
# THE DASHBOARD -- L-1..L-16 (UI-1 S3, s3-falsifiers.md): ui\ read through its own toolchain (npm ci, npm run build),
# its Playwright smoke ui\tests\lNN.spec.ts (one file per browser member, run ONCE for the wanted members, each file
# over its own fixture home and `vanguard ui`), `npm run screenshots`, and this instrument's own readings: the
# TypeScript audit tests\lam\wp7-ui-audit.mjs and the scans below. A member that needs Node (or the Playwright
# browser) SKIPS BY NAME when it is absent from this host -- a skip is counted and is never a pass.
# =================================================================================================
$lWant = @(1..16 | ForEach-Object { "L-$_" } | Where-Object { Want $_ })
if ($lWant.Count) {
    $lUi = Join-Path $repoRoot 'ui'
    $lRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('l7' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $lRoot -Force | Out-Null
    $lNode = Get-Command 'node.exe' -ErrorAction SilentlyContinue
    $lNodeWhy = if ($lNode) { $null } else { 'node is not on PATH on this host (a customer never needs Node; ADR-045)' }
    # an installed framework carries ui\dist only, never the private source (ADR-045 "Distribution"): no source, no reading
    if (-not (Test-Path -LiteralPath (Join-Path $lUi 'package.json') -PathType Leaf)) { $lNode = $null; $lNodeWhy = "the dashboard's source ui\package.json is not in this checkout (an installed framework ships ui\dist only; ADR-045)" }
    $lNodeV = if ($lNode) { ((& $lNode.Source --version) -join '').Trim() } else { '' }
    $lNvmrc = if (Test-Path -LiteralPath (Join-Path $lUi '.nvmrc')) { ([System.IO.File]::ReadAllText((Join-Path $lUi '.nvmrc'))).Trim() } else { '' }
    Write-Host "l-root    : $lRoot (node $(if ($lNode) { $lNodeV } else { 'ABSENT' }); ui\.nvmrc $lNvmrc)"
    $lNpm = { param([string[]]$A) Invoke-W7Native -Exe 'cmd.exe' -Argv (@('/d', '/c', 'npm') + $A) -Cwd $lUi -Env @{ npm_config_update_notifier = 'false'; npm_config_audit = 'false'; npm_config_fund = 'false' } }
    $lTree = { param([string]$Dir)
        $h = [ordered]@{}
        if (Test-Path -LiteralPath $Dir) { foreach ($fi in @(Get-ChildItem -LiteralPath $Dir -Recurse -File | Sort-Object FullName)) { $h[$fi.FullName.Substring($Dir.Length + 1)] = Get-W7Sha $fi.FullName } }
        return $h
    }
    $lDist = Join-Path $lUi 'dist'
    $lBuilt = $false; $l1 = $null; $lBrowser = $null; $lBrowserWhy = $null; $lAudit = $null; $lShot1 = $null; $lShotAt = $null
    if ($lNode) {
        # L-1: npm ci (offline: the lockfile's tarballs from the npm cache, no registry), build, again from clean
        if ((Want 'L-1') -or -not (Test-Path -LiteralPath (Join-Path $lUi 'node_modules'))) {
            $c1 = & $lNpm @('ci', '--offline'); $b1 = & $lNpm @('run', 'build')
            $t1 = & $lTree $lDist
            $c2 = & $lNpm @('ci', '--offline')
            if (Test-Path -LiteralPath $lDist) { Remove-Item -LiteralPath $lDist -Recurse -Force }
            $b2 = & $lNpm @('run', 'build')
            $t2 = & $lTree $lDist
            $diff = @(@($t1.Keys) + @($t2.Keys) | Sort-Object -Unique | Where-Object { $t1[$_] -ne $t2[$_] })
            $l1 = [pscustomobject]@{ c1 = $c1.code; b1 = $b1.code; c2 = $c2.code; b2 = $b2.code; n = $t1.Count; diff = $diff; tail = @($c1.out + $b1.out + $c2.out + $b2.out | Select-Object -Last 4) }
            $lBuilt = ($b2.code -eq 0)
        } else {
            $b = & $lNpm @('run', 'build'); $lBuilt = ($b.code -eq 0)
            if (-not $lBuilt) { Write-Host ("  build failed:`n    " + (($b.out | Select-Object -Last 8) -join "`n    ")) }
        }
        $ex = Invoke-W7Native -Exe $lNode.Source -Argv @('-e', "process.stdout.write(require('@playwright/test').chromium.executablePath())") -Cwd $lUi
        $lBrowser = if ($ex.code -eq 0 -and (Test-Path -LiteralPath ((@($ex.out) -join '').Trim()))) { (@($ex.out) -join '').Trim() } else { $null }
        $lBrowserWhy = if ($lBrowser) { $null } else { "the Playwright chromium build pinned by ui\package-lock.json is not installed on this host ($((@($ex.out) -join ' ').Trim()))" }
        $au = Invoke-W7Native -Exe $lNode.Source -Argv @((Join-Path $repoRoot 'tests\lam\wp7-ui-audit.mjs'), $lUi)
        try { $lAudit = (@($au.out) -join "`n") | ConvertFrom-Json } catch { $lAudit = $null; Write-Host "  audit: $(@($au.out) -join ' ')" }
        if ($lBuilt -and $lBrowser -and (Want 'L-16')) {
            $lShot1 = Join-Path $lRoot 'shots1'
            $s1 = & $lNpm @('run', 'screenshots', '--', $lShot1); $lShotAt = Get-Date
            if ($s1.code -ne 0) { Write-Host ("  screenshots run 1: exit $($s1.code)`n    " + (($s1.out | Select-Object -Last 6) -join "`n    ")) }
        }
    }
    # ONE Playwright run for the wanted browser members; each reads its own spec file's tests from the JSON report.
    $lSpecs = @(3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14 | Where-Object { Want "L-$_" })
    $lCases = @{}
    if ($lNode -and $lBuilt -and $lBrowser -and $lSpecs.Count) {
        $pwJson = Join-Path $lRoot 'pw.json'
        $pwArgv = @((Join-Path $lUi 'node_modules\@playwright\test\cli.js'), 'test') + @($lSpecs | ForEach-Object { 'tests/l{0:00}.spec.ts' -f $_ })
        $pw = Invoke-W7Native -Exe $lNode.Source -Argv $pwArgv -Cwd $lUi -Env @{ PLAYWRIGHT_JSON_OUTPUT_NAME = $pwJson; FORCE_COLOR = '0'; CI = '1' }
        Write-Host "playwright: exit $($pw.code); $(@($pw.out | Where-Object { $_ -match '\d+ (passed|failed|flaky|skipped)' }) -join '; ')"
        if (Test-Path -LiteralPath $pwJson -PathType Leaf) {
            $rep = [System.IO.File]::ReadAllText($pwJson) | ConvertFrom-Json
            $walk = $null
            $walk = { param($s, [string]$File)
                $f = if ($s.file) { [string]$s.file } else { $File }
                foreach ($sp in @($s.specs)) { if (-not $sp) { continue }
                    foreach ($t in @($sp.tests)) {
                        $res = @($t.results | Select-Object -Last 1)
                        $msg = if ($res -and $res[0].error) { ([string]$res[0].error.message -split "`n")[0] } else { '' }
                        if ([string]$f -match 'l(\d\d)\.spec\.ts') { $n = [int]$Matches[1]; if (-not $lCases.ContainsKey($n)) { $lCases[$n] = @() }; $lCases[$n] += [pscustomobject]@{ name = $sp.title; outcome = [string]$t.status; msg = ($msg -replace '\x1b\[[0-9;]*m', '') } }
                    }
                }
                foreach ($c in @($s.suites)) { if ($c) { & $walk $c $f } }
            }
            foreach ($s in @($rep.suites)) { & $walk $s '' }
        }
    }
    if ($lShot1 -and (Want 'L-16')) {
        $gap = ((Get-Date) - $lShotAt).TotalSeconds
        if ($gap -lt 120) { Start-Sleep -Seconds ([int][Math]::Ceiling(120 - $gap)) }
        $lShot2 = Join-Path $lRoot 'shots2'
        $s2 = & $lNpm @('run', 'screenshots', '--', $lShot2)
        $lShotGap = [int]((Get-Date) - $lShotAt).TotalSeconds
    }
}
function Get-W7LSkip { param([string]$Id, [switch]$Browser)
    if (-not $lNode) { return $lNodeWhy }
    if ($Browser -and -not $lBrowser) { return $lBrowserWhy }
    return $null
}
function Get-W7LSpec { param([int]$N)
    $cs = @(); if ($lCases.ContainsKey($N)) { $cs = @($lCases[$N]) }
    $pass = @($cs | Where-Object { $_.outcome -eq 'expected' }).Count
    $d = "    playwright ui\tests\l{0:00}.spec.ts: {1} of {2} test(s) passed$(if (-not $lBuilt) { ' (the build failed)' })`n" -f $N, $pass, $cs.Count
    foreach ($c in $cs) { $d += "      [$(if ($c.outcome -eq 'expected') { 'passed' } else { $c.outcome })] $($c.name)$(if ($c.msg) { ' -- ' + $c.msg })`n" }
    return [pscustomobject]@{ ok = ($cs.Count -gt 0 -and $pass -eq $cs.Count); detail = $d }
}
function Write-W7LSkip { param([string]$Id, [string]$Title, [string]$Why) Check -Id $Id -Title $Title -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $Why" }
function Get-W7UiText { param([string[]]$Sub)
    $out = @()
    foreach ($s in $Sub) {
        $p = Join-Path $lUi $s
        if (Test-Path -LiteralPath $p -PathType Leaf) { $out += Get-Item -LiteralPath $p; continue }
        if (Test-Path -LiteralPath $p) { $out += @(Get-ChildItem -LiteralPath $p -Recurse -File | Where-Object { $_.FullName -notmatch '\\(node_modules|test-results|playwright-report)\\' }) }
    }
    return $out
}

$t = 'toolchain pinned: .nvmrc and engines name one exact Node; package-lock.json tracked; npm ci the only install path; two clean builds byte-equal'
if (Want 'L-1') { try { $why = Get-W7LSkip 'L-1'; if ($why) { Write-W7LSkip 'L-1' $t $why } else {
    $pkg = [System.IO.File]::ReadAllText((Join-Path $lUi 'package.json')) | ConvertFrom-Json
    $inexact = @(@($pkg.dependencies.PSObject.Properties) + @($pkg.devDependencies.PSObject.Properties) | Where-Object { [string]$_.Value -notmatch '^\d+\.\d+\.\d+$' } | ForEach-Object { "$($_.Name)@$($_.Value)" })
    $scripts = @($pkg.scripts.PSObject.Properties | ForEach-Object { $_.Name })
    $installHooks = @($scripts | Where-Object { $_ -match '^(pre|post)?install$|^prepare$' })
    $lockTracked = @(& git -C $repoRoot ls-files -- 'ui/package-lock.json').Count -eq 1
    $npmrc = [System.IO.File]::ReadAllText((Join-Path $lUi '.npmrc'))
    $pinOk = ($lNvmrc -match '^\d+\.\d+\.\d+$') -and ([string]$pkg.engines.node -ceq $lNvmrc) -and ([string]$pkg.engines.npm -match '^\d+\.\d+\.\d+$') -and ("v$lNvmrc" -ceq $lNodeV) -and ($npmrc -match '(?m)^engine-strict=true\s*$')
    $d = "    .nvmrc '$lNvmrc'; engines node '$($pkg.engines.node)', npm '$($pkg.engines.npm)'; this host's node $lNodeV; .npmrc engine-strict=true: $($npmrc -match '(?m)^engine-strict=true\s*$') -> $pinOk`n"
    $d += "    dependencies not pinned to an exact x.y.z: $($inexact.Count)$(if ($inexact.Count) { ' -- ' + ($inexact -join ', ') }); install hooks in scripts: $(if ($installHooks.Count) { $installHooks -join ', ' } else { '(none)' }); package-lock.json tracked: $lockTracked`n"
    $buildOk = $l1 -and $l1.c1 -eq 0 -and $l1.b1 -eq 0 -and $l1.c2 -eq 0 -and $l1.b2 -eq 0 -and $l1.n -gt 0 -and $l1.diff.Count -eq 0
    $d += "    npm ci --offline (exit $($l1.c1)), npm run build (exit $($l1.b1)); npm ci --offline (exit $($l1.c2)), dist removed, npm run build (exit $($l1.b2)): $($l1.n) file(s), differing $($l1.diff.Count)$(if ($l1.diff.Count) { ': ' + (($l1.diff | Select-Object -First 4) -join ', ') }) -> $buildOk`n"
    if (-not $buildOk) { $d += "      tail: $($l1.tail -join ' | ')`n" }
    Check -Id 'L-1' -Title $t -Ok ($pinOk -and $inexact.Count -eq 0 -and $installHooks.Count -eq 0 -and $lockTracked -and $buildOk) -Detail $d
} } catch { Write-W7Threw 'L-1' $_ } }

$t = 'vendored components: every shadcn/ui component under ui/src/components/ui/ with the MIT notice; no registry reference in source or bundle; npm ls shows no shadcn package'
if (Want 'L-2') { try { $why = Get-W7LSkip 'L-2'; if ($why) { Write-W7LSkip 'L-2' $t $why } else {
    $vdir = Join-Path $lUi 'src\components\ui'
    $lic = Join-Path $vdir 'LICENSE.md'
    $licOk = (Test-Path -LiteralPath $lic) -and ([System.IO.File]::ReadAllText($lic) -match 'MIT License') -and ([System.IO.File]::ReadAllText($lic) -match 'Copyright \(c\) 2023 shadcn')
    $comps = @(Get-ChildItem -LiteralPath $vdir -Filter '*.tsx' -File)
    $noHeader = @($comps | Where-Object { -not ([System.IO.File]::ReadAllLines($_.FullName)[0] -match '^// Vendored from shadcn/ui \(MIT; see \./LICENSE\.md\)') } | ForEach-Object { $_.Name })
    $srcFiles = Get-W7UiText @('src')
    $used = @($srcFiles | ForEach-Object { [regex]::Matches([System.IO.File]::ReadAllText($_.FullName), '["'']@/components/ui/([\w-]+)["'']') | ForEach-Object { $_.Groups[1].Value } } | Sort-Object -Unique)
    $missing = @($used | Where-Object { -not (Test-Path -LiteralPath (Join-Path $vdir "$_.tsx")) })
    $regPat = 'shadcn\.com|/r/styles/|components\.json|registry\.json'
    $refs = @(Get-W7UiText @('src', 'dist', 'index.html', 'package.json', 'vite.config.ts', 'tailwind.config.js') | Where-Object { $_.Extension -notin @('.woff2', '.png') } | ForEach-Object { $fi = $_; [regex]::Matches([System.IO.File]::ReadAllText($fi.FullName), $regPat) | ForEach-Object { "$($fi.FullName.Substring($lUi.Length + 1)): $($_.Value)" } })
    $cj = Test-Path -LiteralPath (Join-Path $lUi 'components.json')
    $ls = & $lNpm @('ls', '--all', '--json')
    $lsNames = @([regex]::Matches((@($ls.out) -join "`n"), '"((?:@[\w.-]+/)?[\w.-]+)"\s*:\s*\{') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    $shad = @($lsNames | Where-Object { $_ -match '^(shadcn|shadcn-ui|@shadcn/.*)$' })
    $d = "    LICENSE.md (MIT, Copyright (c) 2023 shadcn): $licOk; $($comps.Count) component file(s), without the one-line MIT header: $($noHeader.Count)$(if ($noHeader.Count) { ' -- ' + ($noHeader -join ', ') })`n"
    $d += "    imported from @/components/ui/: $($used -join ', '); not vendored: $($missing.Count)$(if ($missing.Count) { ' -- ' + ($missing -join ', ') })`n"
    $d += "    registry references ($regPat) in src, dist, index.html, package.json, configs: $($refs.Count)$(if ($refs.Count) { ' -- ' + (($refs | Select-Object -First 3) -join '; ') }); components.json present: $cj`n"
    $d += "    npm ls --all --json (exit $($ls.code)): $($lsNames.Count) package name(s), shadcn among them: $($shad.Count)$(if ($shad.Count) { ' -- ' + ($shad -join ', ') })`n"
    Check -Id 'L-2' -Title $t -Ok ($licOk -and $comps.Count -ge 5 -and $noHeader.Count -eq 0 -and $used.Count -ge 5 -and $missing.Count -eq 0 -and $refs.Count -eq 0 -and -not $cj -and $ls.code -eq 0 -and $lsNames.Count -gt 20 -and $shad.Count -eq 0) -Detail $d
} } catch { Write-W7Threw 'L-2' $_ } }

$t = 'routes: exactly four (/, /missions/:id, /missions/:id/stats, /stats); every request same-origin and every data request /api/*; each deep link renders after a reload'
if (Want 'L-3') { try { $why = Get-W7LSkip 'L-3' -Browser; if ($why) { Write-W7LSkip 'L-3' $t $why } else {
    $r = Get-W7LSpec 3
    $rt = @($lAudit.routes)
    $rtOk = (($rt -join ' ') -ceq '/ /missions/:id /missions/:id/stats /stats')
    $net = @(Get-W7UiText @('src') | Where-Object { $_.Extension -in @('.ts', '.tsx') } | ForEach-Object { $fi = $_; $tx = [System.IO.File]::ReadAllText($fi.FullName)
        if ($tx -match '\bfetch\s*\(' -and $fi.Name -notin @('api.ts', 'sse.ts')) { "$($fi.Name): fetch(" }
        if ($tx -match 'https?://|\bEventSource\b|\bWebSocket\b|XMLHttpRequest|\bnavigator\.sendBeacon\b') { "$($fi.Name): $($Matches[0])" } })
    $apiOk = ([System.IO.File]::ReadAllText((Join-Path $lUi 'src\lib\api.ts')) -match 'const API = "/api"')
    $d = $r.detail + "    routes in src/App.tsx (wp7-ui-audit): $($rt -join ', ') -> exactly the four: $rtOk`n"
    $d += "    network outside src/lib/api.ts and sse.ts (fetch, URLs, EventSource, WebSocket, XHR, beacons): $($net.Count)$(if ($net.Count) { ' -- ' + ($net -join '; ') }); the client's base is /api: $apiOk`n"
    Check -Id 'L-3' -Title $t -Ok ($r.ok -and $rtOk -and $net.Count -eq 0 -and $apiOk) -Detail $d
} } catch { Write-W7Threw 'L-3' $_ } }

$t = 'Fleet: header strip, four tiles in order, a card per mission in API order with state, errors, milestone, donut, activity, sessions, dispatches, error strip (source_path@sha256, +N more); severity borders; blocking cards above the fold at 1280x800'
if (Want 'L-4') { try { $why = Get-W7LSkip 'L-4' -Browser; if ($why) { Write-W7LSkip 'L-4' $t $why } else { $r = Get-W7LSpec 4; Check -Id 'L-4' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-4' $_ } }
$t = 'Project overview: breadcrumb, title and badges, five tiles in order; Errors ranked blocking before warning with kind, title, detail, age and a copying source chip; Milestones with All / Needs attention; Live activity; Last verify'
if (Want 'L-5') { try { $why = Get-W7LSkip 'L-5' -Browser; if ($why) { Write-W7LSkip 'L-5' $t $why } else { $r = Get-W7LSpec 5; Check -Id 'L-5' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-5' $_ } }
$t = 'verify shows scope: on the Fleet card strip, the Project tile and the Last verify card the scope (milestone, checks, arms) is visible in the type size of the verdict word'
if (Want 'L-6') { try { $why = Get-W7LSkip 'L-6' -Browser; if ($why) { Write-W7LSkip 'L-6' $t $why } else { $r = Get-W7LSpec 6; Check -Id 'L-6' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-6' $_ } }

$t = 'stats, mission and fleet: four tiles and the charts (green over time with the labelled dashed pass rate, weekly dispatches and HALTs, elapsed per milestone; selector and slowest milestones on the fleet view); ui/src computes no ratio'
if (Want 'L-7') { try { $why = Get-W7LSkip 'L-7' -Browser; if ($why) { Write-W7LSkip 'L-7' $t $why } else {
    $r = Get-W7LSpec 7
    $math = @($lAudit.math)
    $d = $r.detail + "    wp7-ui-audit over $(@($lAudit.files).Count) file(s) of ui/src: division, modulo or *100 outside the vendored src/components/ui/ and the two display formatters (format.ts pct() *100, duration() /): $($math.Count)$(if ($math.Count) { ' -- ' + (($math | Select-Object -First 4) -join '; ') })`n"
    $d += "      the formatters' own, allowed: $(@($lAudit.mathAllowed) -join '; ')`n"
    Check -Id 'L-7' -Title $t -Ok ($r.ok -and $lAudit -and $math.Count -eq 0) -Detail $d
} } catch { Write-W7Threw 'L-7' $_ } }

$t = 'one KPI tile component: one file puts data-kpi-tile on an element, its one export reached by all four screens; every tile shows the API formula and window verbatim on hover and on focus'
if (Want 'L-8') { try { $why = Get-W7LSkip 'L-8' -Browser; if ($why) { Write-W7LSkip 'L-8' $t $why } else {
    $r = Get-W7LSpec 8
    $attr = @($lAudit.kpi.attribute | Sort-Object -Unique)
    $scr = $lAudit.kpi.screens
    $scrOk = $scr -and $scr.FleetPage -and $scr.ProjectPage -and $scr.MissionStatsPage -and $scr.FleetStatsPage
    $ex = @($lAudit.kpi.exports)
    $d = $r.detail + "    data-kpi-tile is set in: $($attr -join ', ') (expect src/components/KpiTile.tsx alone); its exports: $($ex -join ', '); reached by the four screens (Fleet, Project, MissionStats, FleetStats): $($scr.FleetPage), $($scr.ProjectPage), $($scr.MissionStatsPage), $($scr.FleetStatsPage)`n"
    Check -Id 'L-8' -Title $t -Ok ($r.ok -and (($attr -join ',') -ceq 'src/components/KpiTile.tsx') -and (($ex -join ',') -ceq 'KpiTile') -and $scrOk) -Detail $d
} } catch { Write-W7Threw 'L-8' $_ } }

$t = 'staleness everywhere: the header badge is the fleet''s newest as_of; every KPI tile and chart card carries its stream''s as_of; an unmoved feed keeps its badge across a refetch; an older stream is marked stale'
if (Want 'L-9') { try { $why = Get-W7LSkip 'L-9' -Browser; if ($why) { Write-W7LSkip 'L-9' $t $why } else { $r = Get-W7LSpec 9; Check -Id 'L-9' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-9' $_ } }

$t = 'tokens: one accent (brand, indigo) for progress bars, links and the active-tab marker; status tokens ok, bad, warn, neutral; Validating neutral with an accent dot; no hex or rgb() in ui/src outside the token file'
if (Want 'L-10') { try { if (-not (Test-Path -LiteralPath (Join-Path $lUi 'package.json') -PathType Leaf)) { Write-W7LSkip 'L-10' $t $lNodeWhy } else {
    $tok = [System.IO.File]::ReadAllText((Join-Path $lUi 'src\styles\tokens.css'))
    $blocks = @([regex]::Matches($tok, '(:root|\.dark)\s*\{([^}]*)\}') | ForEach-Object { [pscustomobject]@{ sel = $_.Groups[1].Value; names = @([regex]::Matches($_.Groups[2].Value, '--([\w-]+)\s*:') | ForEach-Object { $_.Groups[1].Value }) } })
    $need = @('brand', 'ok', 'bad', 'warn', 'neutral')
    $tokOk = ($blocks.Count -eq 2) -and (@($blocks | Where-Object { $n = $_.names; @($need | Where-Object { $n -notcontains $_ }).Count -gt 0 }).Count -eq 0)
    $accents = @($blocks | ForEach-Object { $_.names } | Where-Object { $_ -match '^(brand|accent-color|indigo)' } | Sort-Object -Unique)
    $lit = @(); $brandAt = @()
    foreach ($fi in @(Get-W7UiText @('src') | Where-Object { $_.FullName -ne (Join-Path $lUi 'src\styles\tokens.css') -and $_.Extension -in @('.ts', '.tsx', '.css', '.js', '.mjs', '.html') })) {
        $ln = 0
        foreach ($l in [System.IO.File]::ReadAllLines($fi.FullName)) { $ln++
            if ($l -match '#[0-9a-fA-F]{3,8}\b' -or $l -match '(?i)\brgba?\s*\(' -or $l -match '(?i)\bhsla?\s*\(\s*\d') { $lit += "$($fi.FullName.Substring($lUi.Length + 1)):$ln" }
            if (($l -replace '//.*$', '') -match '\bbrand\b') { $brandAt += $fi.FullName.Substring($lUi.Length + 1) }
        }
    }
    # the accent's users: the progress bars (Bars), links (App, MissionHeader, Fleet, FleetStats, Project), the tab marker
    # (MissionHeader), the Validating dot (Badges) -- each file's uses read in the detail line
    $allow = @('src\App.tsx', 'src\components\Bars.tsx', 'src\components\MissionHeader.tsx', 'src\components\Badges.tsx', 'src\pages\FleetPage.tsx', 'src\pages\FleetStatsPage.tsx', 'src\pages\ProjectPage.tsx')
    $brandFiles = @($brandAt | Sort-Object -Unique)
    $outside = @($brandFiles | Where-Object { $allow -notcontains $_ })
    $badges = [System.IO.File]::ReadAllText((Join-Path $lUi 'src\components\Badges.tsx'))
    $valOk = $badges -match 'Validating:\s*\{\s*tone:\s*"neutral",\s*dot:\s*"brand"\s*\}'
    $tw = [System.IO.File]::ReadAllText((Join-Path $lUi 'tailwind.config.js'))
    $twOk = ($tw -match '(?m)^\s*theme:\s*\{\s*\r?\n\s*colors:\s*\{') -and ($tw -notmatch '#[0-9a-fA-F]{3,8}\b')
    $d = "    tokens.css: $($blocks.Count) theme block(s) ($(($blocks | ForEach-Object { $_.sel + ' ' + $_.names.Count }) -join ', ')), each defining $($need -join ', '): $tokOk; accent token(s): $($accents -join ', ') (expect brand alone)`n"
    $d += "    hex / rgb() / hsl(<number>) literals in ui/src outside the token file: $($lit.Count)$(if ($lit.Count) { ' -- ' + (($lit | Select-Object -First 5) -join ', ') })`n"
    $named = if ($lNode) { $au2 = Invoke-W7Native -Exe $lNode.Source -Argv @((Join-Path $repoRoot 'tests\lam\wp7-ui-audit.mjs'), $lUi); try { @(((@($au2.out) -join "`n") | ConvertFrom-Json).colours.named) } catch { @('the audit did not run') } } else { @() }
    $d += "    named CSS colours in colour attributes, style keys and Tailwind arbitrary values (wp7-ui-audit; needs Node: $(if ($lNode) { 'read' } else { 'not read on this host' })): $($named.Count)$(if ($named.Count) { ' -- ' + (($named | Select-Object -First 4) -join '; ') })`n"
    $d += "    files using the accent: $($brandFiles -join ', '); outside the allowed roles: $($outside.Count)$(if ($outside.Count) { ' -- ' + ($outside -join ', ') })`n"
    $d += "    Validating = neutral tone with the accent dot (Badges.tsx STATE_TONES): $valOk; tailwind.config.js REPLACES the palette (theme.colors, not extend) and names no hex: $twOk`n"
    Check -Id 'L-10' -Title $t -Ok ($tokOk -and (($accents -join ',') -ceq 'brand') -and $lit.Count -eq 0 -and $named.Count -eq 0 -and $brandFiles.Count -gt 0 -and $outside.Count -eq 0 -and $valOk -and $twOk) -Detail $d
} } catch { Write-W7Threw 'L-10' $_ } }

$t = 'themes: light and dark by a toggle kept per browser and by prefers-color-scheme; dark text, borders and badges in contrast (both themes are read by L-12)'
if (Want 'L-11') { try { $why = Get-W7LSkip 'L-11' -Browser; if ($why) { Write-W7LSkip 'L-11' $t $why } else { $r = Get-W7LSpec 11; Check -Id 'L-11' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-11' $_ } }
$t = 'smoke: four routes at 1280x800, 1440x900, 1920x1080 in both themes -- no console error or warning, no horizontal overflow, Tab reaches the first interactive element; the seven error classes on Fleet'
if (Want 'L-12') { try { $why = Get-W7LSkip 'L-12' -Browser; if ($why) { Write-W7LSkip 'L-12' $t $why } else { $r = Get-W7LSpec 12; Check -Id 'L-12' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-12' $_ } }
$t = 'live: a line appended to a fixture feed reaches the Fleet card and the Project header within 2 s with no reload (SSE); the header as_of advances'
if (Want 'L-13') { try { $why = Get-W7LSkip 'L-13' -Browser; if ($why) { Write-W7LSkip 'L-13' $t $why } else { $r = Get-W7LSpec 13; Check -Id 'L-13' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-13' $_ } }
$t = 'rejections visible: rejected lines (count, reasons, seq or line), seq gaps and unknown kinds on the Project overview, findable at 1440x900 without scrolling past the Errors panel'
if (Want 'L-14') { try { $why = Get-W7LSkip 'L-14' -Browser; if ($why) { Write-W7LSkip 'L-14' $t $why } else { $r = Get-W7LSpec 14; Check -Id 'L-14' -Title $t -Ok $r.ok -Detail $r.detail } } catch { Write-W7Threw 'L-14' $_ } }

$t = 'bundle: the chunk / and /missions/:id load holds no Recharts; no source maps in dist/; no file under ui/ names a host word; the fixture mission names generic'
if (Want 'L-15') { try { $why = Get-W7LSkip 'L-15'; if ($why) { Write-W7LSkip 'L-15' $t $why } else {
    $idx = Join-Path $lDist 'index.html'
    $html = if (Test-Path -LiteralPath $idx) { [System.IO.File]::ReadAllText($idx) } else { '' }
    $entry = @([regex]::Matches($html, '(?:src|href)="/assets/([^"]+\.js)"') | ForEach-Object { $_.Groups[1].Value })
    $stat = @($entry)
    foreach ($e in $entry) { $tx = [System.IO.File]::ReadAllText((Join-Path $lDist "assets\$e")); $stat += @([regex]::Matches($tx, '(?:^|[;}\s])import\s*(?:[\w$*{},\s]+?from\s*)?"\./([^"]+\.js)"') | ForEach-Object { $_.Groups[1].Value }) }
    $stat = @($stat | Sort-Object -Unique)
    $mark = 'recharts-wrapper'
    $inEntry = @($stat | Where-Object { [System.IO.File]::ReadAllText((Join-Path $lDist "assets\$_")).Contains($mark) })
    $js = @(Get-ChildItem -LiteralPath (Join-Path $lDist 'assets') -Filter '*.js' -File -ErrorAction SilentlyContinue)
    $holders = @($js | Where-Object { [System.IO.File]::ReadAllText($_.FullName).Contains($mark) } | ForEach-Object { $_.Name })
    $maps = @(Get-ChildItem -LiteralPath $lDist -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -eq '.map' -or ($_.Extension -in @('.js', '.css') -and [System.IO.File]::ReadAllText($_.FullName).Contains('sourceMappingURL')) } | ForEach-Object { $_.Name })
    $pats = @()
    if ($HardPatternFile) { $pats += @([System.IO.File]::ReadAllLines($HardPatternFile) | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }) }
    foreach ($v in @($env:COMPUTERNAME, $env:USERNAME, $env:USERPROFILE)) { if ($v -and $v.Length -ge 4) { $pats += $v } }
    $hidF = Join-Path $env:USERPROFILE '.vanguard\host-id'
    if (Test-Path -LiteralPath $hidF -PathType Leaf) { $pats += ([System.IO.File]::ReadAllText($hidF)).Trim() }
    $pats = @($pats | Sort-Object -Unique)
    $hits = @(); $nf = 0
    foreach ($fi in @(Get-W7UiText @('.'))) {
        $nf++
        $tx = [System.Text.Encoding]::UTF8.GetString([System.IO.File]::ReadAllBytes($fi.FullName))
        foreach ($p in $pats) { if ($tx.IndexOf($p, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) { $hits += "$($fi.FullName.Substring($lUi.Length + 1)): pattern #$([array]::IndexOf($pats, $p))" } }
    }
    $mids = @()
    foreach ($y in @('projects.yaml', 'errors.yaml', 'series.yaml')) { $mids += @([regex]::Matches([System.IO.File]::ReadAllText((Join-Path $repoRoot "tests\lam\fixtures\ui\$y")), "(?m)^\s*mission_id:\s*'?([^'\r\n]+)'?") | ForEach-Object { $_.Groups[1].Value.Trim() }) }
    $notGeneric = @($mids | Where-Object { $_ -notmatch '^m-[a-z0-9]+$' })
    $d = "    dist\index.html loads $($entry -join ', '); with its static imports: $($stat -join ', '); holding '$mark': $($inEntry.Count) (expect 0); the chunk(s) that do: $($holders -join ', ') (expect at least one, loaded lazily)`n"
    $d += "    source maps in dist (*.map, sourceMappingURL): $($maps.Count)$(if ($maps.Count) { ' -- ' + ($maps -join ', ') })`n"
    $d += "    host-word scan of ui\ ($nf file(s), node_modules and the smoke's leftovers excepted): $($pats.Count) pattern(s) ($(if ($HardPatternFile) { 'the file ' + $HardPatternFile + ' plus' } else { 'no pattern file given:' }) this host's computer name, user name, profile path, host-id); hits: $(if ($hits.Count) { $hits -join '; ' } else { '(none)' })`n"
    $d += "    fixture mission ids ($($mids.Count)): $($mids -join ', '); not of the generic form m-<word>: $($notGeneric.Count)`n"
    Check -Id 'L-15' -Title $t -Ok ($lBuilt -and $entry.Count -ge 1 -and $inEntry.Count -eq 0 -and $holders.Count -ge 1 -and $maps.Count -eq 0 -and $pats.Count -gt 0 -and $nf -ge 20 -and $hits.Count -eq 0 -and $mids.Count -ge 8 -and $notGeneric.Count -eq 0) -Detail $d
} } catch { Write-W7Threw 'L-15' $_ } }

$t = 'screenshots, frozen clock: npm run screenshots renders the six counterparts of the look reference at 1440x900; two runs minutes apart are byte-equal'
if (Want 'L-16') { try { $why = Get-W7LSkip 'L-16' -Browser; if ($why) { Write-W7LSkip 'L-16' $t $why } else {
    $names = @('01-fleet.png', '02-project.png', '03-stats.png', '04-fleet-stats.png', '05-project.png', '06-fleet-dark.png')
    $rows = @(); $allOk = $true
    foreach ($n in $names) {
        $a = Join-Path $lShot1 $n; $b = Join-Path $lShot2 $n
        $ha = Get-W7Sha $a; $hb = Get-W7Sha $b
        $dim = ''
        if ($ha) { $by = [System.IO.File]::ReadAllBytes($a); $w = ([int]$by[16] -shl 24) -bor ([int]$by[17] -shl 16) -bor ([int]$by[18] -shl 8) -bor [int]$by[19]; $h = ([int]$by[20] -shl 24) -bor ([int]$by[21] -shl 16) -bor ([int]$by[22] -shl 8) -bor [int]$by[23]; $dim = "${w}x$h" }
        $ok = $ha -and ($ha -ceq $hb) -and ($dim -eq '1440x900')
        if (-not $ok) { $allOk = $false }
        $rows += "      $n $dim run1 $(if ($ha) { $ha.Substring(0, 16) } else { '(absent)' }) run2 $(if ($hb) { $hb.Substring(0, 16) } else { '(absent)' }) -> $(if ($ok) { 'equal' } else { 'NOT EQUAL / absent / wrong size' })"
    }
    $extra = @(@(Get-ChildItem -LiteralPath $lShot1 -File -ErrorAction SilentlyContinue | ForEach-Object { $_.Name }) | Where-Object { $names -notcontains $_ })
    $d = "    npm run screenshots twice, $lShotGap s apart (expect >= 120): run 2 exit $($s2.code)`n" + ($rows -join "`n") + "`n    other files written: $($extra.Count)`n"
    Check -Id 'L-16' -Title $t -Ok ($allOk -and $lShotGap -ge 120 -and $extra.Count -eq 0) -Detail $d
} } catch { Write-W7Threw 'L-16' $_ } }
if ($lWant.Count -and -not $KeepFixture) { Remove-Item -LiteralPath $lRoot -Recurse -Force -ErrorAction SilentlyContinue }
} catch { Write-W7TopThrew 'region 1 of 4, the V and L members' $_ }

$pFree = @('U-19', 'U-20', 'U-22', 'U-23', 'U-24', 'U-26', 'U-27', 'U-28', 'U-29', 'U-30', 'U-31', 'U-32', 'U-33', 'U-34', 'U-35', 'U-36', 'U-37', 'U-38',
           'U-39', 'U-40', 'U-41', 'U-42', 'U-43', 'U-44', 'U-45', 'U-46', 'U-47', 'U-48', 'U-49', 'U-53', 'U-54')
try {   # TOP-LEVEL REGION 2 of 4: the P members (Write-W7TopThrew)
# =================================================================================================
# THE 1.1.0 DASHBOARD PATCH (RELEASE-4 S1, group P; s1-falsifiers.md and its amendment 1) -- the members that need no U
# fixture. They read tests\lam\fixtures\real-feed (F-P0: two feeds of a real 1.1.0 upgrade, neutralised) through
# tests\lam\wp7-real-feed.py -- which never writes the fixture: a plant goes into its per-run home's own copy -- and the
# dashboard through its Playwright specs ui\tests\uNN.spec.ts, one file per browser member, skipped by name as the
# L-members are. Each member's title names its F-id and its register row. ($pFree stands above the region: the -Only test
# after it reads it.)
# =================================================================================================
# U-25 reads the real-feed home and the browser here and the fixture's writer below; its folder is made here all the same
# (UI-2 S2: so do U-50..U-52, whose hook and installer halves run in the U fixture and whose API and browser halves use this folder)
$pAny = @($pFree + @('U-25', 'U-50', 'U-51', 'U-52') | Where-Object { Want $_ }).Count -gt 0
$pRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('p7' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$pPy = Join-Path $repoRoot 'tools\ui\.venv\Scripts\python.exe'
$pReader = Join-Path $repoRoot 'tests\lam\wp7-real-feed.py'
$pFix = Join-Path $repoRoot 'tests\lam\fixtures\real-feed'
$pClosed = @('passed', 'active', 'pending', 'withdrawn')
if ($pAny) { New-Item -ItemType Directory -Path $pRoot -Force | Out-Null; Write-Host "p-root    : $pRoot" }
function Invoke-W7Reader { param([string[]]$Argv)
    $r = Invoke-W7Native -Exe $pPy -Argv (@('-I', $pReader) + $Argv) -Env @{ PYTHONDONTWRITEBYTECODE = '1'; VANGUARD_HOME = $null; VANGUARD_UI_DIST = $null }
    $o = $null; try { $o = (@($r.out) -join "`n") | ConvertFrom-Json } catch { $o = $null }
    return [pscustomobject]@{ code = $r.code; obj = $o; tail = (@($r.out) | Select-Object -Last 3) -join ' | ' }
}
function Get-W7RealFeed { param([string]$Name)
    $res = New-Object System.Collections.Generic.List[object]
    foreach ($ln in ([System.IO.File]::ReadAllText((Join-Path $pFix $Name)) -split "`n")) { if ($ln -eq '') { continue }; $o = $null; try { $o = $ln | ConvertFrom-Json } catch { }; [void]$res.Add([pscustomobject]@{ raw = $ln; obj = $o }) }
    return ,$res
}
# THE SERVICE's INTERPRETER (RELEASE-4 S3 F-P1-fix; S2's P-1): U-19 and U-22 read the real-feed fixture through the service's
# own reader, and U-30 runs tools\ui\vanguard.cmd -- all three on tools\ui\.venv's python.exe. A project installed with
# -SkipPythonSet has none: those members SKIP BY NAME there (counted, never passed), and run wherever it stands.
$pNoPy = if (Test-Path -LiteralPath $pPy -PathType Leaf) { $null } else { "no tools\ui\.venv\Scripts\python.exe in this checkout (a project installed with -SkipPythonSet: the Python set is not installed), so the service's interpreter cannot run" }

# U-19 -- F-P1b (register row 497, W-1): the milestone status enum closed to four values by an additive amendment
if ((Want 'U-19') -and $pNoPy) { Check -Id 'U-19' -Title 'F-P1b (row 497): the schema closes milestones.*.status to passed/active/pending/withdrawn by an additive 1.1 amendment (SS14 too); 1.0 lines and every fixture line still validate' -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $pNoPy" }
elseif (Want 'U-19') { try {
    $d = ''
    $sch = [System.IO.File]::ReadAllText($schemaPath) | ConvertFrom-Json
    # the block: a mission_snapshot of schema_version other than 1.0 has every milestones entry's status in the enum
    $enum = $null
    foreach ($blk in @($sch.allOf)) {
        if (-not (Get-W7Has $blk 'if') -or -not (Get-W7Has $blk.if 'properties') -or -not (Get-W7Has $blk.if.properties 'kind')) { continue }
        if ([string]$blk.if.properties.kind.const -cne 'mission_snapshot') { continue }
        try { $e = $blk.then.properties.payload.properties.milestones.additionalProperties.properties.status.enum; if ($e) { $enum = @($e) } } catch { }
    }
    $enumOk = ($null -ne $enum) -and ((@($enum | Sort-Object) -join ',') -ceq (@($pClosed | Sort-Object) -join ','))
    $d += "    schema: a mission_snapshot block closing milestones.*.status: $(if ($enum) { '[' + ($enum -join ', ') + ']' } else { '(none)' }) (expect exactly $($pClosed -join ', ')) -> $enumOk`n"
    # 1.1 OR A LATER MINOR (UI-2 S1 A-2 added kind subagent_stop at 1.2, additively): the amendment stands in every later one
    $idOk = ([string]$sch.'$id') -cmatch '/mission-event/1\.([1-9]|[1-9][0-9]+)$'
    $libText = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'tools\evidence-hooks-next\hooks\lib\evidence-common.ps1'))
    $emitOk = $libText -cmatch "\`$script:MissionEventSchemaVersion = '1\.([1-9]|[1-9][0-9]+)'"
    $es = [System.IO.File]::ReadAllLines((Join-Path $repoRoot 'docs\framework\expanded-schemas.md'))
    $svRow = @($es | Where-Object { $_.StartsWith('| `schema_version` |') -and $_.Contains('"1.1"') })
    $msRow = @($es | Where-Object { $_.StartsWith('| `mission_snapshot` |') })
    $docOk = ($svRow.Count -eq 1) -and ($msRow.Count -eq 1) -and (@($pClosed | Where-Object { -not $msRow[0].Contains('`' + $_ + '`') }).Count -eq 0) -and $msRow[0].Contains('`done`')
    $d += "    the schema's `$id ends /mission-event/1.1 or a later minor: $idOk; the emitter stamps schema_version 1.1 or a later minor: $emitOk; SS14 names 1.1 and the four values (and done -> passed): $docOk`n"
    # planted lines (in this run's own folder): the fixture's root snapshot as 1.1 with M-1 'done' / 'withdrawn', and as cut
    $base = (Get-W7RealFeed 'root.events.jsonl') | Where-Object { $_.obj.kind -ceq 'mission_snapshot' } | Select-Object -First 1
    # (a 1.1 line as the cured writer writes it: every other milestone's done read as passed; then M-1 carries the word tried)
    $mk = { param([string]$Ver, [string]$St) $o = $base.raw | ConvertFrom-Json; $o.schema_version = $Ver
        foreach ($pp in @($o.payload.milestones.PSObject.Properties)) { if ($pp.Value.status -ceq 'done') { $pp.Value.status = 'passed' } }
        $o.payload.milestones.'M-1'.status = $St; ($o | ConvertTo-Json -Compress -Depth 12) }
    $plants = [ordered]@{ '1.1 done (must be rejected)' = @((& $mk '1.1' 'done'), $false); '1.1 withdrawn (must validate)' = @((& $mk '1.1' 'withdrawn'), $true)
                          '1.1 passed (must validate)' = @((& $mk '1.1' 'passed'), $true); '1.0 done, the fixture as cut (must validate)' = @($base.raw, $true) }
    $pl = Join-Path $pRoot 'u19-plants.jsonl'
    Write-W7File $pl ((@($plants.Values | ForEach-Object { $_[0] }) -join "`n") + "`n")
    $svc = Invoke-W7Reader @('validate', $pl)
    $svcErr = @(); if ($svc.obj) { $svcErr = @($svc.obj.files.'u19-plants.jsonl'.errors) }
    $plOk = $true; $k = 0
    foreach ($name in $plants.Keys) {
        $k++
        $w7 = -not (Test-W7Line ([pscustomobject]@{ raw = $plants[$name][0]; obj = ($plants[$name][0] | ConvertFrom-Json) }))
        $sv = -not (@($svcErr | Where-Object { [int]$_[0] -eq $k }).Count)
        $good = ($w7 -eq $plants[$name][1]) -and ($sv -eq $plants[$name][1]) -and ($null -ne $svc.obj)
        $d += "    planted $name : WP-7's validator $(if ($w7) { 'accepts' } else { 'rejects' }), the service's $(if ($null -eq $svc.obj) { '(did not run: ' + $svc.tail + ')' } elseif ($sv) { 'accepts' } else { 'rejects' }) -> $good`n"
        $plOk = $plOk -and $good
    }
    # every line of the synthetic fixture feeds (the four p.jsonl plants aside) and of the real-feed fixture still validates
    $bad = @(); $n = 0
    foreach ($ff in @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'tests\lam\fixtures\ui') -Filter '*.jsonl' -File) + @(Get-ChildItem -LiteralPath $pFix -Filter '*.jsonl' -File)) {
        $ln = 0
        foreach ($raw in ([System.IO.File]::ReadAllText($ff.FullName) -split "`n")) {
            if ($raw -eq '') { continue }; $ln++
            if ($ff.Name -eq 'p.jsonl' -and $ff.DirectoryName -like '*\ui' -and $ln -ge 9 -and $ln -le 12) { continue }
            $n++; $o = $null; try { $o = $raw | ConvertFrom-Json } catch { }
            $why = Test-W7Line ([pscustomobject]@{ raw = $raw; obj = $o }); if ($why) { $bad += "$($ff.Name):$ln $why" }
        }
    }
    $d += "    the synthetic fixture feeds and the real-feed fixture: $n line(s), $($bad.Count) failing$(if ($bad.Count) { ' -- ' + (($bad | Select-Object -First 3) -join '; ') })`n"
    Check -Id 'U-19' -Title 'F-P1b (row 497): the schema closes milestones.*.status to passed/active/pending/withdrawn by an additive 1.1 amendment (SS14 too); 1.0 lines and every fixture line still validate' `
          -Ok ($enumOk -and $idOk -and $emitOk -and $docOk -and $plOk -and $bad.Count -eq 0) -Detail $d
} catch { Write-W7Threw 'U-19' $_ } }

# THE P BROWSER MEMBERS (U-20, U-24, U-25, U-26): ONE Playwright run of ui\tests\uNN.spec.ts for the wanted ones, against a
# ui\dist built from this checkout's source (the L block's build when it ran, else built here); each reads its own spec
# file's tests from the JSON report. Without Node, the dashboard's source or the pinned browser: SKIPPED BY NAME, as L.
# UI-2 S2 (group B): THE SMOKE FIXTURE of U-39..U-49 -- LAM_SMOKE_ROOT when it names a built smoke mission, else one built
# here (tools\lam\build-smoke-mission.ps1 into the run's own folder), then replayed into a feed by tests\lam\wp7-smoke-feed.ps1
# (this tree's snapshot writer over each commit). The browser halves read the replay through W7_SMOKE_FEED.
$gIds = @('U-39', 'U-40', 'U-41', 'U-42', 'U-43', 'U-44', 'U-45', 'U-46', 'U-47', 'U-48', 'U-49')
$gSmokeRoot = $null; $gSmokeFeed = $null; $gWhy = $null
if (@($gIds | Where-Object { Want $_ }).Count -and -not $pNoPy) {
    try {
        if ($env:LAM_SMOKE_ROOT -and (Test-Path -LiteralPath (Join-Path $env:LAM_SMOKE_ROOT '.mission\mission.yaml') -PathType Leaf)) { $gSmokeRoot = $env:LAM_SMOKE_ROOT }
        else {
            $gSmokeRoot = Join-Path $pRoot 'smoke\lam-smoke'
            $gB = Invoke-W7Native -Exe (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') -Argv @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $repoRoot 'tools\lam\build-smoke-mission.ps1'), '-SmokeRoot', $gSmokeRoot)
            if ($gB.code -ne 0) { $gWhy = 'the smoke mission could not be built: ' + ((@($gB.out) | Select-Object -Last 2) -join ' | ') }
        }
        if (-not $gWhy) {
            $gSmokeFeed = Join-Path $pRoot 'smoke.events.jsonl'
            $gR = Invoke-W7Native -Exe (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') -Argv @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $repoRoot 'tests\lam\wp7-smoke-feed.ps1'), '-SmokeRoot', $gSmokeRoot, '-Out', $gSmokeFeed)
            if ($gR.code -ne 0 -or -not (Test-Path -LiteralPath $gSmokeFeed -PathType Leaf)) { $gWhy = 'the smoke replay failed: ' + ((@($gR.out) | Select-Object -Last 2) -join ' | '); $gSmokeFeed = $null }
            else { Write-Host "g-smoke   : $gSmokeRoot -> $gSmokeFeed ($((@($gR.out) -join '').Trim()))" }
        }
    } catch { $gWhy = 'the smoke fixture threw: ' + $_.Exception.Message }
}
$pBrowserIds = @(20, 24, 25, 26, 35, 38, 41, 43, 45, 47, 48, 49, 50)
$pSpecs = @($pBrowserIds | Where-Object { Want "U-$_" })
$pCases = @{}; $pWhy = $null; $pPwOut = ''
if ($pSpecs.Count) {
    $pUi = Join-Path $repoRoot 'ui'
    $pNode = Get-Command 'node.exe' -ErrorAction SilentlyContinue
    if (-not (Test-Path -LiteralPath (Join-Path $pUi 'package.json') -PathType Leaf)) { $pWhy = "the dashboard's source ui\package.json is not in this checkout (an installed framework ships ui\dist only; ADR-045)" }
    elseif (-not $pNode) { $pWhy = 'node is not on PATH on this host (a customer never needs Node; ADR-045)' }
    else {
        $pNpm = { param([string[]]$A) Invoke-W7Native -Exe 'cmd.exe' -Argv (@('/d', '/c', 'npm') + $A) -Cwd $pUi -Env @{ npm_config_update_notifier = 'false'; npm_config_audit = 'false'; npm_config_fund = 'false' } }
        if (-not (Test-Path -LiteralPath (Join-Path $pUi 'node_modules'))) { $null = & $pNpm @('ci', '--offline') }
        $pB = & $pNpm @('run', 'build')
        $pEx = Invoke-W7Native -Exe $pNode.Source -Argv @('-e', "process.stdout.write(require('@playwright/test').chromium.executablePath())") -Cwd $pUi
        $pBrowser = if ($pEx.code -eq 0 -and (Test-Path -LiteralPath ((@($pEx.out) -join '').Trim()))) { (@($pEx.out) -join '').Trim() } else { $null }
        if ($pB.code -ne 0) { $pWhy = $null; $pPwOut = 'the build failed: ' + ((@($pB.out) | Select-Object -Last 4) -join ' | ') }
        elseif (-not $pBrowser) { $pWhy = "the Playwright chromium build pinned by ui\package-lock.json is not installed on this host" }
        else {
            $pwJson = Join-Path $pRoot 'pw.json'
            $pwArgv = @((Join-Path $pUi 'node_modules\@playwright\test\cli.js'), 'test') + @($pSpecs | ForEach-Object { 'tests/u{0:00}.spec.ts' -f $_ })
            $pw = Invoke-W7Native -Exe $pNode.Source -Argv $pwArgv -Cwd $pUi -Env @{ PLAYWRIGHT_JSON_OUTPUT_NAME = $pwJson; FORCE_COLOR = '0'; CI = '1'; W7_SMOKE_FEED = $gSmokeFeed }
            $pPwOut = "playwright exit $($pw.code); $(@($pw.out | Where-Object { $_ -match '\d+ (passed|failed|flaky|skipped)' }) -join '; ')"
            Write-Host "p-browser : $pPwOut"
            if (Test-Path -LiteralPath $pwJson -PathType Leaf) {
                $rep = [System.IO.File]::ReadAllText($pwJson) | ConvertFrom-Json
                $pWalk = $null
                $pWalk = { param($s, [string]$File)
                    $f = if ($s.file) { [string]$s.file } else { $File }
                    foreach ($sp in @($s.specs)) { if (-not $sp) { continue }
                        foreach ($t in @($sp.tests)) {
                            $res = @($t.results | Select-Object -Last 1)
                            $msg = if ($res -and $res[0].error) { ([string]$res[0].error.message -split "`n" | Select-Object -First 3) -join ' ' } else { '' }
                            if ([string]$f -match 'u(\d\d)\.spec\.ts') { $n = [int]$Matches[1]; if (-not $pCases.ContainsKey($n)) { $pCases[$n] = @() }; $pCases[$n] += [pscustomobject]@{ name = $sp.title; outcome = [string]$t.status; msg = ($msg -replace '\x1b\[[0-9;]*m', '') } }
                        }
                    }
                    foreach ($c in @($s.suites)) { if ($c) { & $pWalk $c $f } }
                }
                foreach ($s in @($rep.suites)) { & $pWalk $s '' }
            }
        }
    }
}
function Get-W7PSpec { param([int]$N)
    $cs = @(); if ($pCases.ContainsKey($N)) { $cs = @($pCases[$N]) }
    $pass = @($cs | Where-Object { $_.outcome -eq 'expected' }).Count
    $d = "    playwright ui\tests\u{0:00}.spec.ts over the real-feed home: {1} of {2} test(s) passed$(if (-not $cs.Count) { ' (' + $pPwOut + ')' })`n" -f $N, $pass, $cs.Count
    foreach ($c in $cs) { $d += "      [$(if ($c.outcome -eq 'expected') { 'passed' } else { $c.outcome })] $($c.name)$(if ($c.msg) { ' -- ' + $c.msg })`n" }
    return [pscustomobject]@{ ok = ($cs.Count -gt 0 -and $pass -eq $cs.Count); detail = $d }
}

# U-20 -- F-P1c (register row 497, W-1): over the real-feed fixture the service and the Project screen read 123 passed /
# 0 active / 0 pending / 1 withdrawn, progress 123/123, elapsed computed only where the feed carries both bounds, and the
# elapsed-per-milestone and slowest-milestone runs leave the withdrawn out and call no passed milestone "in progress"
if (Want 'U-20') { try {
    $t20 = 'F-P1c (row 497): over the real-feed fixture the Project screen reads 123 passed / 0 active / 0 pending / 1 withdrawn, progress 123/123, elapsed only where both bounds are carried; the slowest-milestone runs leave the withdrawn out'
    if ($pWhy) { Check -Id 'U-20' -Title $t20 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $pWhy" } else {
    $d = ''
    $a = Invoke-W7Reader @('api', (Join-Path $pRoot 'u20'))
    $m = if ($a.obj) { $a.obj.mission } else { $null }
    $mp = if ($m) { $m.milestone_progress } else { $null }
    $rows = if ($m) { @($m.milestones) } else { @() }
    $cnt = { param($st) @($rows | Where-Object { $_.status -ceq $st }).Count }
    $figOk = $mp -and ($mp.of -eq 124) -and ($mp.passed -eq 123) -and ($mp.active -eq 0) -and ($mp.pending -eq 0) -and ($mp.withdrawn -eq 1) -and ([double]$mp.progress -eq 1.0) -and
             ($mp.progress_numerator -eq 123) -and ($mp.progress_denominator -eq 123)
    $d += "    /api/missions/{id} milestone_progress: $(if ($mp) { "of $($mp.of), passed $($mp.passed), active $($mp.active), pending $($mp.pending), withdrawn $($mp.withdrawn), progress $($mp.progress) = $($mp.progress_numerator)/$($mp.progress_denominator) (legacy: complete $($mp.complete), planned $($mp.planned))" } else { '(no answer: ' + $a.tail + ')' }) -> $figOk`n"
    $rowOk = ($rows.Count -eq 124) -and ((& $cnt 'passed') -eq 123) -and ((& $cnt 'withdrawn') -eq 1) -and (@($rows | Where-Object { $pClosed -cnotcontains $_.status }).Count -eq 0)
    $bounds = @($rows | Where-Object { $null -ne $_.elapsed_s }).Count
    $d += "    milestones[]: $($rows.Count) row(s), passed $(& $cnt 'passed'), withdrawn $(& $cnt 'withdrawn'), outside the closed set $(@($rows | Where-Object { $pClosed -cnotcontains $_.status }).Count); rows with an elapsed (the feed carries no started_ts/done_ts): $bounds (expect 0) -> $($rowOk -and $bounds -eq 0)`n"
    $runs = @(); $slow = @()
    if ($a.obj) {
        $runs = @($a.obj.stats.stats.elapsed_per_milestone.value); $slow = @($a.obj.missions.fleet_stats.slowest_milestones.value)
    }
    $withdrawnIds = @($rows | Where-Object { $_.status -ceq 'withdrawn' } | ForEach-Object { $_.id })
    $passedIds = @($rows | Where-Object { $_.status -ceq 'passed' } | ForEach-Object { $_.id })
    $runBad = @(@($runs) + @($slow) | Where-Object { ($withdrawnIds -contains $_.milestone) -or (($passedIds -contains $_.milestone) -and -not $_.closed) })
    $runOk = ($null -ne $a.obj) -and ($null -ne $a.obj.stats.stats) -and ($runBad.Count -eq 0)
    $d += "    elapsed_per_milestone runs: $(@($runs).Count), slowest_milestones runs: $(@($slow).Count); a withdrawn milestone's run, or a passed milestone's run left open ('In progress'): $($runBad.Count)$(if ($runBad.Count) { ' -- ' + ((@($runBad) | ForEach-Object { "$($_.milestone) closed $($_.closed)" }) -join '; ') }) -> $runOk`n"
    # the fixture never names the withdrawn milestone current, so a run for it is planted (the home's copy only): two 1.1
    # snapshots, current_milestone M-46 then the feed's own -- the withdrawn run must be in neither chart's runs
    $aw = Invoke-W7Reader @('api', (Join-Path $pRoot 'u20w'), '--plant-run', 'M-46')
    $runsW = if ($aw.obj) { @($aw.obj.stats.stats.elapsed_per_milestone.value) } else { @() }
    $slowW = if ($aw.obj) { @($aw.obj.missions.fleet_stats.slowest_milestones.value) } else { @() }
    $cur46 = if ($aw.obj) { @($aw.obj.mission.milestones | Where-Object { $_.id -ceq 'M-46' })[0].status } else { $null }
    $w46 = @(@($runsW) + @($slowW) | Where-Object { $_.milestone -ceq 'M-46' })
    $p123 = @(@($runsW) + @($slowW) | Where-Object { $_.milestone -ceq 'M-123' -and -not $_.closed })
    $wOk = ($null -ne $aw.obj) -and ($cur46 -ceq 'withdrawn') -and ($w46.Count -eq 0) -and ($p123.Count -eq 0) -and (@($runsW | Where-Object { $_.milestone -ceq 'M-123' }).Count -ge 1)
    $d += "    a current_milestone run planted for the withdrawn M-46 (status $cur46): runs naming M-46 in elapsed_per_milestone + slowest_milestones $($w46.Count) (expect 0); M-123 runs left open $($p123.Count) (expect 0); M-123 runs $(@($runsW | Where-Object { $_.milestone -ceq 'M-123' }).Count) (expect >= 1) -> $wOk$(if ($null -eq $aw.obj) { ' -- no answer: ' + $aw.tail })`n"
    $runOk = $runOk -and $wOk
    $sp = Get-W7PSpec 20
    $d += $sp.detail
    Check -Id 'U-20' -Title $t20 -Ok ($figOk -and $rowOk -and $bounds -eq 0 -and $runOk -and $sp.ok) -Detail $d
    } } catch { Write-W7Threw 'U-20' $_ } }

# U-22 -- F-P2b as amended (register row 500, W-4): the service's open-session count over the real-feed fixture includes the
# session whose session_start is at seq 38 of the worktree feed (no session_stop: the fixture as cut, the RED half), and
# excludes it once a session_stop for its id is planted in the home's own copy (the GREEN half) -- by position, not by id
if ((Want 'U-22') -and $pNoPy) { Check -Id 'U-22' -Title 'F-P2b (row 500): the service''s open-session count over the real-feed fixture includes the seq-38 session as cut, and excludes it once a session_stop for it is planted in the home''s copy' -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $pNoPy" }
elseif (Want 'U-22') { try {
    $d = ''
    $wt = Get-W7RealFeed 'wt-ui-1.events.jsonl'
    $s38 = @($wt | Where-Object { $_.obj.seq -eq 38 -and $_.obj.kind -ceq 'session_start' })
    $sid = if ($s38.Count) { [string]$s38[0].obj.payload.session_id } else { $null }
    $stopsInFix = @($wt | Where-Object { $_.obj.kind -ceq 'session_stop' -and $_.obj.payload.session_id -ceq $sid }).Count
    $d += "    the fixture: seq 38 is a session_start: $($null -ne $sid); session_stop lines for its session in the fixture: $stopsInFix (expect 0)`n"
    $read = { param([string]$Tag, [string[]]$Plants)
        $r = Invoke-W7Reader (@('api', (Join-Path $pRoot $Tag)) + $Plants)
        if (-not $r.obj) { return [pscustomobject]@{ ok = $false; text = '(no answer: ' + $r.tail + ')'; has = $null } }
        $card = @($r.obj.missions.missions | Where-Object { $_.mission_id -ceq $r.obj.mission_id })[0]
        $live = @($r.obj.mission.live.sessions | ForEach-Object { [string]$_.session_id })
        return [pscustomobject]@{ ok = $true; has = ($live -contains $sid); n = $card.open.sessions; fleet = $r.obj.missions.fleet.active_sessions.value
                                  text = "card open sessions $($card.open.sessions), fleet active sessions $($r.obj.missions.fleet.active_sessions.value), live panel holds the seq-38 session: $($live -contains $sid)"; planted = $r.obj.stop_session }
    }
    $cut = & $read 'u22a' @()
    $pl = & $read 'u22b' @('--plant-stop')
    $redHalf = $cut.ok -and $cut.has -and ($cut.n -ge 1)
    $greenHalf = $pl.ok -and ($pl.planted -ceq $sid) -and (-not $pl.has) -and ($pl.n -eq ($cut.n - 1)) -and ($pl.fleet -eq ($cut.fleet - 1))
    $d += "    as cut: $($cut.text) -> includes it: $redHalf`n"
    $d += "    a session_stop for its id planted in the home's copy: $($pl.text) -> excludes it, the counts one lower: $greenHalf`n"
    Check -Id 'U-22' -Title 'F-P2b (row 500): the service''s open-session count over the real-feed fixture includes the seq-38 session as cut, and excludes it once a session_stop for it is planted in the home''s copy' `
          -Ok (($null -ne $sid) -and $stopsInFix -eq 0 -and $redHalf -and $greenHalf) -Detail $d
} catch { Write-W7Threw 'U-22' $_ } }

# U-23 -- F-P3 (register row 503; standing 147): U-17 names its basis and reads the schema file on the lock's fold-crlf-text
# basis -- it passes on an LF and on a CRLF checkout of the same tree, and a one-byte change still fails it. Read from U-17's
# own block in this file: the function it hashes $schemaPath with and the sha256 it pins, applied to three copies.
if (Want 'U-23') { try {
    $d = ''
    $self = [System.IO.File]::ReadAllText($PSCommandPath)
    $blk = [regex]::Match($self, "(?s)if \(Want 'U-17'\) \{ try \{(.*?)\} catch \{ Write-W7Threw 'U-17'")
    $fn = [regex]::Match($blk.Groups[1].Value, '\$schemaSha = (Get-W7[A-Za-z]+) \$schemaPath')
    $pin = [regex]::Match($blk.Groups[1].Value, "\`$schemaSha -ceq '([0-9a-f]{64})'")
    $named = $blk.Groups[1].Value.Contains('fold-crlf-text')
    $d += "    U-17's block: found $($blk.Success); hashes the schema with $(if ($fn.Success) { $fn.Groups[1].Value } else { '(no function found)' }); pins $(if ($pin.Success) { $pin.Groups[1].Value.Substring(0, 8) + '...' } else { '(no pin found)' }); names the fold-crlf-text basis: $named`n"
    $okC = $false
    if ($fn.Success -and $pin.Success) {
        $raw = [System.IO.File]::ReadAllBytes($schemaPath)
        $lf = [System.Text.Encoding]::UTF8.GetString($raw) -replace "`r`n", "`n"
        $copies = [ordered]@{ 'LF' = $lf; 'CRLF' = ($lf -replace "`n", "`r`n"); 'LF, one byte changed' = ($lf -replace '"title": "mission-event"', '"title": "mission-evenT"') }
        $want = @{ 'LF' = $true; 'CRLF' = $true; 'LF, one byte changed' = $false }
        $okC = $true
        foreach ($k in $copies.Keys) {
            $cp = Join-Path $pRoot ('u23-' + ($k -replace '[^A-Za-z]', '') + '.json')
            [System.IO.File]::WriteAllBytes($cp, [System.Text.Encoding]::UTF8.GetBytes($copies[$k]))
            $h = & $fn.Groups[1].Value $cp
            $hit = ($h -ceq $pin.Groups[1].Value)
            $d += "    the schema as a $k checkout holds it: U-17's reading $(if ($hit) { 'equals' } else { 'differs from' }) its pin (expect $(if ($want[$k]) { 'equals' } else { 'differs from' }))`n"
            $okC = $okC -and ($hit -eq $want[$k])
        }
    }
    Check -Id 'U-23' -Title 'F-P3 (row 503): U-17 names its basis and reads the schema on the lock''s fold-crlf-text basis -- an LF and a CRLF checkout both pass, a one-byte change still fails' `
          -Ok ($blk.Success -and $named -and $okC) -Detail $d
} catch { Write-W7Threw 'U-23' $_ } }

# U-24 -- F-P4 (register row 499, W-3): the PARTIAL caption names the field that fired -- partial: true -- then the
# manifest_state the line also carries, in that order; manifest_state PARTIAL alone names only itself; a finalization with
# neither fired shows no PARTIAL caption. The specimen: the worktree feed's dispatch_finalized lines with partial: true
# beside manifest_state FINALIZED (seq 37, 47, 69, 152; the service shows each dispatch's latest, seq 47 and 152).
if (Want 'U-24') { try {
    $t24 = 'F-P4 (row 499): the PARTIAL caption names the field that fired (partial: true), then manifest_state when carried, in that order; neither fired, no PARTIAL caption'
    if ($pWhy) { Check -Id 'U-24' -Title $t24 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $pWhy" } else {
    $d = ''
    $wt24 = Get-W7RealFeed 'wt-ui-1.events.jsonl'
    $spec = @($wt24 | Where-Object { $_.obj.kind -ceq 'dispatch_finalized' -and $_.obj.payload.partial -eq $true })
    $d += "    the specimen: dispatch_finalized with partial: true at seq $(@($spec | ForEach-Object { $_.obj.seq }) -join ', '), manifest_state $(@($spec | ForEach-Object { $_.obj.payload.manifest_state } | Sort-Object -Unique) -join ', ')`n"
    $a = Invoke-W7Reader @('api', (Join-Path $pRoot 'u24'), '--plant-finalized', 'w7-u24-state-only,false,PARTIAL', '--plant-finalized', 'w7-u24-neither,false,FINALIZED')
    $errs = if ($a.obj) { @($a.obj.mission.errors | Where-Object { $_.class -ceq 'partial_manifest' }) } else { @() }
    # RELEASE-5 reading 3, amendment 1, ruling (ag): after row 499's words, exactly and first, each caption carries group B's
    # suffix (RB-13) and nothing else -- " -- the manifest of session <id>, <n> capture gap(s)" -- with <n> the count on the
    # feed line the caption is for (each session's LATEST dispatch_finalized, as the service reads it, in the home's own copy
    # of the worktree feed, plants included) and the plural right: "1 capture gap", otherwise "capture gaps".
    $u24Last = [ordered]@{}
    $u24Feed = Join-Path $pRoot 'u24\wt-ui-1\.mission-runtime\telemetry\events.jsonl'
    if (Test-Path -LiteralPath $u24Feed -PathType Leaf) {
        foreach ($ln in [System.IO.File]::ReadAllLines($u24Feed)) { $o = $null; try { $o = $ln | ConvertFrom-Json } catch { }; if ($o -and ($o.kind -ceq 'dispatch_finalized')) { $u24Last[[string]$o.payload.dispatch_id] = $o } }
    }
    $u24Suffix = { param([string]$Sid)
        if (-not $u24Last.Contains($Sid)) { return $null }
        $gc = $u24Last[$Sid].payload.capture_gaps_count
        if ($null -eq $gc) { return $null }
        ' -- the manifest of session ' + $Sid + ', ' + [int]$gc + ' capture gap' + $(if ([int]$gc -eq 1) { '' } else { 's' }) }
    $real = @($errs | Where-Object { $_.detail -notmatch 'w7-u24' })
    # the real-feed sessions whose latest finalization fired partial: true over FINALIZED; each is the caption of exactly one
    $u24RealSids = @($u24Last.Keys | Where-Object { ($_ -notmatch 'w7-u24') -and ($u24Last[$_].payload.partial -eq $true) -and ([string]$u24Last[$_].payload.manifest_state -ceq 'FINALIZED') })
    $u24RealHit = @(foreach ($sid in $u24RealSids) {
        $sx = & $u24Suffix $sid
        if ($null -ne $sx) { @($real | Where-Object { $_.detail -cmatch ('^dispatch \S+ finalized with partial: true, manifest_state FINALIZED' + [regex]::Escape($sx) + '$') }).Count } else { 0 } })
    $realOk = ($real.Count -eq 2) -and ($u24RealSids.Count -eq 2) -and (@($u24RealHit | Where-Object { $_ -ne 1 }).Count -eq 0)
    foreach ($e in $real) { $d += "    real-feed dispatch: '$($e.detail)'`n" }
    $so = @($errs | Where-Object { $_.detail -match 'w7-u24-state-only' })
    $soSx = & $u24Suffix 'w7-u24-state-only'
    $soOk = ($so.Count -eq 1) -and ($null -ne $soSx) -and ($so[0].detail -ceq ('dispatch w7-u24-state-only finalized with manifest_state PARTIAL' + $soSx))
    $ne = @($errs | Where-Object { $_.detail -match 'w7-u24-neither' })
    $d += "    planted manifest_state PARTIAL, partial false: $(if ($so.Count) { "'" + $so[0].detail + "'" } else { '(no PARTIAL error)' }) -> $soOk`n"
    $d += "    planted neither fired (partial false, FINALIZED): PARTIAL errors for it $($ne.Count) (expect 0)$(if ($null -eq $a.obj) { ' -- no answer: ' + $a.tail })`n"
    $sp = Get-W7PSpec 24
    $d += $sp.detail
    Check -Id 'U-24' -Title $t24 -Ok (($spec.Count -ge 1) -and $realOk -and $soOk -and ($ne.Count -eq 0) -and ($null -ne $a.obj) -and $sp.ok) -Detail $d
    } } catch { Write-W7Threw 'U-24' $_ } }

# U-26 -- F-P5b (register row 502): the registry row is not the source of the name (a registry row is stale by design after a
# prune): a registry name planted in every row, different from the snapshot's, is shown nowhere -- the snapshot's is
if (Want 'U-26') { try {
    $t26 = 'F-P5b (row 502): the registry row is not the source of the mission name -- a planted registry name that differs from the snapshot''s is shown nowhere; the snapshot''s is'
    if ($pWhy) { Check -Id 'U-26' -Title $t26 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $pWhy" } else {
    $d = ''
    $a = Invoke-W7Reader @('api', (Join-Path $pRoot 'u26'), '--mission-name', 'Snapshot name', '--registry-name', 'Registry name')
    $card = if ($a.obj) { @($a.obj.missions.missions | Where-Object { $_.mission_id -ceq $a.obj.mission_id })[0] } else { $null }
    $apiOk = $card -and ($card.mission_name -ceq 'Snapshot name') -and ($a.obj.mission.mission_name -ceq 'Snapshot name')
    $d += "    API over a home whose registry rows say 'Registry name' and whose latest snapshot says 'Snapshot name': card mission_name '$(if ($card) { $card.mission_name })', project mission_name '$(if ($a.obj) { $a.obj.mission.mission_name })' -> $apiOk$(if ($null -eq $a.obj) { ' -- no answer: ' + $a.tail })`n"
    $sp = Get-W7PSpec 26
    $d += $sp.detail
    Check -Id 'U-26' -Title $t26 -Ok ($apiOk -and $sp.ok) -Detail $d
    } } catch { Write-W7Threw 'U-26' $_ } }

# U-27 -- F-P6 (register row 511): the release tree's .gitignore un-ignores ui/dist -- the line after /ui/dist/ reads
# !/ui/dist/ -- so a fresh repository holding that .gitignore does not ignore ui/dist/index.html (the public commit needs no
# --force add), while the other rules still hold. release.ps1's MEMBERS derivation is not touched: .gitignore is a member of
# the ZIP (release.ps1 excludes only ui/ but ui/dist, tools/ui/tests and .ts/.tsx/.map), so its one row's sha256 moves.
# THE RELEASE TREE's .gitignore IS NOT INSTALLED (manifest class AUTHORED; RELEASE-4 S3 F-P1-fix, S2's P-1): in an installed
# project -- framework.lock stands -- the .gitignore at the root is the project's own (mission init writes it), so the member
# SKIPS BY NAME there, and where no .gitignore stands; it reads the release tree's (the framework repository, the ZIP).
$u27Why = if (Test-Path -LiteralPath (Join-Path $repoRoot 'framework.lock') -PathType Leaf) { "this checkout is an installed project (framework.lock stands): its .gitignore is the project's own, and the release tree's .gitignore is not installed (manifest class AUTHORED)" }
          elseif (-not (Test-Path -LiteralPath (Join-Path $repoRoot '.gitignore') -PathType Leaf)) { "no .gitignore in this checkout: the release tree's .gitignore is not here" } else { $null }
if ((Want 'U-27') -and $u27Why) { Check -Id 'U-27' -Title 'F-P6 (row 511): the release tree''s .gitignore carries !/ui/dist/ after /ui/dist/; git check-ignore ui/dist/index.html exits 1 in a fresh repository holding it; the other rules hold' -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $u27Why" }
elseif (Want 'U-27') { try {
    $d = ''
    $gi = [System.IO.File]::ReadAllLines((Join-Path $repoRoot '.gitignore'))
    $at = [Array]::IndexOf($gi, '/ui/dist/')
    $next = if ($at -ge 0 -and ($at + 1) -lt $gi.Count) { $gi[$at + 1] } else { '(none)' }
    $lineOk = ($at -ge 0) -and ($next -ceq '!/ui/dist/')
    $d += "    .gitignore: /ui/dist/ at line $($at + 1); the line after it: '$next' (expect '!/ui/dist/') -> $lineOk`n"
    $g27 = Join-Path $pRoot 'u27'
    New-Item -ItemType Directory -Path $g27 -Force | Out-Null
    $null = Invoke-W7Git $g27 @('init', '-q')
    Copy-Item -LiteralPath (Join-Path $repoRoot '.gitignore') -Destination (Join-Path $g27 '.gitignore')
    $ask = { param([string]$P) (Invoke-W7Git $g27 @('check-ignore', '-q', '--', $P)).code }
    $cDist = & $ask 'ui/dist/index.html'
    $cOther = @(@('dist/vanguard-collective-v1.2.0.zip', 'ui/node_modules/x/index.js', '.mission-runtime/telemetry/events.jsonl', 'ui/test-results/a.txt') | ForEach-Object { [pscustomobject]@{ p = $_; c = (& $ask $_) } })
    $otherOk = (@($cOther | Where-Object { $_.c -ne 0 }).Count -eq 0)
    $d += "    a fresh repository holding this .gitignore: check-ignore -q ui/dist/index.html exits $cDist (expect 1, not ignored); still ignored (exit 0): $(($cOther | ForEach-Object { "$($_.p) $($_.c)" }) -join '; ') -> $otherOk`n"
    Check -Id 'U-27' -Title 'F-P6 (row 511): the release tree''s .gitignore carries !/ui/dist/ after /ui/dist/; git check-ignore ui/dist/index.html exits 1 in a fresh repository holding it; the other rules hold' `
          -Ok ($lineOk -and $cDist -eq 1 -and $otherOk) -Detail $d
} catch { Write-W7Threw 'U-27' $_ } }

# U-28 -- F-P7a (register row 505 (e)): a fresh `mission init` leaves `git status --porcelain` showing nothing under
# .mission-runtime/ -- whatever the hooks and verbs later write there -- and the rule it writes is the one INSTALL.md names;
# `mission.ps1 register`, which writes "the ignore rule init writes", writes the same one
$pMission = Join-Path $repoRoot 'mission.ps1'
if (Want 'U-28') { try {
    $t28 = 'F-P7a (row 505 e): a fresh mission init leaves git status --porcelain showing nothing under .mission-runtime/, by the rule INSTALL.md names; register writes the same rule'
    if (-not (Test-Path -LiteralPath $pMission -PathType Leaf)) { Check -Id 'U-28' -Title $t28 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: mission.ps1 is not in this checkout (an installed framework; the release tree keeps it)" } else {
    $d = ''
    $h28 = Join-Path $pRoot 'u28h'
    $mk28 = { param([string]$Name) $p = Join-Path $pRoot $Name; New-Item -ItemType Directory -Path $p -Force | Out-Null; $null = Invoke-W7Git $p @('init', '-q'); $p }
    $p1 = & $mk28 'u28a'
    $i1 = Invoke-W7 -File $pMission -Argv @('init', '-Target', $p1) -Env @{ VANGUARD_HOME = $h28 }
    $giLine = @($i1.out | Where-Object { $_ -match '^mission\.ps1:   \.gitignore created: ' })
    $inst = [System.IO.File]::ReadAllLines((Join-Path $repoRoot 'INSTALL.md'))
    $instLine = @($inst | Where-Object { $_ -match '^mission\.ps1:   \.gitignore created: ' })
    $sameLine = ($giLine.Count -eq 1) -and ($instLine.Count -eq 1) -and ($giLine[0] -ceq $instLine[0])
    $rules = @([System.IO.File]::ReadAllLines((Join-Path $p1 '.gitignore')) | Where-Object { $_ -and -not $_.StartsWith('#') })
    $d += "    mission init (exit $($i1.code)) printed: $(if ($giLine.Count) { $giLine[0] } else { '(no .gitignore line)' })`n"
    $d += "    INSTALL.md section 7 says: $(if ($instLine.Count) { $instLine[0] } else { '(no such line)' }) -> the same line: $sameLine; the rules written: $($rules -join ', ')`n"
    # what the hooks and verbs write under the runtime plane, planted: none of it may reach the porcelain
    foreach ($rel in @('.mission-runtime\evidence\session-w7\log.jsonl', '.mission-runtime\lam\seats\s\HALT-W7.md', '.mission-runtime\halts\HALT-W7-2.md', '.mission-runtime\telemetry\events.jsonl')) {
        $fp = Join-Path $p1 $rel; if (-not (Test-Path -LiteralPath $fp)) { Write-W7File $fp "w7`n" }
    }
    $null = Invoke-W7Git $p1 @('add', '-A'); $null = Invoke-W7Git $p1 @('commit', '-q', '-m', 'w7: a fresh init')
    $por = @((Invoke-W7Git $p1 @('status', '--porcelain', '--untracked-files=all')).out | Where-Object { $_ -match '\.mission-runtime' })
    $tracked = @((Invoke-W7Git $p1 @('ls-files', '--', '.mission-runtime')).out | Where-Object { $_ })
    $porOk = ($i1.code -eq 0) -and ($por.Count -eq 0) -and ($tracked.Count -eq 0)
    $d += "    four files planted under .mission-runtime/ (evidence, lam, halts, telemetry), then git add -A: porcelain lines under it $($por.Count), tracked under it $($tracked.Count) (expect 0, 0)$(if ($por.Count) { ' -- ' + ($por -join '; ') }) -> $porOk`n"
    # register: a mission whose .gitignore is gone gets the same rule
    $p2 = & $mk28 'u28b'
    $i2 = Invoke-W7 -File $pMission -Argv @('init', '-Target', $p2) -Env @{ VANGUARD_HOME = $h28 }
    Remove-Item -LiteralPath (Join-Path $p2 '.gitignore') -Force
    $r2 = Invoke-W7 -File $pMission -Argv @('register', '-Target', $p2) -Env @{ VANGUARD_HOME = $h28 }
    $rules2 = @(if (Test-Path -LiteralPath (Join-Path $p2 '.gitignore')) { [System.IO.File]::ReadAllLines((Join-Path $p2 '.gitignore')) | Where-Object { $_ -and -not $_.StartsWith('#') } })
    $initRule = @($rules | Where-Object { $_ -like '*.mission-runtime*' })
    $regOk = ($r2.code -eq 0) -and ($initRule.Count -eq 1) -and ((@($rules2) -join ',') -ceq $initRule[0])
    $regText = (@($inst) -join "`n")
    $instReg = $regText.Contains('makes `.mission-runtime/telemetry/` and the ignore rule' + "`n" + '`' + $(if ($initRule.Count) { $initRule[0] } else { '?' }) + '`') -or $regText.Contains('makes `.mission-runtime/telemetry/` and the ignore rule `' + $(if ($initRule.Count) { $initRule[0] } else { '?' }) + '`')
    $d += "    register over a mission with no .gitignore (exit $($r2.code)): the rules written: $($rules2 -join ', ') (expect init's own, $($initRule -join ', ')); INSTALL.md's register sentence names that rule: $instReg -> $($regOk -and $instReg)`n"
    $ruleOk = ($initRule.Count -eq 1) -and ($initRule[0] -ceq '/.mission-runtime/')
    Check -Id 'U-28' -Title $t28 -Ok ($sameLine -and $porOk -and $regOk -and $instReg -and $ruleOk) -Detail $d
    } } catch { Write-W7Threw 'U-28' $_ } }

# U-29 -- F-P7b (register row 505 (f)): `mission.ps1 register` prints its registration in the words INSTALL.md gives it --
# the same line `mission init` prints for its own registration -- matched exactly, the id, the home and the folder aside.
# UI-3 (1.3.3) UC-21, register row 582: INSTALL.md gives two lines -- a mission made before the feed existed, registered on a
# host that already has its host-id (a row added, the feed folder made), and the same command run again (the row kept, the
# folder already there) -- and 1.3.2's line, which said "made" of a folder that stood, is matched by neither.
if (Want 'U-29') { try {
    $t29 = 'F-P7b (row 505 f; UI-3 UC-21, row 582): mission.ps1 register prints the registration lines INSTALL.md gives it, exactly (init''s own form) -- the first registration and the same command again, never "made" of a folder that stood'
    if (-not (Test-Path -LiteralPath $pMission -PathType Leaf)) { Check -Id 'U-29' -Title $t29 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: mission.ps1 is not in this checkout (an installed framework; the release tree keeps it)" } else {
    $d = ''
    $inst = [System.IO.File]::ReadAllLines((Join-Path $repoRoot 'INSTALL.md'))
    $doc = @($inst | Where-Object { $_ -match '^mission\.ps1: registered on this host: ' })
    $p29 = Join-Path $pRoot 'u29'
    New-Item -ItemType Directory -Path $p29 -Force | Out-Null; $null = Invoke-W7Git $p29 @('init', '-q')
    $h29 = Join-Path $pRoot 'u29h1'
    $null = Invoke-W7 -File $pMission -Argv @('init', '-Target', $p29) -Env @{ VANGUARD_HOME = $h29 }
    # a mission made before the feed existed: its feed folder taken away; a home the checkout has no row in yet, on a host
    # whose host-id is already made (the first home's, copied)
    Remove-Item -LiteralPath (Join-Path $p29 '.mission-runtime\telemetry') -Recurse -Force
    $hReg = Join-Path $pRoot 'u29h2'
    New-Item -ItemType Directory -Path $hReg -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $h29 'host-id') -Destination (Join-Path $hReg 'host-id')
    $r29 = Invoke-W7 -File $pMission -Argv @('register', '-Target', $p29) -Env @{ VANGUARD_HOME = $hReg }
    $r29b = Invoke-W7 -File $pMission -Argv @('register', '-Target', $p29) -Env @{ VANGUARD_HOME = $hReg }
    $okLine = $false
    $rxOf = { param([string]$Doc)
        '^' + [regex]::Escape($Doc).Replace([regex]::Escape('<id>'), '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}').Replace([regex]::Escape('C:\Users\<you>\.vanguard\'), [regex]::Escape($hReg + '\')).Replace([regex]::Escape('C:\work\my-project'), [regex]::Escape([System.IO.Path]::GetFullPath($p29).TrimEnd('\'))) + '$'
    }
    $got = @($r29.out | Where-Object { $_ -match '^mission\.ps1: registered on this host: ' })
    $gotB = @($r29b.out | Where-Object { $_ -match '^mission\.ps1: registered on this host: ' })
    if ($doc.Count -eq 2 -and $got.Count -eq 1 -and $gotB.Count -eq 1) { $okLine = ($got[0] -cmatch (& $rxOf $doc[0])) -and ($gotB[0] -cmatch (& $rxOf $doc[1])) }
    $d += "    INSTALL.md gives register the lines ($($doc.Count), expect 2): $($doc -join ' // ')`n"
    $d += "    mission.ps1 register (exit $($r29.code)) printed: $(if ($got.Count) { $got[0] } else { '(no registration line) ' + ((@($r29.out) | Select-Object -First 2) -join ' | ') })`n"
    $d += "    and again (exit $($r29b.code)): $(if ($gotB.Count) { $gotB[0] } else { '(no registration line) ' + ((@($r29b.out) | Select-Object -First 2) -join ' | ') })`n"
    Check -Id 'U-29' -Title $t29 -Ok ($r29.code -eq 0 -and $r29b.code -eq 0 -and $okLine) -Detail ($d + "    the exact text, the host id, the home and the folder aside: $okLine`n")
    } } catch { Write-W7Threw 'U-29' $_ } }

# U-30 -- F-P7c (register row 505 (g)): `vanguard ui --help` says what --host is in the 1.1.0 release notes' own words
# (SS 1): loopback only, 421 otherwise, --host reserved for the v2 hub. The help text is read through a FILE the command's
# stdout is redirected to (retrospective SS 5: never a pipe cut short), whitespace and rich's box rules folded. The release
# notes' words are a CONSTANT here (RELEASE-4 S3 F-P1-fix, S2's P-1): the notes are not installed into a project, so the
# member does not read them; vanguard.cmd runs on tools\ui\.venv's interpreter, so without one the member SKIPS BY NAME.
if ((Want 'U-30') -and $pNoPy) { Check -Id 'U-30' -Title 'F-P7c (row 505 g): vanguard ui --help says --host is loopback only, 421 otherwise, reserved for the v2 hub -- the 1.1.0 release notes'' words, held here as a constant' -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $pNoPy (tools\ui\vanguard.cmd runs on it)" }
elseif (Want 'U-30') { try {
    $d = ''
    $hf = Join-Path $pRoot 'u30-help.txt'
    $vc = Join-Path $repoRoot 'tools\ui\vanguard.cmd'
    $savedC = $env:COLUMNS; $env:COLUMNS = '200'
    try { $pr = Start-Process -FilePath 'cmd.exe' -ArgumentList (@('/d', '/c', "`"$vc`"", 'ui', '--help') -join ' ') -RedirectStandardOutput $hf -NoNewWindow -Wait -PassThru }
    finally { $env:COLUMNS = $savedC }
    $raw = if (Test-Path -LiteralPath $hf) { [System.IO.File]::ReadAllText($hf) } else { '' }
    $boxRule = '[' + [char]0x2500 + '-' + [char]0x257F + ']'   # rich's box-drawing characters (U+2500..U+257F), built from codes: this file is read as ANSI
    $flat = (($raw -replace $boxRule, ' ') -replace '\s+', ' ').Trim()
    $hostAt = $flat.IndexOf('--host')
    $hostText = if ($hostAt -ge 0) { $flat.Substring($hostAt, [Math]::Min(420, $flat.Length - $hostAt)) } else { '' }
    # the 1.1.0 release notes' own words (SS 1), held as a constant: the phrases the help must carry
    $want = @('loopback only', '421', 'reserved for the v2 hub')
    $missing = @($want | Where-Object { -not $hostText.Contains($_) })
    $old = $hostText.Contains('any other address must be named here')
    $d += "    vanguard ui --help (exit $($pr.ExitCode)) into $([System.IO.Path]::GetFileName($hf)): $($raw.Length) chars; the --host entry, folded: $hostText`n"
    $d += "    the release notes' words, a constant here ($($want -join '; ')), missing from the --host entry: $($missing.Count)$(if ($missing.Count) { ' -- ' + ($missing -join '; ') }); the 1.1.0 text 'any other address must be named here' still there: $old`n"
    Check -Id 'U-30' -Title 'F-P7c (row 505 g): vanguard ui --help says --host is loopback only, 421 otherwise, reserved for the v2 hub -- the 1.1.0 release notes'' words, held here as a constant' `
          -Ok (($pr.ExitCode -eq 0) -and $hostText -and $missing.Count -eq 0 -and -not $old) -Detail $d
} catch { Write-W7Threw 'U-30' $_ } }

# =================================================================================================
# UI-2 S1 (the 1.2.0 -> 1.3.0 correctness group; s1-falsifiers.md of UI-2 S0, sections B and C): the real-feed fixture's
# 1.2.0 slice and register row 500. The slice tests\lam\fixtures\real-feed\rec-q-1.2.0.events.jsonl is a primary checkout's
# own 1.2.0 feed, seq 302-500, HARD-scrubbed by shape-preserving rules (its README); it is never edited to make a member pass:
# every plant below goes into this run's own copy under the p-root.
# =================================================================================================
$pSliceName = 'rec-q-1.2.0.events.jsonl'
$pSlice = Join-Path $pFix $pSliceName
$pSliceWhy = if (Test-Path -LiteralPath $pSlice -PathType Leaf) { $null } else { "the 1.2.0 slice tests\lam\fixtures\real-feed\$pSliceName is not in this checkout" }
# a copy of the slice with one line changed by $Edit (a scriptblock over the line's object), into the p-root
function New-W7SliceCopy { param([string]$Name, [scriptblock]$Edit)
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($ln in ([System.IO.File]::ReadAllText($pSlice) -split "`n")) { if ($ln -eq '') { continue }; $r = & $Edit $ln; if ($null -ne $r) { [void]$out.Add($r) } }
    $p = Join-Path $pRoot $Name
    Write-W7File $p ((($out -join "`n")) + "`n")
    return $p
}

# U-31 -- B-1 (the fixture): the slice reads 199 lines, seq 302-500 contiguous, kinds tool_call 191 / session_stop 7 /
# dispatch_finalized 1, the seven session_stop lines (seq 413, 428, 433, 438, 451, 455, 499) stamping ONE session id, the one
# dispatch_finalized (seq 414) naming session-<that id>, the six Agent calls at seq 302-307, no session_start. The figures
# are the S1 contract's (REC-S's derivation); the planted copy -- one session_stop's session id changed -- must fail them.
$t31 = 'B-1 (UI-2 S1, the fixture): the 1.2.0 slice reads 199 lines, kinds 191/7/1, seven session_stop lines sharing one session id, one dispatch_finalized naming session-<that id>, no session_start; a copy with one stop''s session id changed fails it'
if ((Want 'U-31') -and ($pNoPy -or $pSliceWhy)) { Check -Id 'U-31' -Title $t31 -Ok $false -Skipped:([bool]$pNoPy -and -not $pSliceWhy) -Detail "    $(if ($pSliceWhy) { 'RED: ' + $pSliceWhy } else { 'SKIPPED BY NAME: ' + $pNoPy })" }
elseif (Want 'U-31') { try {
    $d = ''
    $judge31 = { param($o)
        if ($null -eq $o) { return $false }
        $k = $o.kinds
        $sid = @($o.stop_sessions)
        $kOk = ($o.lines -eq 199) -and ($o.seq_first -eq 302) -and ($o.seq_last -eq 500) -and ($o.contiguous -eq $true) -and
               ([int]$k.tool_call -eq 191) -and ([int]$k.session_stop -eq 7) -and ([int]$k.dispatch_finalized -eq 1) -and (@($k.PSObject.Properties).Count -eq 3)
        $sOk = ((@($o.stop_seqs) -join ',') -ceq '413,428,433,438,451,455,499') -and ($sid.Count -eq 1) -and [bool]$sid[0]
        $fOk = (@($o.finalized).Count -eq 1) -and ([int]$o.finalized[0][0] -eq 414) -and ($sid.Count -eq 1) -and ([string]$o.finalized[0][1] -ceq ('session-' + $sid[0]))
        return ($kOk -and $sOk -and $fOk -and ($o.session_starts -eq 0) -and ((@($o.agent_call_seqs) -join ',') -ceq '302,303,304,305,306,307'))
    }
    $r = Invoke-W7Reader @('shape', $pSlice)
    $okReal = & $judge31 $r.obj
    $o = $r.obj
    if ($o) { $d += "    the slice: $($o.lines) lines, seq $($o.seq_first)-$($o.seq_last) contiguous $($o.contiguous); kinds $((@($o.kinds.PSObject.Properties | ForEach-Object { $_.Name + ' ' + $_.Value })) -join ', '); session_stop at seq $(@($o.stop_seqs) -join ', '), distinct session ids $(@($o.stop_sessions).Count); dispatch_finalized $(@($o.finalized | ForEach-Object { 'seq ' + $_[0] + ' names session-<the stops'' id>: ' + ([string]$_[1] -ceq ('session-' + @($o.stop_sessions)[0])) }) -join '; '); session_start $($o.session_starts); Agent calls at seq $(@($o.agent_call_seqs) -join ', ') -> $okReal`n" }
    else { $d += "    the reader gave no answer: $($r.tail)`n" }
    # the planted copy: the session_stop at seq 428 stamps another session id (a GUID of the same shape)
    $pl = New-W7SliceCopy 'u31-plant.events.jsonl' { param($ln) $x = $ln | ConvertFrom-Json; if ($x.seq -eq 428) { $ln -replace '"session_id":"[0-9a-f-]{36}"', '"session_id":"00000000-0000-4000-8000-000000000031"' } else { $ln } }
    $rp = Invoke-W7Reader @('shape', $pl)
    $okPlant = -not (& $judge31 $rp.obj)
    $d += "    a copy with the seq-428 session_stop's session id changed: distinct session ids $(if ($rp.obj) { @($rp.obj.stop_sessions).Count } else { '(no answer)' }) -> the assertion fails on it: $okPlant`n"
    Check -Id 'U-31' -Title $t31 -Ok ($okReal -and $okPlant -and ($null -ne $rp.obj)) -Detail $d
} catch { Write-W7Threw 'U-31' $_ } }

# U-32 -- B-2 (the fixture): the release gate's HARD scan (tools\lam\gate-host-data.ps1, the operator's pattern file
# -HardPatternFile, the same patterns the release gate reads) over tests\lam\fixtures\real-feed reads HARD 0; a copy of the
# slice with one host literal of that pattern file put back into one path reads HARD 1. Without -HardPatternFile: SKIPPED BY
# NAME (the pattern file is the operator's and is never tracked). No literal of the pattern file is printed.
$t32 = 'B-2 (UI-2 S1, the fixture): the release HARD scan over tests\lam\fixtures\real-feed reads HARD 0; a copy of the slice with one host literal put back reads HARD 1'
$u32Why = if (-not $HardPatternFile) { 'no -HardPatternFile: the operator''s HARD pattern file is never tracked, and this member reads the release gate''s own patterns' } elseif (-not (Test-Path -LiteralPath $HardPatternFile -PathType Leaf)) { "-HardPatternFile $HardPatternFile is not a file" } else { $null }
if ((Want 'U-32') -and ($u32Why -or $pSliceWhy)) { Check -Id 'U-32' -Title $t32 -Ok $false -Skipped:([bool]$u32Why -and -not $pSliceWhy) -Detail "    $(if ($pSliceWhy) { 'RED: ' + $pSliceWhy } else { 'SKIPPED BY NAME: ' + $u32Why })" }
elseif (Want 'U-32') { try {
    $d = ''
    $gate = Join-Path $repoRoot 'tools\lam\gate-host-data.ps1'
    $scan = { param([string]$Dir, [string]$Tag)
        $g = Invoke-W7 -File $gate -Argv @('-Root', $Dir, '-PatternFile', $HardPatternFile, '-FrameworkRepo', $repoRoot, '-Report', (Join-Path $pRoot "u32-$Tag.report.txt"))
        $line = @($g.out | Where-Object { $_ -match '^gate-host-data: HARD \d+ ' }) | Select-Object -First 1
        $n = if ($line -and ($line -match '^gate-host-data: HARD (\d+) ')) { [int]$Matches[1] } else { -1 }
        return [pscustomobject]@{ code = $g.code; hard = $n; line = [string]$line }
    }
    $s0 = & $scan $pFix 'fixture'
    $d += "    the scan over tests\lam\fixtures\real-feed: exit $($s0.code); $($s0.line) -> HARD 0: $($s0.code -eq 0 -and $s0.hard -eq 0)`n"
    $lit = @([System.IO.File]::ReadAllLines($HardPatternFile) | Where-Object { $_.Trim() -and -not $_.TrimStart().StartsWith('#') }) | Select-Object -First 1
    $pd = Join-Path $pRoot 'u32plant'
    $done = $false
    $null = New-Item -ItemType Directory -Path $pd -Force
    $out32 = New-Object System.Collections.Generic.List[string]
    foreach ($ln in ([System.IO.File]::ReadAllText($pSlice) -split "`n")) {
        if ($ln -eq '') { continue }
        if (-not $done -and $ln -match '"paths":\["C:\\\\') { $ln = $ln -replace '"paths":\["C:\\\\', ('"paths":["C:\\' + $lit.Trim() + '\\'); $done = $true }
        [void]$out32.Add($ln)
    }
    Write-W7File (Join-Path $pd $pSliceName) (($out32 -join "`n") + "`n")
    $s1 = & $scan $pd 'plant'
    $d += "    a copy of the slice with the pattern file's first literal put back into one path (planted: $done): exit $($s1.code); $($s1.line) -> HARD 1: $($s1.hard -eq 1)`n"
    Check -Id 'U-32' -Title $t32 -Ok ($s0.code -eq 0 -and $s0.hard -eq 0 -and $done -and $s1.hard -eq 1 -and $s1.code -eq 1) -Detail $d
} catch { Write-W7Threw 'U-32' $_ } }

# U-33 -- A-1 (register row 500): the 1.2.0 slice is the defect's record. Over it the stop rule (wp7-real-feed.py rule; A-2)
# reads RED, BY DESIGN, in the defect's own shape: the session_stop at seq 413 precedes later lines of its session (and so do
# the six stops after it), and the dispatch_finalized at seq 414 precedes later lines of its session. This member PASSES when
# the record shows that shape; it is kept as the regression member once the GREEN rule holds on new feeds (U-34). The copy of
# the slice cut before seq 413 carries no such shape and must fail it.
$t33 = 'A-1 (row 500): the 1.2.0 slice carries the defect''s shape -- the stop rule reads RED over it, by design: the session_stop at seq 413 and the dispatch_finalized at seq 414 precede later lines of their session'
if ((Want 'U-33') -and ($pNoPy -or $pSliceWhy)) { Check -Id 'U-33' -Title $t33 -Ok $false -Skipped:([bool]$pNoPy -and -not $pSliceWhy) -Detail "    $(if ($pSliceWhy) { 'RED: ' + $pSliceWhy } else { 'SKIPPED BY NAME: ' + $pNoPy })" }
elseif (Want 'U-33') { try {
    $d = ''
    $judge33 = { param($o)
        if ($null -eq $o) { return $false }
        $v = @($o.violations)
        $r1 = @($v | Where-Object { ([string]$_[0]).StartsWith('R1') } | ForEach-Object { [int]$_[1] } | Sort-Object -Unique)
        $r2 = @($v | Where-Object { ([string]$_[0]).StartsWith('R2 dispatch_finalized before a later line') } | ForEach-Object { [int]$_[1] } | Sort-Object -Unique)
        return [pscustomobject]@{ ok = ([string]$o.verdict -ceq 'RED') -and ($r1 -contains 413) -and ($r2 -contains 414); r1 = $r1; r2 = $r2; n = $v.Count; verdict = [string]$o.verdict }
    }
    $r = Invoke-W7Reader @('rule', $pSlice)
    $j = & $judge33 $r.obj
    $d += "    the stop rule over the slice: verdict $(if ($r.obj) { $j.verdict } else { '(no answer: ' + $r.tail + ')' }), $(if ($r.obj) { $j.n }) violation(s); R1 (a session_stop before a later line of its session) at stop seq $(@($j.r1) -join ', '); R2 (a dispatch_finalized before a later line of its session) at seq $(@($j.r2) -join ', ') -> the defect's shape, RED by design: $($j.ok)`n"
    $cut = New-W7SliceCopy 'u33-cut.events.jsonl' { param($ln) if (($ln | ConvertFrom-Json).seq -lt 413) { $ln } else { $null } }
    $rc = Invoke-W7Reader @('rule', $cut)
    $jc = & $judge33 $rc.obj
    $d += "    a copy cut before seq 413: verdict $(if ($rc.obj) { $jc.verdict } else { '(no answer)' }) -> the shape is absent, so the member fails on it: $(-not $jc.ok)`n"
    Check -Id 'U-33' -Title $t33 -Ok ($j.ok -and -not $jc.ok -and ($null -ne $rc.obj)) -Detail $d
} catch { Write-W7Threw 'U-33' $_ } }

# U-34 -- A-2 (register row 500): the GREEN rule, over a feed: no session_stop for a session precedes a later line of that
# session, and no dispatch_finalized precedes the session's session_stop or a later line of it. Read by the reader's own
# rule (never the service's code). A feed in the cured shape the live harness gives (A-3: the parent's Agent call, the
# subagent's calls stamped with the parent's id, its SubagentHandback, ONE subagent_stop, the parent's own session_stop,
# then dispatch_finalized) reads GREEN; the same feed with the subagent's stop written as session_stop -- the shipped hook's
# shape -- reads RED, as does the same feed with dispatch_finalized before the session_stop, and the 1.2.0 slice. The live
# feeds of A-3 are read by the same rule at the seat's reading of record.
$t34 = 'A-2 (row 500): the stop rule reads GREEN over a feed of the cured shape (one subagent_stop, the parent''s own session_stop, then dispatch_finalized) and RED over the shipped shape, a dispatch_finalized before its stop, and the 1.2.0 slice'
if ((Want 'U-34') -and ($pNoPy -or $pSliceWhy)) { Check -Id 'U-34' -Title $t34 -Ok $false -Skipped:([bool]$pNoPy -and -not $pSliceWhy) -Detail "    $(if ($pSliceWhy) { 'RED: ' + $pSliceWhy } else { 'SKIPPED BY NAME: ' + $pNoPy })" }
elseif (Want 'U-34') { try {
    $d = ''
    $tmpl = ([System.IO.File]::ReadAllText($pSlice) -split "`n")[0] | ConvertFrom-Json
    $S34 = '00000000-0000-4000-8000-000000000034'; $A34 = 'a0000000000000034'; $D34 = "session-$S34"
    $mk34 = { param([int]$Seq, [string]$Kind, $Payload) $o = [ordered]@{ schema_version = '1.2'; mission_id = $tmpl.mission_id; host_id = $tmpl.host_id; seq = $Seq
              ts = ('2026-11-08T00:00:{0:00}.000Z' -f $Seq); kind = $Kind; payload = $Payload; source_path = $tmpl.source_path; sha256 = $tmpl.sha256; commit = $tmpl.commit }; ($o | ConvertTo-Json -Compress -Depth 8) }
    $tc = { param([string]$Tool) [ordered]@{ tool = $Tool; exit_code = $null; paths = @(); session_id = $S34; dispatch_id = $D34 } }
    $stopP = [ordered]@{ session_id = $S34; dispatch_id = $D34; manifest_state = 'FINALIZED'; entry_count = 3; evidence_state = 'FINALIZED' }
    $finP = [ordered]@{ dispatch_id = $D34; manifest_state = 'FINALIZED'; partial = $false; capture_gaps_count = 0 }
    $subP = [ordered]@{ agent_id = $A34; agent_type = 'general-purpose'; parent_session_id = $S34; dispatch_id = $D34 }
    $cured = @((& $mk34 1 'session_start' ([ordered]@{ session_id = $S34; dispatch_id = $D34 })), (& $mk34 2 'tool_call' (& $tc 'Agent')), (& $mk34 3 'tool_call' (& $tc 'Read')),
               (& $mk34 4 'tool_call' (& $tc 'SubagentHandback')), (& $mk34 5 'subagent_stop' $subP), (& $mk34 6 'tool_call' (& $tc 'Read')), (& $mk34 7 'session_stop' $stopP), (& $mk34 8 'dispatch_finalized' $finP))
    $shipped = @($cured[0..3]) + @((& $mk34 5 'session_stop' $stopP)) + @($cured[5..7])
    $early = @($cured[0..5]) + @((& $mk34 7 'dispatch_finalized' $finP), (& $mk34 8 'session_stop' $stopP))
    $feeds = [ordered]@{ 'the cured shape' = @($cured, 'GREEN'); 'the shipped shape (the subagent''s stop as session_stop)' = @($shipped, 'RED')
                         'dispatch_finalized before the session_stop' = @($early, 'RED') }
    $ok34 = $true; $k = 0
    foreach ($name in $feeds.Keys) {
        $k++; $fp = Join-Path $pRoot "u34-$k.events.jsonl"; Write-W7File $fp ((@($feeds[$name][0]) -join "`n") + "`n")
        $r = Invoke-W7Reader @('rule', $fp)
        $got = if ($r.obj) { [string]$r.obj.verdict } else { '(no answer: ' + $r.tail + ')' }
        $first = if ($r.obj -and @($r.obj.violations).Count) { ' -- first: ' + ($r.obj.violations[0] -join ' / ') } else { '' }
        $d += "    $name : verdict $got (expect $($feeds[$name][1]))$first`n"
        $ok34 = $ok34 -and ($got -ceq $feeds[$name][1])
    }
    $rs = Invoke-W7Reader @('rule', $pSlice)
    $d += "    the 1.2.0 slice: verdict $(if ($rs.obj) { $rs.obj.verdict } else { '(no answer)' }) (expect RED)`n"
    $ok34 = $ok34 -and $rs.obj -and ([string]$rs.obj.verdict -ceq 'RED')
    # the composed lines are real lines: every one validates against the schema (subagent_stop included)
    $bad34 = @(); foreach ($ln in $cured) { $why = Test-W7Line ([pscustomobject]@{ raw = $ln; obj = ($ln | ConvertFrom-Json) }); if ($why) { $bad34 += $why } }
    $d += "    the cured-shape feed's lines against the schema: $($cured.Count), failing $($bad34.Count)$(if ($bad34.Count) { ' -- ' + ($bad34 | Select-Object -First 2) -join '; ' })`n"
    # the schema KNOWS the kind (SS14's amendment): a subagent_stop with no parent_session_id, or with neither agent_id nor
    # subagent_ordinal, is rejected -- an unknown kind would be accepted by any payload
    $noPar = & $mk34 5 'subagent_stop' ([ordered]@{ agent_id = $A34; dispatch_id = $D34 })
    $noId = & $mk34 5 'subagent_stop' ([ordered]@{ parent_session_id = $S34; dispatch_id = $D34 })
    $rej = @(@($noPar, $noId) | Where-Object { Test-W7Line ([pscustomobject]@{ raw = $_; obj = ($_ | ConvertFrom-Json) }) }).Count
    $d += "    planted subagent_stop lines with no parent_session_id / with neither agent_id nor subagent_ordinal: rejected by the schema $rej of 2 (expect 2: the schema defines the kind)`n"
    Check -Id 'U-34' -Title $t34 -Ok ($ok34 -and $bad34.Count -eq 0 -and $rej -eq 2) -Detail $d
} catch { Write-W7Threw 'U-34' $_ } }

# U-35 -- A-4 (register row 500): the dashboard. Over the cured shape (the reader's --feed :cured:) the Project screen shows the
# orchestrator RUNNING until its own stop, with one subagent finished; after its own stop it is not running and nothing is
# marked. Over the 1.2.0 slice the view marks the defect -- "Stopped early", the session_stop at seq 413 contradicted by later
# lines of the session -- rather than showing it stopped. The planted-RED: the cured shape with a hand-composed session_stop
# before its last line, which the view must mark. Read through the API (the reader) and the browser (ui\tests\u35.spec.ts).
$t35 = 'A-4 (row 500): the Project screen shows the orchestrator running until its own stop with one subagent finished; over the 1.2.0 slice it marks the session Stopped early at seq 413; a session_stop planted before the last line is marked'
if ((Want 'U-35') -and ($pNoPy -or $pSliceWhy)) { Check -Id 'U-35' -Title $t35 -Ok $false -Skipped:([bool]$pNoPy -and -not $pSliceWhy) -Detail "    $(if ($pSliceWhy) { 'RED: ' + $pSliceWhy } else { 'SKIPPED BY NAME: ' + $pNoPy })" }
elseif (Want 'U-35') { try {
    $d = ''
    $S35 = '00000000-0000-4000-8000-000000000035'
    $view = { param([string]$Tag, [string[]]$Argv)
        $r = Invoke-W7Reader (@('api', (Join-Path $pRoot $Tag)) + $Argv)
        if (-not $r.obj -or -not $r.obj.mission) { return [pscustomobject]@{ ok = $false; text = '(no answer: ' + $r.tail + ')' } }
        $m = $r.obj.mission
        $row = @($m.live.sessions | Where-Object { [string]$_.session_id -ceq $S35 })
        $se = $m.header.stopped_early
        $sf = if ($m.header.subagents_finished -and (Get-W7Has $m.header.subagents_finished $S35)) { [int]$m.header.subagents_finished.$S35 } else { 0 }
        return [pscustomobject]@{ ok = $true; running = ($row.Count -eq 1); subs = $(if ($row.Count) { $sf } else { $null })
                                  early = $(if ($se) { [int]$se.count } else { $null }); earlySeqs = @($(if ($se) { @($se.sessions | ForEach-Object { [int]$_.stop_seq }) }))
                                  text = "running $($row.Count -eq 1)$(if ($row.Count) { ', subagents finished ' + $sf }); stopped early $(if ($se) { $se.count } else { '(no field)' })$(if ($se -and $se.count) { ' at stop seq ' + (@($se.sessions | ForEach-Object { $_.stop_seq }) -join ', ') })" }
    }
    $v1 = & $view 'u35a' @('--feed', ':cured:', '--until-seq', '6')
    $ok1 = $v1.ok -and $v1.running -and ($v1.subs -eq 1) -and ($v1.early -eq 0)
    $d += "    the cured shape before the parent's own stop (seq 1-6): $($v1.text) (expect running, 1 subagent finished, 0 marked) -> $ok1`n"
    $v2 = & $view 'u35b' @('--feed', ':cured:')
    $ok2 = $v2.ok -and (-not $v2.running) -and ($v2.early -eq 0)
    $d += "    the cured shape whole (its own session_stop at seq 7, then dispatch_finalized): $($v2.text) (expect not running, 0 marked) -> $ok2`n"
    $v3 = & $view 'u35c' @('--feed', $pSlice)
    $ok3 = $v3.ok -and ($v3.early -eq 1) -and (@($v3.earlySeqs) -contains 413)
    $d += "    the 1.2.0 slice: $($v3.text) (expect 1 marked, at stop seq 413) -> $ok3`n"
    $v4 = & $view 'u35d' @('--feed', ':cured:', '--plant-early-stop')
    $ok4 = $v4.ok -and ($v4.early -eq 1)
    $d += "    planted: the cured shape with a session_stop composed before its last line: $($v4.text) (expect 1 marked) -> $ok4`n"
    $sp = Get-W7PSpec 35
    if ($pWhy) { $d += "    the browser half SKIPPED BY NAME: $pWhy`n"; Check -Id 'U-35' -Title $t35 -Ok $false -Skipped -Detail $d }
    else { $d += $sp.detail; Check -Id 'U-35' -Title $t35 -Ok ($ok1 -and $ok2 -and $ok3 -and $ok4 -and $sp.ok) -Detail $d }
} catch { Write-W7Threw 'U-35' $_ } }

# U-36 -- A-6 (UI-2 S1, register row 526): the host registry row's framework_version against the project's lock. For the
# project under test (this checkout, its home $env:VANGUARD_HOME else ~/.vanguard, as the hooks read it): the row whose
# checkout_path is this checkout names the lock's version -- PASS; another -- FAIL; no row -- SKIPPED BY NAME. A checkout with
# no framework.lock is not an installed project (the framework repository): SKIPPED BY NAME. The comparator is held to a
# fixture trio in the run's own folder first -- registry '1.1.0' / lock '1.2.0' (the planted-RED) must read FAIL, an equal
# pair PASS, no row SKIP -- and a comparator that misreads any of them fails the member wherever it runs.
function Get-W7RegistryLockVerdict { param([string]$Project, [string]$VHome)
    $lp = Join-Path $Project 'framework.lock'
    if (-not (Test-Path -LiteralPath $lp -PathType Leaf)) { return [pscustomobject]@{ verdict = 'NOLOCK'; lock = $null; row = $null } }
    $lv = $null; try { $lv = [string](([System.IO.File]::ReadAllLines($lp)[0]) | ConvertFrom-Json).version } catch { $lv = $null }
    $full = [System.IO.Path]::GetFullPath($Project).TrimEnd('\', '/')
    $rows = @(Get-W7Rows -VHome $VHome | Where-Object { [string]::Equals((([string]$_.checkout_path) -replace "''", "'").TrimEnd('\', '/'), $full, [System.StringComparison]::OrdinalIgnoreCase) })
    if ($rows.Count -eq 0) { return [pscustomobject]@{ verdict = 'SKIP'; lock = $lv; row = $null } }
    $rv = if (Get-W7Has $rows[0] 'framework_version') { [string]$rows[0].framework_version } else { $null }
    return [pscustomobject]@{ verdict = $(if ($lv -and ($rv -ceq $lv) -and $rows.Count -eq 1) { 'PASS' } else { 'FAIL' }); lock = $lv; row = $rv; rows = $rows.Count }
}
$t36 = 'A-6 (row 526): the host registry row''s framework_version equals the project''s framework.lock version (unequal FAIL, equal PASS, no row a named SKIP); the comparator reads a registry 1.1.0 / lock 1.2.0 pair FAIL'
if (Want 'U-36') { try {
    $d = ''
    $mkPair = { param([string]$Name, [string]$LockV, [string]$RowV)
        $pp = Join-Path $pRoot "u36-$Name"; $hh = Join-Path $pRoot "u36-$Name-home"
        Write-W7File (Join-Path $pp 'framework.lock') ('{"lock":"vanguard-collective","lock_format":2,"version":"' + $LockV + '"}' + "`n")
        $rowText = if ($RowV) { "- host_id: 00000000-0000-4000-8000-000000000036`n  checkout_path: '" + ([System.IO.Path]::GetFullPath($pp) -replace "'", "''") + "'`n  mission_id: 'm-u36'`n  registered_at: '2026-11-08T00:00:00.000Z'`n  framework_version: '$RowV'`n" } else { '' }
        Write-W7File (Join-Path $hh 'projects.yaml') ("# a WP-7 U-36 fixture registry`n" + $rowText)
        return (Get-W7RegistryLockVerdict -Project $pp -VHome $hh) }
    $pr = & $mkPair 'pair' '1.2.0' '1.1.0'; $eq = & $mkPair 'equal' '1.2.0' '1.2.0'; $nr = & $mkPair 'norow' '1.2.0' $null
    $selfOk = ($pr.verdict -ceq 'FAIL') -and ($eq.verdict -ceq 'PASS') -and ($nr.verdict -ceq 'SKIP')
    $d += "    the comparator over its fixtures: registry '1.1.0' / lock '1.2.0' -> $($pr.verdict) (expect FAIL, the planted-RED); equal '1.2.0' -> $($eq.verdict) (expect PASS); no row -> $($nr.verdict) (expect SKIP) -> $selfOk`n"
    $vh36 = if ($env:VANGUARD_HOME) { $env:VANGUARD_HOME } else { Join-Path $env:USERPROFILE '.vanguard' }
    $me = Get-W7RegistryLockVerdict -Project $repoRoot -VHome $vh36
    $d += "    the project under test ($repoRoot, home $vh36): lock version $(if ($me.lock) { "'" + $me.lock + "'" } else { '(no framework.lock)' }); its registry row's framework_version $(if ($me.row) { "'" + $me.row + "'" } elseif ($me.verdict -ceq 'SKIP') { '(no row)' } else { '-' }) -> $($me.verdict)`n"
    if (-not $selfOk) { Check -Id 'U-36' -Title $t36 -Ok $false -Detail ($d + "    RED: the comparator misreads its own fixtures`n") }
    elseif ($me.verdict -ceq 'NOLOCK') { Check -Id 'U-36' -Title $t36 -Ok $false -Skipped -Detail ($d + "    SKIPPED BY NAME: this checkout has no framework.lock -- it is not an installed project (the framework repository); the member reads an installed project`n") }
    elseif ($me.verdict -ceq 'SKIP') { Check -Id 'U-36' -Title $t36 -Ok $false -Skipped -Detail ($d + "    SKIPPED BY NAME: the home has no registry row for this checkout (registration is mission init's or mission.ps1 register's act)`n") }
    else { Check -Id 'U-36' -Title $t36 -Ok ($me.verdict -ceq 'PASS') -Detail $d }
} catch { Write-W7Threw 'U-36' $_ } }

# U-37 -- A-10 (UI-2 S1, register row 512; ruled at REC-P: one line on the console's face): the gate console prints, at
# preview, one line stating that created_at is composed at preview and that the feed's gate_minted ts is the write time,
# which may trail it. Read from the console's own rendering: tools\lam\lam-console.ps1 dot-sourced in a child (library
# mode) and its Show-LamConsolePreview run over a one-write compose made here; the planted-RED is a copy of the console in
# the run's own folder with that line taken out, which must fail the same reading.
$t37 = 'A-10 (row 512): the gate console''s preview prints one line stating created_at is composed at preview and the feed''s gate_minted ts is the write time, which may trail it; a console copy without the line fails'
if (Want 'U-37') { try {
    $d = ''
    $m37 = Join-Path $pRoot 'u37m'; New-Item -ItemType Directory -Path (Join-Path $m37 '.mission\gates') -Force | Out-Null
    $probe = Join-Path $pRoot 'u37-probe.ps1'
    Write-W7File $probe (@'
param([string]$Lib, [string]$Root)
$ErrorActionPreference = 'Stop'
. $Lib
$b = [System.Text.Encoding]::UTF8.GetBytes("kind: push`r`ncreated_at: 2026-11-08T00:00:00.000Z`r`n")
$w = [pscustomobject]@{ name = 'push-u37.yaml'; length = $b.Length; bytes = $b }
$c = [pscustomobject]@{ writes = @($w); bindsSha = ''; bindsPath = ''; actDigest = (Get-LamConsoleActDigest -Writes @($w)) }
$r = Show-LamConsolePreview -Compose $c -MissionRoot $Root
"PREVIEW-OK $($r.ok)"
foreach ($l in $r.lines) { "LINE $l" }
'@)
    $read37 = { param([string]$Lib)
        $r = Invoke-W7 -File $probe -Argv @('-Lib', $Lib, '-Root', $m37)
        $ls = @($r.out | Where-Object { $_.StartsWith('LINE ') } | ForEach-Object { $_.Substring(5) })
        $face = @($ls | Where-Object { $_.Contains('created_at') -and $_.Contains('composed at preview') -and $_.Contains('gate_minted') -and $_.Contains('may trail it') -and -not $_.StartsWith('  | ') })
        return [pscustomobject]@{ ok = (@($r.out) -contains 'PREVIEW-OK True'); lines = $ls.Count; face = $face; code = $r.code }
    }
    $lib = Join-Path $repoRoot 'tools\lam\lam-console.ps1'
    $g = & $read37 $lib
    $d += "    the console's preview over a one-write compose (exit $($g.code), preview ok $($g.ok)): $($g.lines) line(s); lines on its face stating created_at is composed at preview and gate_minted's ts may trail it: $($g.face.Count) (expect 1)$(if ($g.face.Count) { ' -- ' + $g.face[0].Trim() })`n"
    $plantLib = Join-Path $pRoot 'u37-plant\lam-console.ps1'
    $src37 = [System.IO.File]::ReadAllText($lib)
    $cut = [regex]::Replace($src37, "(?m)^.*'created_at \(the artifact''s, below\)'.*\r?\n", '')
    Write-W7File $plantLib $cut
    $p = & $read37 $plantLib
    $d += "    planted: a copy of the console with that line taken out ($(if ($cut.Length -lt $src37.Length) { 'cut' } else { 'NOT cut' })): the face line $($p.face.Count) time(s) (expect 0, the member fails on it) -> $($p.face.Count -eq 0)`n"
    Check -Id 'U-37' -Title $t37 -Ok ($g.ok -and $g.face.Count -eq 1 -and $p.ok -and $p.face.Count -eq 0 -and $cut.Length -lt $src37.Length) -Detail $d
} catch { Write-W7Threw 'U-37' $_ } }

# U-38 -- register row 525 (UI-2 S1c; 505 (i)): THE TAIL WINDOW, the service's one stated limit on reading a feed. Read
# from the config (tools\ui\settings.py's DEFAULT_TAIL_WINDOW_BYTES, the default of Settings.tail_window_bytes, which the
# ingest uses), stated in the user guide's section 12 with that value and its setting, and shown on the Fleet stats face
# (the API's settings.tail_window_bytes and the [data-tail-window] line, through ui\tests\u38.spec.ts; skipped by name as
# the other browser halves are). Planted, in this run's folder: the guide's statement cut -- the docs reading fails.
$t38 = 'row 525 (505 (i)): the tail window is read from the config, stated in the user guide with its value and setting, and shown on the Fleet stats face'
# B-13 (UI-2 S2; validator G-3; contract amendment S2-AM1): WHERE U-38 is read. The user guide is class AUTHORED -- it ships
# in the ZIP and is never installed into a project -- so an installed project (framework.lock present) without the guide
# is the one place the member skips by name. Where no framework.lock exists (the framework repository) the member always
# reads: a guide deleted or renamed there FAILS, never skips. Before S2-AM1 the skip was keyed on the guide alone, so a
# lockless checkout with the guide gone read SKIP and WP-7 exited 0 (G-3). The predicate is held to a fixture trio in the
# run's own folder first -- lock without guide SKIP; no lock with guide READ; no lock without guide READ (the guide-keyed
# test reads this one SKIP: the planted-RED) -- and a predicate that misreads any of them fails the member wherever it runs.
function Get-W7U38Place { param([string]$Root)
    $hasLock = Test-Path -LiteralPath (Join-Path $Root 'framework.lock') -PathType Leaf
    $hasGuide = Test-Path -LiteralPath (Join-Path $Root 'docs\framework\vanguard-collective-user-guide.md') -PathType Leaf
    if ($hasLock -and -not $hasGuide) { return 'SKIP' }
    return 'READ'
}
$guide38 = Join-Path $repoRoot 'docs\framework\vanguard-collective-user-guide.md'
$place38 = $null; $self38 = $null
if (Want 'U-38') { try {
    $mk38 = { param([string]$Name, [bool]$Lock, [bool]$Guide)
        $pp = Join-Path $pRoot "u38-$Name"; New-Item -ItemType Directory -Path $pp -Force | Out-Null
        if ($Lock) { Write-W7File (Join-Path $pp 'framework.lock') ('{"lock":"vanguard-collective","lock_format":2,"version":"1.2.0"}' + "`n") }
        if ($Guide) { Write-W7File (Join-Path $pp 'docs\framework\vanguard-collective-user-guide.md') "# a WP-7 U-38 fixture guide`n" }
        return (Get-W7U38Place -Root $pp) }
    $fi = & $mk38 'installed' $true $false; $fr = & $mk38 'repo' $false $true; $fg = & $mk38 'repo-noguide' $false $false
    # planted, in the member itself: the guide-keyed test of 8d97965 over the same third fixture must misread it (SKIP), so
    # the trio tells the two forms apart
    $plant38 = { param([string]$Root) if (-not (Test-Path -LiteralPath (Join-Path $Root 'docs\framework\vanguard-collective-user-guide.md') -PathType Leaf)) { 'SKIP' } else { 'READ' } }
    $fgOld = & $plant38 (Join-Path $pRoot 'u38-repo-noguide')
    $selfOk38 = ($fi -ceq 'SKIP') -and ($fr -ceq 'READ') -and ($fg -ceq 'READ') -and ($fgOld -ceq 'SKIP')
    $self38 = "    where it is read (B-13, S2-AM1) -- the predicate over its fixtures: lock without guide -> $fi (expect SKIP); no lock with guide -> $fr (expect READ); no lock without guide -> $fg (expect READ); PLANTED, the guide-keyed test over that third fixture -> $fgOld (expect SKIP: the trio bites) -> $selfOk38`n"
    $place38 = Get-W7U38Place -Root $repoRoot
    $self38 += "    this checkout: framework.lock $(if (Test-Path -LiteralPath (Join-Path $repoRoot 'framework.lock') -PathType Leaf) { 'present' } else { 'absent' }), the user guide $(if (Test-Path -LiteralPath $guide38 -PathType Leaf) { 'present' } else { 'absent' }) -> $place38`n"
    if (-not $selfOk38) { Check -Id 'U-38' -Title $t38 -Ok $false -Detail ($self38 + "    RED: the predicate misreads its own fixtures`n"); $place38 = 'DONE' }
} catch { Write-W7Threw 'U-38' $_; $place38 = 'DONE' } }
if ((Want 'U-38') -and $place38 -ceq 'SKIP') {
    # an installed project: the guide is not installed (validator round 1, F-1), so the statement cannot be read here -- a
    # skip, never a pass, as the V- and L-members skip where their subject is absent
    Check -Id 'U-38' -Title $t38 -Ok $false -Skipped -Detail ($self38 + "    SKIPPED BY NAME: this checkout has framework.lock and no docs\framework\vanguard-collective-user-guide.md -- an installed project (the user guide ships in the ZIP and is not installed; it is read in the framework repository)")
}
elseif ((Want 'U-38') -and $place38 -ceq 'READ' -and -not (Test-Path -LiteralPath $guide38 -PathType Leaf)) {
    # no framework.lock: the framework repository, where the guide is the member's subject -- its absence is a FAIL (G-3)
    Check -Id 'U-38' -Title $t38 -Ok $false -Detail ($self38 + "    FAIL: docs\framework\vanguard-collective-user-guide.md is missing in a checkout with no framework.lock (the framework repository); the tail window's statement cannot be read`n")
}
elseif ((Want 'U-38') -and $place38 -ceq 'READ') { try {
    $setT =[System.IO.File]::ReadAllText((Join-Path $repoRoot 'tools\ui\settings.py')); $ingT = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'tools\ui\ingest.py'))
    $m38 = [regex]::Match($setT, '(?m)^DEFAULT_TAIL_WINDOW_BYTES = (\d+)\s*$')
    $n38 = if ($m38.Success) { [int]$m38.Groups[1].Value } else { $null }
    $cfgOk = ($null -ne $n38) -and ($setT -match '(?m)^\s+tail_window_bytes: int = DEFAULT_TAIL_WINDOW_BYTES\s*$') -and $ingT.Contains('getattr(self.settings, "tail_window_bytes", TAIL_BYTES)') -and ($ingT -match '(?m)^TAIL_BYTES = cfg\.DEFAULT_TAIL_WINDOW_BYTES\s*$')
    $docOf = { param([string]$T) $s = [regex]::Match($T, '(?ms)^## 12\. .*?(?=^## 13\. )'); $x = if ($s.Success) { $s.Value -replace '\s+', ' ' } else { '' }
        return ($x.Contains('**The tail window -- a stated limit.**') -and ($null -ne $n38) -and $x.Contains("the last $n38 bytes") -and $x.Contains('--tail-window-bytes') -and $x.Contains('Fleet stats')) }
    $guide = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'docs\framework\vanguard-collective-user-guide.md'))
    $docOk = & $docOf $guide
    $plant = $guide -replace '\*\*The tail window -- a stated limit\.\*\*', '**(cut)**'
    $plantOk = & $docOf $plant
    $d = $self38 + "    config: tools\ui\settings.py DEFAULT_TAIL_WINDOW_BYTES = $n38; Settings.tail_window_bytes defaults to it and the ingest reads it: $cfgOk`n"
    $d += "    the user guide section 12 states the tail window, the last $n38 bytes, --tail-window-bytes and the Fleet stats face: $docOk`n"
    $d += "    PLANTED (a copy in memory, the statement's heading cut): the docs reading reads $plantOk (expect False)`n"
    if ($pWhy) { $d += "    the face: SKIPPED BY NAME -- $pWhy`n"; $faceOk = $null }
    else { $f38 = Get-W7PSpec 38; $d += $f38.detail; $faceOk = $f38.ok }
    $ok38 = $cfgOk -and $docOk -and (-not $plantOk)
    if ($null -eq $faceOk) { Check -Id 'U-38' -Title $t38 -Ok $false -Skipped:$ok38 -Detail $d }
    else { Check -Id 'U-38' -Title $t38 -Ok ($ok38 -and $faceOk) -Detail $d }
} catch { Write-W7Threw 'U-38' $_ } }

# =================================================================================================
# UI-2 S2, GROUP B (the S2 contract B-1..B-11; register rows 501, 498): U-39..U-49. The API halves are
# tests\lam\wp7-group-b.py's (each figure derived there from the fixture, the service read through wp7-real-feed.py, each
# planted-RED in the run's own folder); the browser halves ui\tests\uNN.spec.ts, each with a planted face (wp7-group-b.py
# plant-face: a scratch copy of ui\src with one literal broken, built and served) that must fail its spec.
# =================================================================================================
function Invoke-W7Group { param([string]$Member, [string[]]$Extra = @())
    $argv = @('-I', (Join-Path $repoRoot 'tests\lam\wp7-group-b.py')) + $Extra
    if ($gSmokeRoot) { $argv += @('--smoke-root', $gSmokeRoot) }
    if ($gSmokeFeed) { $argv += @('--smoke-feed', $gSmokeFeed) }
    $r = Invoke-W7Native -Exe $pPy -Argv $argv -Env @{ PYTHONDONTWRITEBYTECODE = '1'; VANGUARD_HOME = $null; VANGUARD_UI_DIST = $null }
    $o = $null; try { $o = (@($r.out) -join "`n") | ConvertFrom-Json } catch { $o = $null }
    if (-not $o) { return [pscustomobject]@{ ok = $false; detail = "    (no answer, exit $($r.code): " + ((@($r.out) | Select-Object -Last 3) -join ' | ') + ")`n" } }
    return [pscustomobject]@{ ok = [bool]$o.ok; detail = ((@($o.detail) | ForEach-Object { "    $_" }) -join "`n") + "`n" }
}
$gTitles = [ordered]@{
    'U-39' = @('B-1 (row 501): each feature carries its contract assertions'' roll-up (total, confirmed, refuted, unjudged, latest round) as the smoke mission''s validator results give it; a feed with no contract reads 0 and no verdict; one feature_id moved moves it by one', $null)
    'U-40' = @('B-2 (row 501): /api/missions/{id} features[] keeps its 1.2.0 fields and adds rollup, each assertion its verdict and round, as derived; a verdict mapping inverted in a scratch copy fails it', $null)
    'U-41' = @('B-3 (row 501): the Project view shows each feature''s verdict chip and, expanded, its assertions'' latest verdicts and rounds; the refuted one is marked; a broken chip mapping fails it', 41)
    'U-42' = @('B-4: the validator rounds per mission and per dispatch -- round 1 4 confirmed / 1 refuted (A-4), round 2 5 / 0 over the smoke mission; attempt 2''s A-4 flipped reads 4 / 1', $null)
    'U-43' = @('B-5: Stats shows the per-mission validator rounds strip with the refuted ids on expand, the Project view the latest round; a broken strip fails it', 43)
    'U-44' = @('B-6: the HALT card''s open, answered, mean / median time to resolve and oldest open over three composed HALTs; the smoke mission reads 0 / 0 / no data; an answered stamp moved an hour moves the mean by the derived amount', $null)
    'U-45' = @('B-7: the HALT card on Stats reads the API''s figures, no data where nothing is measured; a broken card fails it', 45)
    'U-46' = @('B-8 as UI-3 replaced its rule (UC-13 with UC-31/UC-42, UC-14, UC-16; times feed-only): M-1 over the smoke replay, derived from the feed, served alike and equal to git''s dating; its dispatches the dispatch_opened lines within its window, over the bare replay and over one carrying the dispatches'' lines; a cut feed reads it running; a closing stamp edited moves it', $null)
    'U-47' = @('B-9: the milestone list carries elapsed and the dispatch count, Stats the elapsed strip; a broken strip fails it', 47)
    'U-48' = @('B-10 (row 498): the verify card lists each divergence (path, kind, sha8s) of a three-kind record and reads 0 over a clean one; one kind dropped from the mapping reads 2', 48)
    'U-49' = @('B-11: the per-mission Stats face reads every card; a feed with no session, verify, dispatch or round line reads no data on them; a broken card selector fails it', 49)
}
$gApi = @{ 'U-39' = 'u39'; 'U-40' = 'u40'; 'U-42' = 'u42'; 'U-44' = 'u44'; 'U-46' = 'u46'; 'U-48' = 'u48'; 'U-49' = 'u49' }
foreach ($gId in $gTitles.Keys) {
    if (-not (Want $gId)) { continue }
    $gT = $gTitles[$gId][0]; $gSpec = $gTitles[$gId][1]
    if ($pNoPy) { Check -Id $gId -Title $gT -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $pNoPy"; continue }
    try {
        $d = ''; $ok = $true
        if ($gWhy) { $d += "    RED: $gWhy`n"; $ok = $false }
        elseif ($gApi.ContainsKey($gId)) { $a = Invoke-W7Group -Member $gId -Extra @($gApi[$gId], (Join-Path $pRoot ('g-' + $gApi[$gId]))); $d += $a.detail; $ok = $a.ok }
        $skip = $false
        if ($gSpec) {
            if ($pWhy) { $d += "    the browser half SKIPPED BY NAME: $pWhy`n"; $skip = $true }
            else {
                $sp = Get-W7PSpec $gSpec; $d += $sp.detail; $ok = $ok -and $sp.ok
                $pf = Invoke-W7Group -Member $gId -Extra @('plant-face', ('u{0:00}' -f $gSpec), (Join-Path $pRoot ('pf-u{0:00}' -f $gSpec)))
                $d += $pf.detail; $ok = $ok -and $pf.ok
            }
        }
        if ($skip -and -not $gApi.ContainsKey($gId)) { Check -Id $gId -Title $gT -Ok $false -Skipped -Detail $d }
        elseif ($skip) { Check -Id $gId -Title $gT -Ok $false -Skipped:$ok -Detail $d }
        else { Check -Id $gId -Title $gT -Ok $ok -Detail $d }
    } catch { Write-W7Threw $gId $_ }
}

# =================================================================================================
# U-53 -- UI-3 (1.3.3) UC-25, register rows 568 and 569: A CLOSED MILESTONE'S ASSERTION WHOSE WORKING COPY IS REMOVED AFTER A
# 1.3.3 PLACEMENT READS GREEN ON "archive copy". Fixture-free: a mission root of its own under this run's folder -- M-1 closed
# (its spec status done) holding A-1, M-2 the current one. The runner's own placement and filing functions are lifted from
# tools\lam\mission-dispatch.ps1 by the parser (as WP-2 R-54 row (3) lifts the placement) and called as the runner calls them
# after a placement -- the runner is READ for that call, inside its `placed` branch, with the arguments given here. The
# complete line is composed as the ceremony composes it (result_sha256 the placed copy's); then the working copy is removed,
# as the next round's preparation removes it, and the snapshot writer (tools\lam\mission-telemetry.ps1, Windows PowerShell
# 5.1) derives the state. A planted copy of the same steps with the filing left out must read "record alone" -- what a
# 1.3.2 placement leaves. RED on v1.3.2 (this file run inside a clean extract of the tag): the runner defines no filing
# function, so the assertion reads "record alone". The writer is driven by this member's own driver, written under the
# run's folder -- the steps of tools\ui\tests\_snap.ps1, which the release does not carry (tools/ui/tests is not
# installed) -- so the member reads UC-25 in an installed project as in this repository: the writer it reads is
# tools\lam\mission-telemetry.ps1 of the checkout under test, installed in both.
# =================================================================================================
if (Want 'U-53') { try {
    $t53 = 'UC-25 (rows 568, 569): a closed milestone''s assertion whose working copy is removed after a 1.3.3 placement reads green on "archive copy" -- the runner files the copy, nothing by hand; a placement without the filing reads "record alone"'
    $d = ''
    $u53Runner = Join-Path $repoRoot 'tools\lam\mission-dispatch.ps1'
    $u53Ast = [System.Management.Automation.Language.Parser]::ParseFile($u53Runner, [ref]$null, [ref]$null)
    $u53Fns = @{}
    foreach ($n in @('Invoke-LamResultPlacement', 'Invoke-LamResultArchiveFiling')) {
        $u53Fns[$n] = @($u53Ast.FindAll({ param($x) ($x -is [System.Management.Automation.Language.FunctionDefinitionAst]) -and ($x.Name -ceq $n) }.GetNewClosure(), $true))
    }
    # the runner READ for the call: inside the branch it takes on a placement, the filing function with the mission root, the
    # placed copy and the dispatch
    $u53Call = @($u53Ast.FindAll({ param($x) ($x -is [System.Management.Automation.Language.IfStatementAst]) -and
        (@($x.Clauses | Where-Object { $_.Item1.Extent.Text -ceq '$placement.outcome -ceq ''placed''' -and $_.Item2.Extent.Text -match 'Invoke-LamResultArchiveFiling\s+-MissionRoot\s+\$MissionRoot\s+-Placed\s+\$placement\.destination\s+-Dispatch\s+\$Dispatch' }).Count -gt 0) }, $true))
    $d += "    the runner defines Invoke-LamResultPlacement $($u53Fns['Invoke-LamResultPlacement'].Count) time(s), Invoke-LamResultArchiveFiling $($u53Fns['Invoke-LamResultArchiveFiling'].Count) time(s); calls the filing in its placed branch: $($u53Call.Count) time(s) (expect 1, 1, 1)`n"
    if ($u53Fns['Invoke-LamResultPlacement'].Count -ne 1) { throw "the runner defines $($u53Fns['Invoke-LamResultPlacement'].Count) function(s) named Invoke-LamResultPlacement" }
    $u53Doc = "verdict: PASS`nid: D-V-A-1`nvalidates: A-1`nchecks:`n  - one`n"
    $u53Lines = { param([string]$Disp, [string]$Sha, [int]$Bytes)
        $sp = [ordered]@{ event = 'spawn'; seq = 1; kind = 'validator'; role = 'qa-validator'; dispatch_id = $Disp }
        $cp = [ordered]@{ event = 'complete'; seq = 1; kind = 'validator'; role = 'qa-validator'; dispatch_id = $Disp; validates = 'A-1'; round = 1; verdict = 'PASS'
                          result_path = 'tests/lam/validator-A-1.result.yaml'; result_bytes = $Bytes; result_sha256 = $Sha }
        return (($sp | ConvertTo-Json -Compress) + "`n" + ($cp | ConvertTo-Json -Compress) + "`n")
    }
    # the snapshot driver: as every verb derives the state, inside the writer's scope under the strict mode the hooks'
    # library sets; the writer's own canonical JSON printed, nothing written
    $u53Snap = @'
#Requires -Version 5.1
param([Parameter(Mandatory = $true)][string]$Lib, [Parameter(Mandatory = $true)][string]$Root)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
Set-StrictMode -Version Latest
. $Lib
$s = Get-MissionSnapshotState -Root $Root
[Console]::Out.Write((ConvertTo-MissionCanonicalJson $s))
'@
    $u53SnapPath = Join-Path $pRoot 'u53-snap.ps1'
    Write-W7File $u53SnapPath $u53Snap
    $u53Read = { param([string]$Name, [bool]$File)
        $base = Join-Path $pRoot ('u53-' + $Name)
        $m = Join-Path $base 'm'
        $wt = Join-Path $base 'wt'
        Write-W7File (Join-Path $m '.mission\mission.yaml') "id: m-w7-u53-$Name`nname: u53`nstate: Executing`ncurrent_milestone: M-2`ncurrent_spec_version: 1`n"
        Write-W7File (Join-Path $m '.mission\spec\current.txt') 'v001'
        Write-W7File (Join-Path $m '.mission\spec\v001.yaml') ("version: 1`nfeatures:`n  - id: F-1`n    title: f-1`nmilestones:`n  - id: M-1`n    title: m-1`n    status: done`n" +
            "    contract_assertion_ids: [A-1]`n  - id: M-2`n    title: m-2`n    status: pending`n    contract_assertion_ids: []`n")
        Write-W7File (Join-Path $m '.mission\contract\assertions\A-1.yaml') "id: A-1`nfeature_id: F-1`nmilestone_id: M-1`n"
        Write-W7File (Join-Path $wt 'tests\lam\validator-A-1.result.yaml') $u53Doc
        # the runner's placement, then (1.3.3) its filing, as the runner calls them
        $disp = "D-U53-$($Name.ToUpper())"
        $o = & {
            param($PlaceText, $FileText, $Src, $Dst, $Root, $DoFile, $Disp)
            . ([scriptblock]::Create($PlaceText))
            $pl = Invoke-LamResultPlacement -Source $Src -Destination $Dst
            $fl = $null
            if ($DoFile -and $FileText) {
                . ([scriptblock]::Create($FileText))
                $fl = Invoke-LamResultArchiveFiling -MissionRoot $Root -Placed $pl.destination -Dispatch $Disp
            }
            return [pscustomobject]@{ placement = $pl; filing = $fl }
        } $u53Fns['Invoke-LamResultPlacement'][0].Extent.Text $(if ($u53Fns['Invoke-LamResultArchiveFiling'].Count -eq 1) { $u53Fns['Invoke-LamResultArchiveFiling'][0].Extent.Text } else { $null }) `
            (Join-Path $wt 'tests\lam\validator-A-1.result.yaml') (Join-Path $m 'tests\lam\validator-A-1.result.yaml') $m $File $disp
        # the ceremony's complete line, binding the placed copy's bytes; then the working copy removed
        Write-W7File (Join-Path $m '.mission-runtime\lam\spawn-ledger.jsonl') (& $u53Lines $disp $o.placement.copy_sha256 ([int]$o.placement.bytes))
        Remove-Item -LiteralPath (Join-Path $m 'tests\lam\validator-A-1.result.yaml') -Force
        $snap = Invoke-W7Native -Exe $psExe -Argv @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $u53SnapPath,
                                                     '-Lib', (Join-Path $repoRoot 'tools\lam\mission-telemetry.ps1'), '-Root', $m)
        $s = $null; try { $s = (@($snap.out) -join "`n") | ConvertFrom-Json } catch { $s = $null }
        $ad = if ($s) { $s.assertion_detail.'A-1' } else { $null }
        return [pscustomobject]@{ placement = $o.placement.outcome; filing = $(if ($o.filing) { "$($o.filing.outcome) $($o.filing.rel)" } else { '(no filing)' })
                                  status = $(if ($s) { $s.assertions.'A-1' } else { "(no snapshot: exit $($snap.code) $((@($snap.out) | Select-Object -Last 2) -join ' | '))" })
                                  evidence = $(if ($ad) { $ad.evidence } else { $null }); path = $(if ($ad) { $ad.evidence_path } else { $null }); reason = $(if ($ad) { $ad.reason } else { $null })
                                  wcGone = -not (Test-Path -LiteralPath (Join-Path $m 'tests\lam\validator-A-1.result.yaml')) }
    }
    $g = & $u53Read 'a' $true
    $wantPath = '.mission-runtime/lam/validators/D-U53-A/validator-A-1.result.yaml'
    $okG = ($u53Fns['Invoke-LamResultArchiveFiling'].Count -eq 1) -and ($u53Call.Count -eq 1) -and ($g.placement -ceq 'placed') -and $g.wcGone -and
           ($g.status -ceq 'green') -and ($g.evidence -ceq 'archive copy') -and ($g.path -ceq $wantPath)
    $d += "    after a 1.3.3 placement (placement $($g.placement), filing $($g.filing)), the working copy removed ($($g.wcGone)): A-1 $($g.status), evidence '$($g.evidence)' at $($g.path) (expect green, 'archive copy' at $wantPath) -> $okG`n"
    $p = & $u53Read 'p' $false
    $okP = ($p.placement -ceq 'placed') -and $p.wcGone -and ($p.status -ceq 'green') -and ($p.evidence -ceq 'record alone')
    $d += "    planted (the same steps, the filing left out -- a 1.3.2 placement): A-1 $($p.status), evidence '$($p.evidence)' (expect green, 'record alone') -> $okP`n"
    Check -Id 'U-53' -Title $t53 -Ok ($okG -and $okP) -Detail $d
} catch { Write-W7Threw 'U-53' $_ } }

# U-54 -- RELEASE-6 R6-1 and R6-2 (1.3.4), register row 651: A DISPATCH GATE THE RUNNER CONSUMES AT SPAWN IS SHOWN CONSUMED.
# Read through tools\tests\cli\test_dispatch_gate_consumed.py, which drives the real runner (tools\lam\mission-dispatch.ps1)
# with stub seams in a registered stream of its own: a dispatch gate written from `mission-gate approve -Kind dispatch
# -ComposeOnly` bytes, then two spawns of its round -- ONE gate_consumed line (gate_id dispatch-<id>, kind dispatch,
# consumed_at the stamp) at the first, none at the second; an unregistered checkout gets none and its spawn is unchanged; a
# line that cannot be written is said in one runner line and the spawn stands. R6-2: per gate kind, whether its consume path
# writes gate_consumed (push, amendment-material, reclose, dispatch do; halt-ruling, witness-attested, supersession and
# completion-acceptance have no consume path). Fixture-free: the U fixture is not needed. Skipped by name where the file or
# the service's interpreter is not in this checkout (an installed framework ships no tools\tests).
if (Want 'U-54') { try {
    $t54 = 'R6-1, R6-2 (row 651): a dispatch gate the runner consumes at spawn writes ONE gate_consumed line to a registered feed (none at a later spawn, none unregistered, a failed write said and the spawn standing); per gate kind, its consume path and the line'
    $f54 = Join-Path $repoRoot 'tools\tests\cli\test_dispatch_gate_consumed.py'
    $why54 = ''
    if (-not (Test-Path -LiteralPath $f54 -PathType Leaf)) { $why54 = "tools\tests\cli\test_dispatch_gate_consumed.py is not in this checkout (an installed framework ships no tools\tests)" }
    elseif (-not (Test-Path -LiteralPath $pPy -PathType Leaf)) { $why54 = "no interpreter at tools\ui\.venv\Scripts\python.exe" }
    if ($why54) { Check -Id 'U-54' -Title $t54 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $why54" }
    else {
        $r54 = Invoke-W7Native -Exe $pPy -Argv @('-m', 'pytest', $f54, '-q', '-rfE', '-p', 'no:cacheprovider') -Cwd (Join-Path $repoRoot 'tools') `
               -Env @{ PYTHONDONTWRITEBYTECODE = '1'; PSModulePath = $null; VANGUARD_HOME = $null; CLAUDE_PROJECT_DIR = $null; MISSION_DISPATCH_ID = $null }
        $tail54 = @($r54.out | Where-Object { $_ -match '(passed|failed|error|^FAILED|^ERROR)' })
        Check -Id 'U-54' -Title $t54 -Ok ($r54.code -eq 0) -Detail ("    pytest exit $($r54.code)`n" + (($tail54 | ForEach-Object { "      $_" }) -join "`n") + "`n")
    }
} catch { Write-W7Threw 'U-54' $_ } }

} catch { Write-W7TopThrew 'region 2 of 4, the P members' $_ }
finally { if ($pAny -and -not $KeepFixture) { $script:pRootToRemove = $pRoot } }

# -Only naming V-, L- and the fixture-free P members alone: the U fixture below is not needed, and not built.
if ($Only.Count -and -not @($Only | Where-Object { $_ -notlike 'V-*' -and $_ -notlike 'L-*' -and $pFree -notcontains $_ }).Count) {
    if ($script:pRootToRemove) { Remove-Item -LiteralPath $script:pRootToRemove -Recurse -Force -ErrorAction SilentlyContinue }
    Write-W7Close
    exit $failures
}

try {   # TOP-LEVEL REGION 3 of 4: the U fixture (Write-W7TopThrew)
# =================================================================================================
# THE FIXTURE
# =================================================================================================
$T  = Join-Path ([System.IO.Path]::GetTempPath()) ('w7' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$H  = Join-Path $T 'h'
$H2 = Join-Path $T 'h2'
$S  = Join-Path $T 's'
$F  = Join-Path $T 'f'
$W  = Join-Path $T 'w'
New-Item -ItemType Directory -Path $T -Force | Out-Null
Write-Host "fixture   : $T"

$fx = [ordered]@{}
# 1. the smoke mission
$b = Invoke-W7 -File (Join-Path $repoRoot 'tools\lam\build-smoke-mission.ps1') -Argv @('-SmokeRoot', $S) -Env @{ VANGUARD_HOME = $H; LAM_SMOKE_ROOT = $null }
$fx['smoke built (build-smoke-mission exit 0)'] = ($b.code -eq 0)
if ($b.code -ne 0) { Write-Host ("  smoke build output (tail):`n    " + (($b.out | Select-Object -Last 12) -join "`n    ")) }
$fx['smoke build seconds'] = [int]($b.ms / 1000)

# 2. the framework files the fixture's verbs run, copied to the paths the installer gives them
$copyRel = @('tools\mission-lib.ps1', 'tools\mission-ledger-append.ps1', 'tools\mission-spec-bump.ps1', 'tools\mission-spec-accept.ps1', 'tools\mission-design-start.ps1',
             'tools\mission-verify.ps1', 'tools\lam\mission-telemetry.ps1', 'tools\lam\mission-gate.ps1', 'tools\lam\lam-gate-class.ps1',
             'tools\lam\lam-verify-admission.ps1', 'docs\framework\evidence-manifest.schema.json',
             'tools\mission-dispatch.ps1', 'tools\lam\transcribe-validator-results.ps1', 'tools\lam\transcribe_validator_results.py',
             'tools\lam\commit_ledger.py', 'tools\lam\emit-mission-event.ps1',
             # RELEASE-5 reading 3, amendment 1, ruling (af): every installed file the 1.3.1 snapshot writer reads its rules
             # from (tools\lam\mission-telemetry.ps1: the close tool it lifts the ledger's reader from, the stop evaluator it
             # lifts the HALT rule from, and the legacy census it reads beside the evaluator) -- as an installed project holds them
             'tools\mission-close-milestone.ps1', 'tools\lam\mission-goal-check.ps1', 'tools\lam\legacy-halt-census.txt')
foreach ($sub in @('tools\evidence-hooks-next\hooks', 'tools\framework\hooks')) {
    foreach ($fi in @(Get-ChildItem -LiteralPath (Join-Path $repoRoot $sub) -Recurse -File -ErrorAction SilentlyContinue)) {
        $copyRel += $fi.FullName.Substring($repoRoot.Length).TrimStart('\')
    }
}
function Copy-W7Framework { param([string]$Dest)
    $missing = @()
    foreach ($rel in $copyRel) {
        $src = Join-Path $repoRoot $rel
        if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { $missing += $rel; continue }
        $dst = Join-Path $Dest $rel
        $dd = Split-Path -Parent $dst
        if (-not (Test-Path -LiteralPath $dd)) { New-Item -ItemType Directory -Path $dd -Force | Out-Null }
        [System.IO.File]::WriteAllBytes($dst, [System.IO.File]::ReadAllBytes($src))
    }
    return $missing
}
$missingS = @()
if (Test-Path -LiteralPath $S) {
    $missingS = Copy-W7Framework -Dest $S
    $null = Invoke-W7Git $S @('add', '--', 'tools', 'docs')
    $cm = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: the framework files the verbs run')
    $fx['framework files committed into the smoke mission'] = ($cm.code -eq 0)
}
$fx['framework files absent from this checkout'] = $(if ($missingS.Count) { $missingS -join ', ' } else { '(none)' })

# 3. registration -- Register-MissionCheckout, the function mission init calls
$regScript = Join-Path $T 'reg.ps1'
Write-W7File $regScript @'
param([string]$Root, [string]$Lib)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Lib)) { Write-Output "NO-REGISTER-FUNCTION: $Lib"; exit 4 }
. $Lib
$r = Register-MissionCheckout -Root $Root
Write-Output ("REGISTERED " + ($r | ConvertTo-Json -Compress))
exit 0
'@
$rg = Invoke-W7 -File $regScript -Argv @('-Root', $S, '-Lib', (Join-Path $S 'tools\lam\mission-telemetry.ps1')) -Env @{ VANGUARD_HOME = $H }
$fx['smoke registered (Register-MissionCheckout)'] = ($rg.code -eq 0)
$fx['telemetry folder present in the smoke mission'] = (Test-Path -LiteralPath (Join-Path $S '.mission-runtime\telemetry') -PathType Container)
$hostId = ''
if (Test-Path -LiteralPath (Join-Path $H 'host-id')) { $hostId = ([System.IO.File]::ReadAllText((Join-Path $H 'host-id'))).Trim() }
$fx['host-id'] = $(if ($hostId) { $hostId } else { '(absent)' })
$smokeMissionId = ''
if (Test-Path -LiteralPath (Join-Path $S '.mission\mission.yaml')) {
    $mm = [regex]::Match([System.IO.File]::ReadAllText((Join-Path $S '.mission\mission.yaml')), '(?m)^id:\s*(\S+)')
    if ($mm.Success) { $smokeMissionId = $mm.Groups[1].Value }
}

# 4. the fresh init checkout f\, under its own home h2\ (U-13's before/after is taken here)
New-Item -ItemType Directory -Path $F -Force | Out-Null
$h2Before = Test-Path -LiteralPath (Join-Path $H2 'host-id')
$fi1 = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $F) -Env @{ VANGUARD_HOME = $H2 }
$h2After = Test-Path -LiteralPath (Join-Path $H2 'host-id')
$h2Bytes1 = if ($h2After) { [System.IO.File]::ReadAllBytes((Join-Path $H2 'host-id')) } else { [byte[]]@() }
$fx['mission init of f exit 0'] = ($fi1.code -eq 0)
$missingF = Copy-W7Framework -Dest $F
$null = Invoke-W7Git $F @('init', '-q')
$null = Invoke-W7Git $F @('add', '-A')
$fc = Invoke-W7Git $F @('commit', '-q', '-m', 'w7 fixture: the installed framework files and the initialised mission')
$fx['f committed'] = ($fc.code -eq 0)

# 5. the fresh init checkout x\, under h2\: the verbs whose cores are Python or git (see .DESCRIPTION)
$X  = Join-Path $T 'x'
$XO = Join-Path $T 'xo.git'
$basePy = Join-Path $repoRoot 'tools\ui\.venv\Scripts\python.exe'
$xEnv = @{ VANGUARD_HOME = $H2; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
New-Item -ItemType Directory -Path $X -Force | Out-Null
$xi = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $X) -Env @{ VANGUARD_HOME = $H2 }
$fx['mission init of x exit 0'] = ($xi.code -eq 0)
$null = Copy-W7Framework -Dest $X
$xm = Join-Path $X '.mission\mission.yaml'
if (Test-Path -LiteralPath $xm) { Write-W7File $xm (([System.IO.File]::ReadAllText($xm)) -replace '(?m)^state:\s*\S+', 'state: Executing') }
# THE LOM ENTRY RUNS <project>\tools\ui\.venv\Scripts\python.exe: a venv of this checkout's own interpreter, made
# --without-pip (no network), and the STUB core beside it -- what the real core leaves for the entry, nothing more.
# (RELEASE-4 S3 F-P1-fix: with no tools\ui\.venv interpreter in this checkout -- a project installed with -SkipPythonSet -- the
# venv is not made and the fixture says so; F-0 then reads it, never a throw that ends the reading.)
if (Test-Path -LiteralPath $basePy -PathType Leaf) {
    $xv = Invoke-W7Native -Exe $basePy -Argv @('-m', 'venv', '--without-pip', (Join-Path $X 'tools\ui\.venv'))
    $fx['x: the venv the LOM entry runs (exit 0)'] = ($xv.code -eq 0)
} else { $fx['x: the venv the LOM entry runs (exit 0)'] = $false; $fx['x: the venv not made'] = 'no tools\ui\.venv\Scripts\python.exe in this checkout' }
Write-W7File (Join-Path $X 'tools\worker-runner\dispatch_entry.py') @'
import json, os, sys, time, uuid
# THE WP-7 STUB CORE: the committed brief the real runner writes before its spawn -- its target list, then an
# operator note carrying a bullet of the targets' own shape -- then "the worker's run": the stub waits, up to 30 s,
# to SEE its dispatch_opened in the feed WHILE IT RUNS, and says whether it did; then the DispatchResult the real core
# prints on return. W7_CORE_MODE=refused: refused before the brief, exit 2. crash: the brief, then an uncaught raise.
args = json.load(open(sys.argv[1], encoding="utf-8"))
mode = os.environ.get("W7_CORE_MODE", "open")
if args.get("dry_run"):
    print("w7 stub core: a dry run, nothing spawned")
    sys.exit(0)
did = args.get("dispatch_id") or str(uuid.uuid4())
targets = args.get("assertion_targets") or ["A-W7-T1", "A-W7-T2"]
if mode in ("open", "crash"):
    d = os.path.join(args["project_root"], ".mission", "dispatches", did)
    os.makedirs(d)
    with open(os.path.join(d, "task-brief.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# Task Brief -- " + args["feature_id"] + "\n\n## Artifacts to read\n\n- **Assertion targets** (must pass):\n")
        for t in targets:
            f.write("    - `" + t + "` -> `.mission/contract/assertions/" + t + ".yaml`\n")
        f.write("\n## Operator note (out-of-contract)\n\nThe prior worker:\n    - `the prior worker stubbed the migration` -> do it properly\n")
if mode == "crash":
    raise RuntimeError("w7 stub core: died after its brief")
if mode == "open":
    feed = os.path.join(args["project_root"], ".mission-runtime", "telemetry", "events.jsonl")
    seen = False
    for _ in range(150):
        try:
            with open(feed, "r", encoding="utf-8") as fh:
                seen = any('"kind":"dispatch_opened"' in ln and did in ln for ln in fh)
        except OSError:
            seen = False
        if seen:
            break
        time.sleep(0.2)
    print("w7 stub core: dispatch_opened seen while the core ran: " + str(seen))
code = 0 if mode == "open" else 2
print(json.dumps({"exit_code": code, "dispatch_id": did, "worktree_id": "wt-w7" if mode == "open" else None,
                  "validation_report": None, "error": None if mode == "open" else "w7 stub core: refused before the brief"}, indent=2))
sys.exit(code)
'@
# THE VALIDATOR RESULT WRITER'S INPUTS: two contract assertions of F-W7, two results bound on the spawn ledger by their
# complete lines' result_sha256 (A-W7-T1 PASS at round 1, A-W7-T2 REFUTED at round 2), and an empty store.
$xLedger = New-Object System.Text.StringBuilder
foreach ($a in @(@{ id = 'A-W7-T1'; verdict = 'PASS'; seq = 7001; round = 1 }, @{ id = 'A-W7-T2'; verdict = 'REFUTED'; seq = 7002; round = 2 })) {
    Write-W7File (Join-Path $X ".mission\contract\assertions\$($a.id).yaml") "id: $($a.id)`nfeature_id: F-W7`nmilestone_id: M-W7`n"
    $rp = Join-Path $X "tests\lam\validator-$($a.id).result.yaml"
    Write-W7File $rp "verdict: $($a.verdict)`nchecks: the WP-7 fixture's result for $($a.id)`n"
    [void]$xLedger.Append((([ordered]@{ event = 'spawn'; seq = $a.seq; validates = $a.id; round = $a.round; dispatch_id = "w7-val-$($a.seq)" }) | ConvertTo-Json -Compress) + "`n")
    [void]$xLedger.Append((([ordered]@{ event = 'complete'; seq = $a.seq; validates = $a.id; round = $a.round; tip_judged = '0123456789abcdef0123456789abcdef01234567'
                                        result_sha256 = (Get-W7Sha $rp); verdict = $a.verdict }) | ConvertTo-Json -Compress) + "`n")
}
Write-W7File (Join-Path $X '.mission-runtime\lam\spawn-ledger.jsonl') $xLedger.ToString()
$xStore = Join-Path $X '.mission\validator-results\manifest.json'
if (-not (Test-Path -LiteralPath $xStore)) { Write-W7File $xStore "{`n  `"entries`": []`n}`n" }
# THE COMMIT LEDGER the composer appends to (it creates none)
Write-W7File (Join-Path $X '.mission-runtime\lam\commit-ledger.jsonl') ''
$null = Invoke-W7Git $X @('init', '-q')
$null = Invoke-W7Git $X @('add', '-A')
$xc = Invoke-W7Git $X @('commit', '-q', '-m', 'w7 fixture: the installed framework files, the initialised mission in Executing, the stub core and the results')
$fx['x committed'] = ($xc.code -eq 0)
# THE PRE-PUSH DECIDER, installed as git's hook the way the runner installs it (its wrapper, from the library's own
# definition), and the bare origin it publishes to.
$ppScript = Join-Path $T 'pp.ps1'
Write-W7File $ppScript @'
param([string]$Root, [string]$Lib, [string]$Decider)
$ErrorActionPreference = 'Stop'
. $Lib
$hd = Get-EvidenceEffectiveHooksPath -Root $Root
if (-not (Test-Path -LiteralPath $hd)) { New-Item -ItemType Directory -Path $hd -Force | Out-Null }
[System.IO.File]::WriteAllText((Join-Path $hd 'pre-push'), (Get-EvidencePrePushWrapperText -DeciderPath $Decider), (New-Object System.Text.UTF8Encoding($false)))
Write-Output ("INSTALLED " + (Join-Path $hd 'pre-push'))
exit 0
'@
$ppi = Invoke-W7 -File $ppScript -Argv @('-Root', $X, '-Lib', (Join-Path $hooksDir 'lib\evidence-common.ps1'), '-Decider', (Join-Path $hooksDir 'evidence-pre-push.ps1'))
$fx['x: the pre-push decider installed'] = ($ppi.code -eq 0)
$xob = Invoke-W7Git $T @('init', '--bare', '-q', $XO)
$fx['x: the bare origin'] = ($xob.code -eq 0)

$detail = ''
foreach ($k in $fx.Keys) { $detail += ("    {0,-52} {1}`n" -f $k, $fx[$k]) }
# AN INSTALLED FRAMEWORK carries neither mission.ps1 nor VERSION: they stay in the release tree (INSTALL.md section 4).
# F-0's f\ and x\ checkouts cannot be made here, so F-0 and the members that read them SKIP BY NAME, counted, never
# passed; the smoke mission's part of the fixture stands, and the members that read only it are measured.
$w7NoRelease = @(@('mission.ps1', 'VERSION') | Where-Object { -not (Test-Path -LiteralPath (Join-Path $repoRoot $_) -PathType Leaf) })
if ($w7NoRelease.Count) {
    $w7Why = "$($w7NoRelease -join ' and ') not in this checkout (an installed framework: they stay in the release tree), so the fresh init checkouts f\ and x\ cannot be made (UI-1 S4 P-6)"
    Check -Id 'F-0' -Title 'the fixture: a built smoke mission with VANGUARD_HOME inside the per-run root, registered; a fresh init checkout' -Ok $false -Skipped `
          -Detail ($detail + "    SKIPPED BY NAME: $w7Why")
    foreach ($id in @($script:MSkipIds | Where-Object { Want $_ })) {
        Check -Id $id -Title 'a member that reads the fresh init checkouts mission.ps1 makes' -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $w7Why"
    }
    $script:MSkipped = $true
} else {
Check -Id 'F-0' -Title 'the fixture: a built smoke mission with VANGUARD_HOME inside the per-run root, registered; a fresh init checkout' `
      -Ok ([bool]$fx['smoke built (build-smoke-mission exit 0)'] -and [bool]$fx['smoke registered (Register-MissionCheckout)'] -and [bool]$fx['mission init of f exit 0'] -and $hostId -and
           [bool]$fx['mission init of x exit 0'] -and [bool]$fx['x: the venv the LOM entry runs (exit 0)'] -and [bool]$fx['x committed'] -and [bool]$fx['x: the pre-push decider installed'] -and [bool]$fx['x: the bare origin']) `
      -Detail ($detail + "    (members run whatever F-0 says: a member that cannot reach its subject reads RED on its own line)")
}
} catch { Write-W7TopThrew 'region 3 of 4, the U fixture (F-0)' $_ }

try {   # TOP-LEVEL REGION 4 of 4: the U members (Write-W7TopThrew)
$EP = Get-W7FeedPath -Root $S

# =================================================================================================
# U-1 -- the schema file
# =================================================================================================
if (Want 'U-1') { try {
    $d = ''
    $ok = $true
    $parsed = $null
    try { $parsed = [System.IO.File]::ReadAllText($schemaPath) | ConvertFrom-Json } catch { $parsed = $null }
    $d += "    $schemaPath parses: $($null -ne $parsed)`n"
    if ($null -eq $parsed) { $ok = $false }
    $em = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'docs\framework\evidence-manifest.schema.json')) | ConvertFrom-Json
    $draftOk = ($null -ne $parsed) -and ((Get-W7Has $parsed '$schema')) -and ([string]$parsed.'$schema' -ceq [string]$em.'$schema')
    $d += "    draft: $(if ($parsed) { $parsed.'$schema' }) vs evidence-manifest $($em.'$schema') -> $draftOk`n"
    if (-not $draftOk) { $ok = $false }
    # THE KIND LIST, BY GREP OF SS14's KINDS TABLE -- never a literal here.
    $es = [System.IO.File]::ReadAllLines((Join-Path $repoRoot 'docs\framework\expanded-schemas.md'))
    $kinds = @(); $inSec = $false; $inTable = $false
    foreach ($ln in $es) {
        if ($ln -match '^## 14\. Mission Event') { $inSec = $true; continue }
        if ($inSec -and $ln -match '^## ') { break }
        if ($inSec -and $ln -match '^\*\*Kinds and payloads') { $inTable = $true; continue }
        if ($inTable -and $ln -match '^\*\*') { break }
        if ($inTable -and $ln -match '^\|\s*(`[a-z_]+`(?:\s*/\s*`[a-z_]+`)*)\s*\|') {
            foreach ($km in [regex]::Matches($Matches[1], '`([a-z_]+)`')) { $kinds += $km.Groups[1].Value }
        }
    }
    $covered = @{}
    if ($parsed -and (Get-W7Has $parsed 'allOf')) {
        foreach ($blk in @($parsed.allOf)) {
            if (-not (Get-W7Has $blk 'if')) { continue }
            $kp = $null
            if ((Get-W7Has $blk.if 'properties') -and (Get-W7Has $blk.if.properties 'kind')) { $kp = $blk.if.properties.kind }
            if ($null -eq $kp) { continue }
            if (Get-W7Has $kp 'const') { $covered[[string]$kp.const] = $true }
            if (Get-W7Has $kp 'enum') { foreach ($e in @($kp.enum)) { $covered[[string]$e] = $true } }
        }
    }
    $unc = @($kinds | Where-Object { -not $covered.ContainsKey($_) })
    $d += "    kinds in SS14's table (by grep): $($kinds.Count) -- $($kinds -join ', ')`n"
    $d += "    kinds with no if/then block: $(if ($unc.Count) { $unc -join ', ' } else { '(none)' })`n"
    if ($kinds.Count -lt 10 -or $unc.Count -gt 0) { $ok = $false }
    Check -Id 'U-1' -Title "the schema file parses, declares the evidence manifest's draft, and covers every kind SS14's table names" -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-1' $_ } }

# =================================================================================================
# U-2 -- PostToolUse emits one tool_call per invocation
# =================================================================================================
if (Want 'U-2') { try {
    $sess = 'w7u2-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $before = Get-W7Feed -Root $S
    $exits = @(); $paths = @()
    foreach ($i in 1..3) {
        $fp = Join-Path $S "src\w7-u2-$i.txt"
        $paths += $fp
        $r = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess -Tool 'Write' -ToolInput @{ file_path = $fp; content = 'x' }) -Root $S -Dispatch 'w7-u2' -VHome $H
        $exits += $r.code
    }
    $after = Get-W7Feed -Root $S
    $new = @(Get-W7Kind ($after | Select-Object -Skip $before.Count) 'tool_call' | Where-Object { $_.obj.payload.session_id -eq $sess })
    $d = "    hook exits: $($exits -join ', ')   new tool_call lines for this session: $($new.Count) (expect 3)`n"
    $ok = ($new.Count -eq 3) -and (@($exits | Where-Object { $_ -ne 0 }).Count -eq 0)
    for ($i = 0; $i -lt $new.Count; $i++) {
        $pl = $new[$i].obj.payload
        $pOk = (@($pl.paths).Count -eq 1) -and ([string]@($pl.paths)[0] -ceq $paths[$i])
        $hyg = -not ((Get-W7Has $pl 'stdout') -or (Get-W7Has $pl 'stderr') -or (Get-W7Has $pl 'command'))
        $v = Test-W7Line $new[$i]
        $d += "    [$i] paths=$(@($pl.paths) -join ';')  equal to the captured file_path: $pOk   no stdout/stderr/command key: $hyg   validates: $(-not $v) $v`n"
        if (-not ($pOk -and $hyg -and -not $v)) { $ok = $false }
    }
    Check -Id 'U-2' -Title 'PostToolUse: one tool_call per invocation; paths = the captured arguments; no stdout, stderr or command key' -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-2' $_ } }

# =================================================================================================
# U-3 -- session lifecycle: session_start, dispatch_finalized at Stop, session_stop at SessionEnd (UI-2 S2 B-14), compact
# =================================================================================================
if (Want 'U-3') { try {
    $sess = 'w7u3-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $did = 'w7-u3-' + $sess.Substring(5)
    $b0 = Get-W7Feed -Root $S
    $r1 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess -Tool 'Read' -ToolInput @{ file_path = (Join-Path $S 'README.md') }) -Root $S -Dispatch $did -VHome $H
    $a1 = Get-W7Feed -Root $S
    $n1 = @($a1 | Select-Object -Skip $b0.Count | Where-Object { $_.obj -and (Get-W7Has $_.obj.payload 'session_id') -and $_.obj.payload.session_id -eq $sess })
    $startOk = ($n1.Count -eq 2) -and ($n1[0].obj.kind -eq 'session_start') -and ($n1[1].obj.kind -eq 'tool_call') -and ([int64]$n1[0].obj.seq -lt [int64]$n1[1].obj.seq)
    $d = "    first PostToolUse of the session: kinds $(@($n1 | ForEach-Object { $_.obj.kind }) -join ', ') (expect session_start, tool_call)  -> $startOk`n"
    # Stop
    $r2 = Invoke-W7Hook -Hook 'evidence-stop-finalize.ps1' -Payload @{ session_id = $sess; hook_event_name = 'Stop'; stop_hook_active = $false } -Root $S -Dispatch $did -VHome $H
    $a2 = Get-W7Feed -Root $S
    $n2 = @($a2 | Select-Object -Skip $a1.Count | Where-Object { $_.obj -and @('session_stop', 'dispatch_finalized') -contains $_.obj.kind })
    $man = Join-Path $S ".mission-runtime\evidence\$did\manifest.json"
    $manEc = -1
    if (Test-Path -LiteralPath $man) { try { $manEc = [int](([System.IO.File]::ReadAllText($man) | ConvertFrom-Json).entry_count) } catch { $manEc = -2 } }
    # UI-2 S2 B-14 (register row 528): Stop is a TURN's end -- the seal and dispatch_finalized, never session_stop; the
    # session's end is SessionEnd's, which says session_stop with the manifest as it is on disk
    $r2e = Invoke-W7Hook -Hook 'evidence-session-end.ps1' -Payload @{ session_id = $sess; hook_event_name = 'SessionEnd'; reason = 'other' } -Root $S -Dispatch $did -VHome $H
    $a2e = Get-W7Feed -Root $S
    $n2e = @($a2e | Select-Object -Skip $a2.Count | Where-Object { $_.obj -and @('session_stop', 'dispatch_finalized') -contains $_.obj.kind })
    $stopOk = ($n2.Count -eq 1) -and ($n2[0].obj.kind -eq 'dispatch_finalized') -and ($n2[0].obj.payload.dispatch_id -eq $did) -and
              ($n2e.Count -eq 1) -and ($n2e[0].obj.kind -eq 'session_stop') -and ([string]$n2e[0].obj.payload.session_id -ceq $sess) -and
              ([int]$n2e[0].obj.payload.entry_count -eq $manEc) -and ($n2e[0].obj.payload.manifest_state -eq 'FINALIZED')
    $d += "    Stop (exit $($r2.code)): kinds $(@($n2 | ForEach-Object { $_.obj.kind }) -join ', ') (expect dispatch_finalized only: a turn's end, B-14)`n"
    $d += "    SessionEnd (exit $($r2e.code)): kinds $(@($n2e | ForEach-Object { $_.obj.kind }) -join ', ') (expect session_stop)`n"
    if ($n2e.Count -ge 1) { $d += "      session_stop manifest_state=$($n2e[0].obj.payload.manifest_state) entry_count=$($n2e[0].obj.payload.entry_count); manifest on disk entry_count=$manEc -> $stopOk`n" }
    $n2 = @($n2) + @($n2e); $a2 = $a2e
    # PreCompact
    $tr = Join-Path $T 'tr.jsonl'
    Write-W7File $tr ('{"type":"user","message":"w7 transcript ' + $sess + '"}' + "`n")
    $trSha = Get-W7Sha $tr
    $r3 = Invoke-W7Hook -Hook 'evidence-pre-compact.ps1' -Payload @{ session_id = $sess; hook_event_name = 'PreCompact'; transcript_path = $tr; trigger = 'manual' } -Root $S -Dispatch $did -VHome $H
    $a3 = Get-W7Feed -Root $S
    $n3 = @(Get-W7Kind ($a3 | Select-Object -Skip $a2.Count) 'compact')
    $cOk = ($n3.Count -eq 1) -and ($n3[0].obj.payload.transcript_sha256 -ceq $trSha) -and ($n3[0].obj.payload.session_id -eq $sess)
    $d += "    PreCompact (exit $($r3.code)): compact lines $($n3.Count) (expect 1); transcript_sha256 = the transcript's sha256 ($trSha): $cOk`n"
    $vbad = @(@($n1) + @($n2) + @($n3) | ForEach-Object { Test-W7Line $_ } | Where-Object { $_ })
    $d += "    lines that do not validate: $($vbad.Count) $($vbad -join '; ')`n"
    # CONCURRENT FIRST CALLS of one new session (validator round 2, A-ANY-9): four PostToolUse processes at once
    # must say session_start ONCE, and each its own tool_call.
    $sessC = 'w7u3c-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $payC = Join-Path $T 'u3c.json'
    Write-W7File $payC ((New-W7ToolPayload -Session $sessC -Tool 'Read' -ToolInput @{ file_path = (Join-Path $S 'README.md') }) | ConvertTo-Json -Compress -Depth 8)
    $savedC = @{ C = $env:CLAUDE_PROJECT_DIR; M = $env:MISSION_DISPATCH_ID; V = $env:VANGUARD_HOME }
    $env:CLAUDE_PROJECT_DIR = $S; $env:MISSION_DISPATCH_ID = 'w7-u3c'; $env:VANGUARD_HOME = $H
    $procsC = @()
    try {
        foreach ($ci in 1..4) {
            $procsC += Start-Process -FilePath $psExe -ArgumentList (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + (Join-Path $hooksDir 'evidence-post-tool-use.ps1') + '"')) -join ' ') `
                                     -RedirectStandardInput $payC -RedirectStandardOutput (Join-Path $T "u3c-$ci.out") -PassThru -WindowStyle Hidden
        }
    } finally { $env:CLAUDE_PROJECT_DIR = $savedC.C; $env:MISSION_DISPATCH_ID = $savedC.M; $env:VANGUARD_HOME = $savedC.V }
    foreach ($pc in $procsC) { $null = $pc.WaitForExit(180000) }
    $aC = Get-W7Feed -Root $S
    $ssC = @($aC | Where-Object { $_.obj -and $_.obj.kind -eq 'session_start' -and $_.obj.payload.session_id -eq $sessC }).Count
    $tcC = @($aC | Where-Object { $_.obj -and $_.obj.kind -eq 'tool_call' -and $_.obj.payload.session_id -eq $sessC }).Count
    $concOk = ($ssC -eq 1) -and ($tcC -eq 4)
    $d += "    four concurrent first calls of one session: session_start $ssC (expect 1), tool_call $tcC (expect 4) -> $concOk`n"
    Check -Id 'U-3' -Title 'session lifecycle: session_start before the first tool_call; Stop adds dispatch_finalized and no session_stop, SessionEnd adds session_stop (manifest state and count as on disk) (B-14); PreCompact adds compact with the transcript hash' `
          -Ok ($startOk -and $stopOk -and $cOk -and $concOk -and $vbad.Count -eq 0 -and $r1.code -eq 0 -and $r2.code -eq 0 -and $r3.code -eq 0) -Detail $d
} catch { Write-W7Threw 'U-3' $_ } }

# =================================================================================================
# U-4 -- the stage verbs emit, one line each
# =================================================================================================
$ledgerContent = Join-Path $T 'lc.txt'
Write-W7File $ledgerContent 'w7: a ledger entry written by the WP-7 instrument.'
function Invoke-W7LedgerAppend { param([string]$Tag, [string]$Dispatch = 'w7-verb')
    return (Invoke-W7 -File (Join-Path $S 'tools\mission-ledger-append.ps1') -Argv @('-Id', ("w7-" + $Tag + "-" + [guid]::NewGuid().ToString('N').Substring(0, 8)), '-Type', 'lesson', '-Scope', 'framework', '-ContentFile', $ledgerContent) `
            -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = $Dispatch; CLAUDE_PROJECT_DIR = $null } -Cwd $S)
}
# THE VALIDATOR RESULT WRITER, -Write once over x\'s two bound results. U-4 reads its assertion_result lines and U-5 the
# snapshot it offers; an assertion is recorded once, so whichever member runs first drives it and the other reads it.
$script:w7Tx = $null
function Invoke-W7TranscribeOnce {
    if ($script:w7Tx) { return $script:w7Tx }
    # RELEASE-5 reading 3, amendment 2, ruling (ak): under ruling (l) a -Write of verdicts the spawn ledger already binds
    # changes no derived state by itself, so whether its snapshot offer was seen depended on which member had offered one
    # before. The row's own derived-state change -- x's current_milestone moved and committed -- is made immediately before
    # the one -Write, so the -Write's offer finds the state changed whichever member drives it: the row proves that the
    # transcriber offers the snapshot, not that its own write caused a change (the validator's form, seat 4's round 2).
    $txMf = Join-Path $X '.mission\mission.yaml'
    $txMt = [System.IO.File]::ReadAllText($txMf)
    $txMn = if ($txMt -match '(?m)^current_milestone:') { $txMt -replace '(?m)^current_milestone:.*$', 'current_milestone: M-W7-TX' } else { $txMt.TrimEnd() + "`ncurrent_milestone: M-W7-TX`n" }
    Write-W7File $txMf $txMn
    $null = Invoke-W7Git $X @('add', '--', '.mission/mission.yaml'); $null = Invoke-W7Git $X @('commit', '-q', '-m', 'w7 fixture: a new current milestone, immediately before the -Write')
    $b = Get-W7Feed -Root $X
    $r = Invoke-W7 -File (Join-Path $X 'tools\lam\transcribe-validator-results.ps1') -Argv @('-Arc', 'w7', '-Assertion', 'A-W7-T1,A-W7-T2', '-Write', '-PythonExe', $basePy) -Env $xEnv -Cwd $X
    $a = Get-W7Feed -Root $X
    $script:w7Tx = [pscustomobject]@{ run = $r; before = $b; after = $a }
    return $script:w7Tx
}
if (Want 'U-4') { try {
    $d = ''; $ok = $true
    # (a) ledger-append -> ledger_row
    $b0 = Get-W7Feed -Root $S
    $la = Invoke-W7LedgerAppend -Tag 'u4'
    $a0 = Get-W7Feed -Root $S
    $o = Test-W7OneLine $b0 $a0 'ledger_row'
    $ledPath = Join-Path $S '.mission\ledger\entries.jsonl'
    $ledN = @([System.IO.File]::ReadAllLines($ledPath) | Where-Object { $_.Trim() }).Count
    $aOk = $o.ok -and ($la.code -eq 0) -and ([int64]$o.line.payload.entry -eq $ledN) -and ($o.line.payload.type -eq 'lesson') -and ($o.line.source_path -ceq '.mission/ledger/entries.jsonl') -and ($o.line.sha256 -ceq (Get-W7Sha $ledPath))
    $d += "    ledger-append (exit $($la.code)) -> ledger_row lines $($o.count) (expect 1); entry=$(if ($o.line) { $o.line.payload.entry }) ledger lines=$ledN; sha256 = the ledger's: $(if ($o.line) { $o.line.sha256 -ceq (Get-W7Sha $ledPath) }) -> $aOk $($o.bad -join '; ')`n"
    if (-not $aOk) { $ok = $false }
    # (b) spec-accept, then spec-bump, in f\ -> spec_bumped
    $bf = Get-W7Feed -Root $F
    $sa = Invoke-W7 -File (Join-Path $F 'tools\mission-spec-accept.ps1') -Argv @('-ProposalVersion', 'v001', '-Confirm') -Env @{ VANGUARD_HOME = $H2; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null } -Cwd $F
    $af = Get-W7Feed -Root $F
    $o = Test-W7OneLine $bf $af 'spec_bumped'
    $sOk = $o.ok -and ($sa.code -eq 0) -and ($null -eq $o.line.payload.from_version) -and ($o.line.payload.to_version -eq 'v001')
    $d += "    spec-accept v001 in f (exit $($sa.code)) -> spec_bumped lines $($o.count) (expect 1); from=$(if ($o.line) { $o.line.payload.from_version }) to=$(if ($o.line) { $o.line.payload.to_version }) -> $sOk $($o.bad -join '; ')`n"
    if (-not $sOk) { $ok = $false }
    # spec-bump needs Reworking and an operator-authored amendment; the fixture supplies both and commits them.
    $mf = Join-Path $F '.mission\mission.yaml'
    Write-W7File $mf (([System.IO.File]::ReadAllText($mf)) -replace '(?m)^state:\s*\S+', 'state: Reworking')
    Write-W7File (Join-Path $F '.mission\amendments\AM-001-w7.yaml') "id: AM-001`ntitle: w7 fixture amendment`n"
    $null = Invoke-W7Git $F @('add', '-A'); $null = Invoke-W7Git $F @('commit', '-q', '-m', 'w7 fixture: Reworking, and the amendment AM-001')
    Write-W7File (Join-Path $T 'rec.txt') "w7_record: the WP-7 fixture's spec-bump record"
    $bf = Get-W7Feed -Root $F
    $sb = Invoke-W7 -File (Join-Path $F 'tools\mission-spec-bump.ps1') -Argv @('-AmendmentId', 'AM-001', '-RecordFile', (Join-Path $T 'rec.txt'), '-LedgerContentFile', $ledgerContent) -Env @{ VANGUARD_HOME = $H2; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null } -Cwd $F
    $af = Get-W7Feed -Root $F
    $o = Test-W7OneLine $bf $af 'spec_bumped'
    $bOk = $o.ok -and ($sb.code -eq 0) -and ($o.line.payload.from_version -eq 'v001') -and ($o.line.payload.to_version -eq 'v002') -and ($o.line.payload.amendment_id -eq 'AM-001')
    $d += "    spec-bump AM-001 in f (exit $($sb.code)) -> spec_bumped lines $($o.count) (expect 1); $(if ($o.line) { "from=$($o.line.payload.from_version) to=$($o.line.payload.to_version) amendment=$($o.line.payload.amendment_id)" }) -> $bOk $($o.bad -join '; ')`n"
    if (-not $sb.code -eq 0) { $d += "      spec-bump output: $(($sb.out | Select-Object -Last 4) -join ' | ')`n" }
    if (-not $bOk) { $ok = $false }
    # (c) gates. gate_expired END TO END through `list`; mint/consume at the shared emit function (see .DESCRIPTION).
    $gd = Join-Path $S '.mission\gates'
    $head = ((Invoke-W7Git $S @('rev-parse', 'HEAD')).out -join '').Trim()
    $gExp = Join-Path $gd 'push-w7exp.yaml'
    Write-W7File $gExp ("kind: push`ngate_class: build-authorization`nid: w7exp`npush_id: push-w7exp`nauthorized_tip_sha: $head`ncreated_at: 2026-01-01T00:00:00.000Z`nexpires_at: 2026-01-01T01:00:00.000Z`nsingle_use: true`nconsumed_at: null`n")
    $b0 = Get-W7Feed -Root $S
    $l1 = Invoke-W7 -File (Join-Path $S 'tools\lam\mission-gate.ps1') -Argv @('list', '-MissionRoot', $S) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
    $l2 = Invoke-W7 -File (Join-Path $S 'tools\lam\mission-gate.ps1') -Argv @('list', '-MissionRoot', $S) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
    $a0 = Get-W7Feed -Root $S
    $o = Test-W7OneLine $b0 $a0 'gate_expired'
    $eOk = $o.ok -and ($l1.code -eq 0) -and ($l2.code -eq 0) -and ($o.line.payload.gate_id -eq 'push-w7exp') -and ($o.line.payload.kind -eq 'push') -and ($o.line.payload.tip_sha -ceq $head) -and ($o.line.source_path -ceq '.mission/gates/push-w7exp.yaml')
    $d += "    mission-gate list x2 over an open push gate past expires_at -> gate_expired lines $($o.count) (expect 1: once per gate); tip_sha=$(if ($o.line) { $o.line.payload.tip_sha }) -> $eOk $($o.bad -join '; ')`n"
    if (-not $eOk) { $ok = $false }
    # (c2) A RE-MINTED GATE OF THE SAME ID. reapprove renames the prior aside (revoked) and writes the new gate at the same
    # <kind>-<id>.yaml; past its OWN expires_at it says its own gate_expired, once -- the prior mint's marker never suppresses it.
    $gExpPrior = Join-Path $gd 'push-w7exp.revoked-1.yaml'
    Rename-Item -LiteralPath $gExp -NewName 'push-w7exp.revoked-1.yaml'
    Write-W7File $gExpPrior (([System.IO.File]::ReadAllText($gExpPrior)).TrimEnd() + "`nrevoked_at: 2026-01-02T00:00:00.000Z`nrevoked_by: w7-fixture`nrevoked_reason: `"w7: re-minted by reapprove`"`n")
    Write-W7File $gExp ("kind: push`ngate_class: build-authorization`nid: w7exp`npush_id: push-w7exp`nauthorized_tip_sha: $head`ncreated_at: 2026-01-02T00:00:00.000Z`nexpires_at: 2026-01-02T01:00:00.000Z`nsingle_use: true`nconsumed_at: null`n")
    $b0 = Get-W7Feed -Root $S
    $l3 = Invoke-W7 -File (Join-Path $S 'tools\lam\mission-gate.ps1') -Argv @('list', '-MissionRoot', $S) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
    $l4 = Invoke-W7 -File (Join-Path $S 'tools\lam\mission-gate.ps1') -Argv @('list', '-MissionRoot', $S) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
    $a0 = Get-W7Feed -Root $S
    $o = Test-W7OneLine $b0 $a0 'gate_expired'
    $rmOk = $o.ok -and ($l3.code -eq 0) -and ($l4.code -eq 0) -and ($o.line.payload.gate_id -eq 'push-w7exp') -and ($o.line.payload.expires_at -eq '2026-01-02T01:00:00.000Z') -and ($o.line.sha256 -ceq (Get-W7Sha $gExp))
    $d += "    the same id re-minted (the prior renamed aside, revoked; a new push-w7exp.yaml past its own expires_at), list x2 -> gate_expired lines $($o.count) (expect 1: the re-mint's own) -> $rmOk $($o.bad -join '; ')`n"
    if (-not $rmOk) { $ok = $false }
    # (c3) CONCURRENT OBSERVERS OF ONE EXPIRY SAY IT ONCE (validator round 2's observation): four processes, released together,
    # each running the emit function `list` calls over the same expired gate.
    $gExc = Join-Path $gd 'push-w7exc.yaml'
    Write-W7File $gExc ("kind: push`ngate_class: build-authorization`nid: w7exc`npush_id: push-w7exc`nauthorized_tip_sha: $head`ncreated_at: 2026-01-03T00:00:00.000Z`nexpires_at: 2026-01-03T01:00:00.000Z`nsingle_use: true`nconsumed_at: null`n")
    $expApp = Join-Path $T 'expc.ps1'
    Write-W7File $expApp @'
param([string]$Root, [string]$Lib, [string]$Gate, [string]$Go)
. $Lib
while (-not (Test-Path -LiteralPath $Go)) { Start-Sleep -Milliseconds 10 }
$null = Write-MissionGateEvent -Root $Root -Kind 'gate_expired' -GatePath $Gate -Hook 'mission-gate'
'@
    $goE = Join-Path $T 'goe'
    $sLib = Join-Path $S 'tools\evidence-hooks-next\hooks\lib\evidence-common.ps1'
    $b0 = Get-W7Feed -Root $S
    $savedE = $env:VANGUARD_HOME; $env:VANGUARD_HOME = $H
    $procsE = @()
    try {
        foreach ($ei in 1..4) {
            $procsE += Start-Process -FilePath $psExe -ArgumentList (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$expApp`"", '-Root', "`"$S`"", '-Lib', "`"$sLib`"", '-Gate', "`"$gExc`"", '-Go', "`"$goE`"") -join ' ') -PassThru -WindowStyle Hidden
        }
    } finally { $env:VANGUARD_HOME = $savedE }
    Start-Sleep -Seconds 5
    Write-W7File $goE 'go'
    foreach ($pe in $procsE) { $null = $pe.WaitForExit(180000) }
    $a0 = Get-W7Feed -Root $S
    $nExc = @(Get-W7Kind ($a0 | Select-Object -Skip $b0.Count) 'gate_expired' | Where-Object { $_.obj.payload.gate_id -eq 'push-w7exc' }).Count
    $excOk = ($nExc -eq 1)
    $d += "    four concurrent observers of one expired gate (push-w7exc), released together -> gate_expired lines $nExc (expect 1: the marker is claimed) -> $excOk`n"
    if (-not $excOk) { $ok = $false }
    # (c4) A CLAIM THE FOLDER REFUSES IS NOT A CLAIM LOST (validator round 3's A-ANY-1): with the telemetry folder not writable,
    # `list` over an expired gate writes no line and leaves ONE hook-errors.log entry naming the append; restored, it says it once.
    $gExr = Join-Path $gd 'push-w7exr.yaml'
    Write-W7File $gExr ("kind: push`ngate_class: build-authorization`nid: w7exr`npush_id: push-w7exr`nauthorized_tip_sha: $head`ncreated_at: 2026-01-04T00:00:00.000Z`nexpires_at: 2026-01-04T01:00:00.000Z`nsingle_use: true`nconsumed_at: null`n")
    $tdirR = Join-Path $S '.mission-runtime\telemetry'
    $errR0 = Get-W7ErrCount -Root $S -Dispatch 'w7-exr'
    $b0 = Get-W7Feed -Root $S
    $aclR = Get-Acl -LiteralPath $tdirR
    $meR = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
    $ruleR = New-Object System.Security.AccessControl.FileSystemAccessRule($meR, ([System.Security.AccessControl.FileSystemRights]'WriteData, AppendData, CreateDirectories, WriteAttributes, WriteExtendedAttributes, Delete'),
                ([System.Security.AccessControl.InheritanceFlags]'ContainerInherit, ObjectInherit'), [System.Security.AccessControl.PropagationFlags]::None, [System.Security.AccessControl.AccessControlType]::Deny)
    $aclR.AddAccessRule($ruleR); Set-Acl -LiteralPath $tdirR -AclObject $aclR
    try {
        $lR = Invoke-W7 -File (Join-Path $S 'tools\lam\mission-gate.ps1') -Argv @('list', '-MissionRoot', $S) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-exr'; CLAUDE_PROJECT_DIR = $null }
    } finally {
        $aclR = Get-Acl -LiteralPath $tdirR
        foreach ($ru in @($aclR.Access | Where-Object { $_.AccessControlType -eq 'Deny' -and -not $_.IsInherited })) { [void]$aclR.RemoveAccessRule($ru) }
        Set-Acl -LiteralPath $tdirR -AclObject $aclR
    }
    $a0 = Get-W7Feed -Root $S
    $nR = @(Get-W7Kind ($a0 | Select-Object -Skip $b0.Count) 'gate_expired' | Where-Object { $_.obj.payload.gate_id -eq 'push-w7exr' }).Count
    $errR1 = Get-W7ErrCount -Root $S -Dispatch 'w7-exr'
    $lR2 = Invoke-W7 -File (Join-Path $S 'tools\lam\mission-gate.ps1') -Argv @('list', '-MissionRoot', $S) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-exr'; CLAUDE_PROJECT_DIR = $null }
    $a1 = Get-W7Feed -Root $S
    $nR2 = @(Get-W7Kind ($a1 | Select-Object -Skip $a0.Count) 'gate_expired' | Where-Object { $_.obj.payload.gate_id -eq 'push-w7exr' }).Count
    $exrOk = ($lR.code -eq 0) -and ($nR -eq 0) -and (($errR1 - $errR0) -eq 1) -and ($lR2.code -eq 0) -and ($nR2 -eq 1)
    $d += "    list over an expired gate (push-w7exr) with the telemetry folder not writable (exit $($lR.code)): gate_expired lines $nR (expect 0), hook-errors entries naming the append +$($errR1 - $errR0) (expect +1); restored, list (exit $($lR2.code)): $nR2 (expect 1) -> $exrOk`n"
    if (-not $exrOk) { $ok = $false }
    $gMint = Join-Path $gd 'push-w7mint.yaml'
    Write-W7File $gMint ("kind: push`ngate_class: build-authorization`nid: w7mint`npush_id: push-w7mint`nauthorized_tip_sha: $head`ncreated_at: 2026-11-01T00:00:00.000Z`nexpires_at: 2099-01-01T00:00:00.000Z`nsingle_use: true`nconsumed_at: null`n")
    $haltDir = Join-Path $S '.mission-runtime\halts'
    $haltFile = Join-Path $haltDir 'HALT-W7-01.md'
    Write-W7File $haltFile "# HALT-W7-01`n`n**Severity:** high`n`nThe WP-7 instrument's HALT.`n"
    $fnScript = Join-Path $T 'fn.ps1'
    Write-W7File $fnScript @'
param([string]$Root, [string]$Lib, [string]$Kind, [string]$Path, [string]$Resolution)
$ErrorActionPreference = 'Stop'
. $Lib
if ($Kind -like 'gate_*') { $ok = Write-MissionGateEvent -Root $Root -Kind $Kind -GatePath $Path -Hook 'mission-gate' }
else { $ok = Write-MissionHaltEvent -Root $Root -Kind $Kind -HaltPath $Path -Resolution $Resolution -Hook 'mission-gate' }
Write-Output "EMITTED $ok"
exit 0
'@
    $lib = Join-Path $S 'tools\evidence-hooks-next\hooks\lib\evidence-common.ps1'
    $b0 = Get-W7Feed -Root $S
    $m1 = Invoke-W7 -File $fnScript -Argv @('-Root', $S, '-Lib', $lib, '-Kind', 'gate_minted', '-Path', $gMint) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
    $a0 = Get-W7Feed -Root $S
    $o = Test-W7OneLine $b0 $a0 'gate_minted'
    $mOk = $o.ok -and ($o.line.payload.gate_id -eq 'push-w7mint') -and ($o.line.payload.tip_sha -ceq $head) -and ($o.line.payload.expires_at -eq '2099-01-01T00:00:00.000Z')
    # the consumed stamp, as the push hook's Complete-EvidencePushGate and settle write it
    Write-W7File $gMint (([System.IO.File]::ReadAllText($gMint)) -replace 'consumed_at: null', 'consumed_at: 2026-11-02T00:00:00.000Z')
    $b1 = Get-W7Feed -Root $S
    $m2 = Invoke-W7 -File $fnScript -Argv @('-Root', $S, '-Lib', $lib, '-Kind', 'gate_consumed', '-Path', $gMint) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
    $a1 = Get-W7Feed -Root $S
    $o2 = Test-W7OneLine $b1 $a1 'gate_consumed'
    $cOk = $o2.ok -and ($o2.line.payload.consumed_at -eq '2026-11-02T00:00:00.000Z') -and ($o2.line.payload.tip_sha -ceq $head)
    $d += "    Write-MissionGateEvent gate_minted over a push gate -> lines $($o.count), tip_sha on it: $mOk;  gate_consumed -> lines $($o2.count), consumed_at + tip_sha: $cOk`n"
    if (-not ($mOk -and $cOk)) { $ok = $false }
    # (d) HALT: halt_raised END TO END through PostToolUse (a write of a HALT file); halt_resolved at the function
    $sessH = 'w7u4h-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $b0 = Get-W7Feed -Root $S
    $hr = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sessH -Tool 'Write' -ToolInput @{ file_path = $haltFile; content = 'x' }) -Root $S -Dispatch 'w7-u4h' -VHome $H
    $a0 = Get-W7Feed -Root $S
    $o = Test-W7OneLine $b0 $a0 'halt_raised'
    $hOk = $o.ok -and ($hr.code -eq 0) -and ($o.line.payload.halt_id -eq 'HALT-W7-01') -and ($o.line.payload.severity -eq 'high')
    $b1 = Get-W7Feed -Root $S
    $hv = Invoke-W7 -File $fnScript -Argv @('-Root', $S, '-Lib', $lib, '-Kind', 'halt_resolved', '-Path', $haltFile, '-Resolution', 'ANSWERED') -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null }
    $a1 = Get-W7Feed -Root $S
    $o2 = Test-W7OneLine $b1 $a1 'halt_resolved'
    $rOk = $o2.ok -and ($o2.line.payload.halt_id -eq 'HALT-W7-01') -and ($o2.line.payload.resolution -eq 'ANSWERED')
    $d += "    a Write of HALT-W7-01.md through PostToolUse -> halt_raised lines $($o.count) severity=$(if ($o.line) { $o.line.payload.severity }) -> $hOk;  Write-MissionHaltEvent halt_resolved ANSWERED -> $rOk`n"
    if (-not ($hOk -and $rOk)) { $ok = $false }
    # the verbs' own calls, read from their code (the write paths an agent session cannot reach)
    $mg = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'tools\lam\mission-gate.ps1'))
    $pt = [System.IO.File]::ReadAllText((Join-Path $hooksDir 'evidence-post-tool-use.ps1'))
    $structural = [ordered]@{
        'mission-gate approve/reapprove: gate_minted after WriteAllBytes($p'   = [regex]::IsMatch($mg, '(?s)WriteAllBytes\(\$p, \$newArtifactBytes\).{0,4000}?gate_minted')
        'mission-gate halt-ruling mint: halt_resolved ANSWERED'                  = [regex]::IsMatch($mg, "(?s)gate_minted.{0,1500}?halt_resolved.{0,400}?ANSWERED")
        'mission-gate settle: gate_consumed (push and governance branches)'      = ([regex]::Matches($mg, "Kind 'gate_consumed'").Count -ge 2)
        'mission-gate list: gate_expired'                                         = [regex]::IsMatch($mg, "(?s)'list' \{.{0,4000}?gate_expired")
        'post-tool-use: gate_consumed when Complete-EvidencePushGate consumed'   = [regex]::IsMatch($pt, '(?s)if \(\$r\.consumed\) \{.{0,600}?gate_consumed')
    }
    foreach ($k in $structural.Keys) { $d += ("      read: {0,-70} {1}`n" -f $k, $structural[$k]); if (-not $structural[$k]) { $ok = $false } }
    # (e) mission verify -> verify_result + tip_observed (cached)
    $anch = Join-Path $S '.mission\dispatches\D-1.anchors.yaml'
    $b0 = Get-W7Feed -Root $S
    $vr = Invoke-W7 -File (Join-Path $S 'tools\mission-verify.ps1') -Argv @('--against', $anch) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null } -Cwd $S
    $a0 = Get-W7Feed -Root $S
    $o = Test-W7OneLine $b0 $a0 'verify_result'
    $o2 = Test-W7OneLine $b0 $a0 'tip_observed'
    $vOk = $o.ok -and $o2.ok -and (@(0, 1) -contains $vr.code) -and (@('PASS', 'REFUSE') -contains [string]$o.line.payload.verdict) -and
           ($o2.line.payload.cached -eq $true) -and ($o2.line.payload.local_tip -ceq ((Invoke-W7Git $S @('rev-parse', 'HEAD')).out -join '').Trim())
    $d += "    mission verify --against D-1.anchors.yaml (exit $($vr.code)) -> verify_result $($o.count), tip_observed $($o2.count) (expect 1 each)$(if ($o.line) { "; verdict=$($o.line.payload.verdict) arms=$(@($o.line.payload.arms_run).Count) divergences=$($o.line.payload.divergences)" })$(if ($o2.line) { "; local_tip ok, cached=$($o2.line.payload.cached) ahead=$($o2.line.payload.ahead) behind=$($o2.line.payload.behind)" }) -> $vOk $($o.bad -join '; ') $($o2.bad -join '; ')`n"
    if (-not $vOk) { $ok = $false }
    # (f) THE LOM DISPATCH ENTRY, tools\mission-dispatch.ps1 -> dispatch_opened (x\'s stub core; see .DESCRIPTION). -AssertionTargets
    # omitted, so the targets are the core's and are read off the brief it wrote.
    $bx = Get-W7Feed -Root $X
    $dpo = Invoke-W7 -File (Join-Path $X 'tools\mission-dispatch.ps1') -Argv @('-FeatureId', 'F-W7', '-MilestoneId', 'M-W7') -Env ($xEnv + @{ W7_CORE_MODE = 'open' }) -Cwd $X
    $ax = Get-W7Feed -Root $X
    $o = Test-W7OneLine $bx $ax 'dispatch_opened'
    $dId = ''; $dm = [regex]::Match(($dpo.out -join "`n"), '"dispatch_id":\s*"([0-9a-f-]{36})"'); if ($dm.Success) { $dId = $dm.Groups[1].Value }
    # WHEN: the stub core waits, while it runs, to see its own dispatch_opened -- a line said only when the core returned
    # is never seen by it. WHAT: the targets are the brief's list alone, not the operator note's bullet of the same shape.
    $dSeen = @($dpo.out | Where-Object { $_ -match 'dispatch_opened seen while the core ran: True' }).Count -eq 1
    $dOk = $o.ok -and ($dpo.code -eq 0) -and $dId -and $dSeen -and ($o.line.payload.dispatch_id -eq $dId) -and ($o.line.payload.kind -eq 'fanout') -and ($o.line.payload.feature -eq 'F-W7') -and
           ((@($o.line.payload.assertion_targets) -join ',') -ceq 'A-W7-T1,A-W7-T2') -and ($o.line.source_path -ceq ".mission/dispatches/$dId/task-brief.md")
    $d += "    tools\mission-dispatch.ps1 (exit $($dpo.code); the core's DispatchResult on its stdout: $([bool]$dId)) -> dispatch_opened lines $($o.count) (expect 1); said while the core still ran (the core saw it): $dSeen$(if ($o.line) { "; kind=$($o.line.payload.kind) feature=$($o.line.payload.feature) targets=$(@($o.line.payload.assertion_targets) -join ',') (expect A-W7-T1,A-W7-T2: not the note's bullet) source=$($o.line.source_path)" }) -> $dOk $($o.bad -join '; ')`n"
    $bx = Get-W7Feed -Root $X
    $dpc = Invoke-W7 -File (Join-Path $X 'tools\mission-dispatch.ps1') -Argv @('-FeatureId', 'F-W7', '-MilestoneId', 'M-W7') -Env ($xEnv + @{ W7_CORE_MODE = 'crash' }) -Cwd $X
    $ax = Get-W7Feed -Root $X
    $oCr = Test-W7OneLine $bx $ax 'dispatch_opened'
    $crOk = $oCr.ok -and ($dpc.code -ne 0) -and ($dpc.code -ne $null) -and (Test-Path -LiteralPath (Join-Path $X (($oCr.line.source_path) -replace '/', '\')))
    $d += "    a core that writes its brief and then dies uncaught (exit $($dpc.code), expect non-zero) -> dispatch_opened lines $($oCr.count) (expect 1: it opened) -> $crOk $($oCr.bad -join '; ')`n"
    $bx = Get-W7Feed -Root $X
    $dpd = Invoke-W7 -File (Join-Path $X 'tools\mission-dispatch.ps1') -Argv @('-FeatureId', 'F-W7', '-MilestoneId', 'M-W7', '-DryRun') -Env ($xEnv + @{ W7_CORE_MODE = 'open' }) -Cwd $X
    $dpr = Invoke-W7 -File (Join-Path $X 'tools\mission-dispatch.ps1') -Argv @('-FeatureId', 'F-W7', '-MilestoneId', 'M-W7') -Env ($xEnv + @{ W7_CORE_MODE = 'refused' }) -Cwd $X
    $ax = Get-W7Feed -Root $X
    $dNone = @(Get-W7Kind ($ax | Select-Object -Skip $bx.Count) 'dispatch_opened').Count
    $dnOk = ($dNone -eq 0) -and ($dpd.code -eq 0) -and ($dpr.code -eq 2)
    $d += "    a dry run (exit $($dpd.code)) and a dispatch the core refused before its brief (exit $($dpr.code), expect the core's 2) -> dispatch_opened lines $dNone (expect 0) -> $dnOk`n"
    # THE ENTRY'S OUTPUT STILL REACHES A POWERSHELL CALLER (validator round 2's A-ANY-1): `$o = & <entry>` captures the core's
    # DispatchResult, as it did before the feed -- and the line is still said while the core runs.
    $capApp = Join-Path $T 'capdisp.ps1'
    Write-W7File $capApp @'
param([string]$Entry)
$o = @(& $Entry -FeatureId 'F-W7' -MilestoneId 'M-W7' 2>$null)
$all = (@($o) | ForEach-Object { "$_" }) -join "`n"
Write-Output ("CAPTURED " + @($o).Count + " RESULT " + ($all -match '"dispatch_id"') + " SEEN " + ($all -match 'seen while the core ran: True'))
'@
    $cp = Invoke-W7 -File $capApp -Argv @('-Entry', (Join-Path $X 'tools\mission-dispatch.ps1')) -Env ($xEnv + @{ W7_CORE_MODE = 'open' }) -Cwd $X
    $capLine = [string](@($cp.out | Where-Object { $_ -match '^CAPTURED ' }) | Select-Object -Last 1)
    $capOk = $capLine -match 'RESULT True SEEN True$'
    $d += "    an in-process caller, `$o = & tools\mission-dispatch.ps1 ...: $capLine (expect the DispatchResult captured, and the line seen while the core ran) -> $capOk`n"
    if (-not ($dOk -and $crOk -and $dnOk -and $capOk)) { $ok = $false }
    # (g) THE VALIDATOR RESULT WRITER, transcribe-validator-results -Write -> one assertion_result per recorded assertion, read off the record
    $tx = Invoke-W7TranscribeOnce
    $newA = @(Get-W7Kind ($tx.after | Select-Object -Skip $tx.before.Count) 'assertion_result')
    $badA = @($newA | ForEach-Object { Test-W7Line $_ } | Where-Object { $_ })
    $t1 = @($newA | Where-Object { $_.obj.payload.assertion_id -eq 'A-W7-T1' }); $t2 = @($newA | Where-Object { $_.obj.payload.assertion_id -eq 'A-W7-T2' })
    $rec1 = Join-Path $X '.mission\validator-results\A-W7-T1.validator-result.json'
    $gOk = ($tx.run.code -eq 0) -and ($newA.Count -eq 2) -and ($badA.Count -eq 0) -and ($t1.Count -eq 1) -and ($t2.Count -eq 1) -and
           ($t1[0].obj.payload.result -eq 'green') -and ([int]$t1[0].obj.payload.round -eq 1) -and ($t1[0].obj.payload.feature -eq 'F-W7') -and ($t1[0].obj.payload.validator_kind -eq 'narrow') -and
           ($t1[0].obj.source_path -ceq '.mission/validator-results/A-W7-T1.validator-result.json') -and ($t1[0].obj.sha256 -ceq (Get-W7Sha $rec1)) -and
           ($t2[0].obj.payload.result -eq 'red') -and ([int]$t2[0].obj.payload.round -eq 2) -and ($t2[0].obj.payload.feature -eq 'F-W7')
    $d += "    transcribe-validator-results -Write A-W7-T1,A-W7-T2 (exit $($tx.run.code)) -> assertion_result lines $($newA.Count) (expect 2)$(if ($t1.Count) { "; A-W7-T1 $($t1[0].obj.payload.result) round $($t1[0].obj.payload.round) $($t1[0].obj.payload.validator_kind) feature $($t1[0].obj.payload.feature)" })$(if ($t2.Count) { "; A-W7-T2 $($t2[0].obj.payload.result) round $($t2[0].obj.payload.round)" }) -> $gOk $($badA -join '; ')`n"
    if (-not $gOk) { $ok = $false; $d += "      transcribe output (tail): $(($tx.run.out | Select-Object -Last 4) -join ' | ')`n" }
    # (h) THE COMMIT-LEDGER COMPOSER, tools\lam\commit_ledger.py append -> ledger_row, through emit-mission-event.ps1 (the one writer)
    $clp = Join-Path $X '.mission-runtime\lam\commit-ledger.jsonl'
    $clLine = Join-Path $T 'cl.json'
    Write-W7File $clLine '{"by":"the WP-7 fixture","attested_by":"the WP-7 instrument","note":"a commit line composed by WP-7 U-4"}'
    $xHead = ((Invoke-W7Git $X @('rev-parse', 'HEAD')).out -join '').Trim()
    $bx = Get-W7Feed -Root $X
    $cl = Invoke-W7Native -Exe $basePy -Argv @((Join-Path $X 'tools\lam\commit_ledger.py'), 'append', '--sha', $xHead, '--line-file', $clLine) -Env $xEnv -Cwd $X
    $ax = Get-W7Feed -Root $X
    $o = Test-W7OneLine $bx $ax 'ledger_row'
    $clSaid = @($cl.out | Where-Object { $_ -match '^APPENDED line 1 to ' })
    $cOk = $o.ok -and ($cl.code -eq 0) -and (@($cl.out).Count -eq 1) -and ($clSaid.Count -eq 1) -and ([int64]$o.line.payload.entry -eq 1) -and (Get-W7Has $o.line.payload 'row') -and
           ($null -eq $o.line.payload.row) -and ($o.line.payload.type -eq 'commit') -and ($o.line.source_path -ceq '.mission-runtime/lam/commit-ledger.jsonl') -and ($o.line.sha256 -ceq (Get-W7Sha $clp))
    $d += "    commit_ledger.py append (exit $($cl.code); its output one APPENDED line: $(@($cl.out).Count -eq 1 -and $clSaid.Count -eq 1)) -> ledger_row lines $($o.count) (expect 1)$(if ($o.line) { "; entry=$($o.line.payload.entry) row=$(if ($null -eq $o.line.payload.row) { 'null' } else { $o.line.payload.row }) type=$($o.line.payload.type)" }) -> $cOk $($o.bad -join '; ')`n"
    if (-not $cOk) { $ok = $false; $d += "      composer output: $($cl.out -join ' | ')`n" }
    # (i) THE PUSH HOOK, END TO END -> gate_consumed then tip_observed: a push gate binding (the bare origin, refs/heads/w7tip,
    # HEAD); a real `git push`, which runs the pre-push decider (authorizes, writes the in-flight witness); then PostToolUse,
    # whose settle asks the origin what it holds, consumes the gate, and says both lines.
    $xoU = $XO -replace '\\', '/'
    $gTip = Join-Path $X '.mission\gates\push-w7tip.yaml'
    Write-W7File $gTip ("kind: push`ngate_class: build-authorization`nid: w7tip`npush_id: push-w7tip`nauthorized_tip_sha: $xHead`norigin_url: $xoU`nremote_ref: refs/heads/w7tip`ncreated_at: 2026-11-01T00:00:00.000Z`nexpires_at: 2099-01-01T00:00:00.000Z`nsingle_use: true`nconsumed_at: null`n")
    $pu = Invoke-W7Git $X @('push', $xoU, 'HEAD:refs/heads/w7tip')
    $flight = Test-Path -LiteralPath (Join-Path $X '.mission\gates\.push-inflight.json')
    $sessP = 'w7u4p-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $bx = Get-W7Feed -Root $X
    $pp = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sessP -Tool 'Bash' -ToolInput @{ command = "git push $xoU HEAD:refs/heads/w7tip"; description = 'w7' }) -Root $X -Dispatch 'w7-u4p' -VHome $H2
    $ax = Get-W7Feed -Root $X
    $oc = Test-W7OneLine $bx $ax 'gate_consumed'
    $ot = Test-W7OneLine $bx $ax 'tip_observed'
    $tl = $ot.line
    $pOk = ($pu.code -eq 0) -and $flight -and ($pp.code -eq 0) -and $oc.ok -and $ot.ok -and ($oc.line.payload.gate_id -eq 'push-w7tip') -and ([int64]$oc.line.seq -lt [int64]$tl.seq) -and
           ($tl.payload.origin_tip -ceq $xHead) -and ($tl.payload.local_tip -ceq $xHead) -and ($tl.payload.cached -eq $false) -and ($null -ne $tl.payload.ahead) -and ([int]$tl.payload.ahead -eq 0) -and
           ($null -ne $tl.payload.behind) -and ([int]$tl.payload.behind -eq 0) -and ($tl.payload.ref -ceq 'refs/heads/w7tip') -and ($tl.source_path -ceq '.mission/gates/push-w7tip.yaml')
    $d += "    git push to the bare origin (exit $($pu.code); the decider's in-flight witness written: $flight), then PostToolUse (exit $($pp.code)) -> gate_consumed $($oc.count), tip_observed $($ot.count) (expect 1 each, in that order)$(if ($tl) { "; origin_tip=HEAD $($tl.payload.origin_tip -ceq $xHead) local_tip=HEAD $($tl.payload.local_tip -ceq $xHead) ahead=$($tl.payload.ahead) behind=$($tl.payload.behind) cached=$($tl.payload.cached) ref=$($tl.payload.ref)" }) -> $pOk $($oc.bad -join '; ') $($ot.bad -join '; ')`n"
    if (-not $pOk) { $ok = $false; $d += "      git push output: $(($pu.out | Select-Object -Last 6) -join ' | ')`n" }
    Check -Id 'U-4' -Title 'the stage verbs emit one line each: ledger_row (ledger-append, commit_ledger.py), spec_bumped (accept and bump), gate_expired (re-mint too)/minted/consumed (tip_sha on push gates), halt_raised/resolved, verify_result + tip_observed (verify, push hook), dispatch_opened (LOM entry), assertion_result' -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-4' $_ } }

# =================================================================================================
# U-5 -- mission_snapshot on change only, from one writer in tools/lam
# =================================================================================================
if (Want 'U-5') { try {
    $d = ''
    $b0 = Get-W7Feed -Root $S
    $r1 = Invoke-W7LedgerAppend -Tag 'u5a'
    $a1 = Get-W7Feed -Root $S
    $n1 = @(Get-W7Kind ($a1 | Select-Object -Skip $b0.Count) 'mission_snapshot').Count
    $r2 = Invoke-W7LedgerAppend -Tag 'u5b'
    $a2 = Get-W7Feed -Root $S
    $n2 = @(Get-W7Kind ($a2 | Select-Object -Skip $a1.Count) 'mission_snapshot').Count
    # change derived state: the current milestone, committed (the verbs refuse a dirty tree)
    $mf = Join-Path $S '.mission\mission.yaml'
    $mt = [System.IO.File]::ReadAllText($mf)
    $newMs = 'M-W7-' + [guid]::NewGuid().ToString('N').Substring(0, 4)
    Write-W7File $mf ($mt -replace '(?m)^current_milestone:.*$', "current_milestone: $newMs")
    $null = Invoke-W7Git $S @('add', '--', '.mission/mission.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: a new current milestone')
    $r3 = Invoke-W7LedgerAppend -Tag 'u5c'
    $a3 = Get-W7Feed -Root $S
    $s3 = @(Get-W7Kind ($a3 | Select-Object -Skip $a2.Count) 'mission_snapshot')
    $r4 = Invoke-W7LedgerAppend -Tag 'u5d'
    $a4 = Get-W7Feed -Root $S
    $n4 = @(Get-W7Kind ($a4 | Select-Object -Skip $a3.Count) 'mission_snapshot').Count
    $allSnap = @(Get-W7Kind $a4 'mission_snapshot')
    $prevSha = if ($allSnap.Count -ge 2) { $allSnap[-2].obj.payload.snapshot_sha256 } else { '' }
    $chgOk = ($s3.Count -eq 1) -and ($s3[0].obj.payload.current_milestone -eq $newMs) -and ($s3[0].obj.payload.snapshot_sha256 -cne $prevSha) -and -not (Test-W7Line $s3[0])
    $d += "    ledger-append #1: $n1 snapshot(s) (0 or 1: the first ever, or a change since the last)`n"
    $d += "    ledger-append #2, nothing changed: $n2 (expect 0)`n"
    $d += "    current_milestone -> $newMs, ledger-append #3: $($s3.Count) (expect 1, carrying $newMs, a new snapshot_sha256) -> $chgOk`n"
    $d += "    ledger-append #4, nothing changed: $n4 (expect 0)`n"
    $d += "    verb exits: $($r1.code) $($r2.code) $($r3.code) $($r4.code)`n"
    # A STAGE VERB THAT ITSELF MOVES THE STATE: design-start, Created -> Planning, over a fresh install of its own.
    $FD = Join-Path $T 'fd'
    New-Item -ItemType Directory -Path $FD -Force | Out-Null
    $iD = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $FD) -Env @{ VANGUARD_HOME = $H2 }
    $null = Copy-W7Framework -Dest $FD
    Write-W7File (Join-Path $FD '.mission\inputs\INDEX.md') "# Inputs`n`n- brief.md`n"
    Write-W7File (Join-Path $FD '.mission\inputs\brief.md') "w7: the fixture's one input.`n"
    $null = Invoke-W7Git $FD @('init', '-q'); $null = Invoke-W7Git $FD @('config', 'user.name', 'w7-fixture'); $null = Invoke-W7Git $FD @('config', 'user.email', 'w7-fixture@example.invalid')
    $null = Invoke-W7Git $FD @('add', '-A'); $null = Invoke-W7Git $FD @('commit', '-q', '-m', 'w7 fixture: a fresh install with one input')
    $bD = Get-W7Feed -Root $FD
    $ds = Invoke-W7 -File (Join-Path $FD 'tools\mission-design-start.ps1') -Env @{ VANGUARD_HOME = $H2; MISSION_DISPATCH_ID = 'w7-verb'; CLAUDE_PROJECT_DIR = $null } -Cwd $FD
    $aD = Get-W7Feed -Root $FD
    $sD = @(Get-W7Kind ($aD | Select-Object -Skip $bD.Count) 'mission_snapshot')
    $dsOk = ($iD.code -eq 0) -and ($ds.code -eq 0) -and ($sD.Count -eq 1) -and ($sD[0].obj.payload.state -eq 'Planning') -and -not (Test-W7Line $sD[0])
    $d += "    design-start over a fresh install (exit $($ds.code)), Created -> Planning: $($sD.Count) snapshot(s) (expect 1, state Planning$(if ($sD.Count) { '; it says ' + $sD[0].obj.payload.state })) -> $dsOk`n"
    # CONCURRENT SNAPSHOT OFFERS after ONE state change (validator round 2, A-ANY-10): three processes at once
    # must write ONE snapshot -- the on-change comparison is made under the emitter's lock.
    $mt2 = [System.IO.File]::ReadAllText($mf)
    $newMs2 = 'M-W7C-' + [guid]::NewGuid().ToString('N').Substring(0, 4)
    Write-W7File $mf ($mt2 -replace '(?m)^current_milestone:.*$', "current_milestone: $newMs2")
    $null = Invoke-W7Git $S @('add', '--', '.mission/mission.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: another milestone')
    $snapApp = Join-Path $T 'snap.ps1'
    Write-W7File $snapApp @'
param([string]$Root, [string]$Tm, [string]$Go)
. $Tm
while (-not (Test-Path -LiteralPath $Go)) { Start-Sleep -Milliseconds 20 }
Invoke-MissionTelemetry -Root $Root -Snapshot -Verb 'w7-concurrent'
'@
    $goS = Join-Path $T 'gos'
    $b5 = Get-W7Feed -Root $S
    $savedS = $env:VANGUARD_HOME; $env:VANGUARD_HOME = $H
    $procsS = @()
    try {
        foreach ($si in 1..3) {
            $procsS += Start-Process -FilePath $psExe -ArgumentList (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$snapApp`"", '-Root', "`"$S`"", '-Tm', ('"' + (Join-Path $S 'tools\lam\mission-telemetry.ps1') + '"'), '-Go', "`"$goS`"") -join ' ') -PassThru -WindowStyle Hidden
        }
    } finally { $env:VANGUARD_HOME = $savedS }
    Start-Sleep -Seconds 4
    Write-W7File $goS 'go'
    foreach ($ps5 in $procsS) { $null = $ps5.WaitForExit(180000) }
    $a5 = Get-W7Feed -Root $S
    $s5 = @(Get-W7Kind ($a5 | Select-Object -Skip $b5.Count) 'mission_snapshot')
    $concSnapOk = ($s5.Count -eq 1) -and ($s5[0].obj.payload.current_milestone -eq $newMs2)
    $d += "    three concurrent snapshot offers after one change (current_milestone -> $newMs2): $($s5.Count) snapshot(s) (expect 1) -> $concSnapOk`n"
    # A VERB'S OWN TELEMETRY FUNCTION, RUN AS IT STANDS IN THE VERB. revoke is admitted only through the operator console and
    # the LAM runner's close only at the end of a real dispatch (see .DESCRIPTION), so the function each calls after its
    # write is lifted out of the verb file by the PowerShell parser -- its text unchanged except $PSScriptRoot, which is
    # pointed at the fixture's tools\lam (where the verb's sibling mission-telemetry.ps1 lives) -- and run with the verb's
    # $MissionRoot; and the verb is READ for the call after its write.
    $fnCall = Join-Path $T 'fncall.ps1'
    Write-W7File $fnCall @'
param([string]$Verb, [string]$Function, [string]$ScriptRoot, [string]$Root, [switch]$Snapshot)
$ErrorActionPreference = 'Stop'
$MissionRoot = $Root
$tk = $null; $er = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($Verb, [ref]$tk, [ref]$er)
$fd = $ast.Find({ param($n) ($n -is [System.Management.Automation.Language.FunctionDefinitionAst]) -and ($n.Name -eq $Function) }, $true)
if (-not $fd) { Write-Output "NO-FUNCTION $Function"; exit 4 }
. ([scriptblock]::Create($fd.Extent.Text.Replace('$PSScriptRoot', ("'" + $ScriptRoot.Replace("'", "''") + "'"))))
if ($Snapshot) { & $Function -Snapshot } else { & $Function }
Write-Output "CALLED $Function"
exit 0
'@
    $sLam = Join-Path $S 'tools\lam'
    $mgVerb = Join-Path $repoRoot 'tools\lam\mission-gate.ps1'
    $rnVerb = Join-Path $repoRoot 'tools\lam\mission-dispatch.ps1'
    $revokeOffer = { Invoke-W7 -File $fnCall -Argv @('-Verb', $mgVerb, '-Function', 'Send-LamGateTelemetry', '-ScriptRoot', $sLam, '-Root', $S, '-Snapshot') -Env @{ VANGUARD_HOME = $H } }
    $closeOffer  = { Invoke-W7 -File $fnCall -Argv @('-Verb', $rnVerb, '-Function', 'Send-LamDispatchSnapshot', '-ScriptRoot', $sLam, '-Root', $S) -Env @{ VANGUARD_HOME = $H } }
    # REVOKE (validator round 4's A-U5): revoking a halt-ruling gate reopens its HALT.
    # RELEASE-5 reading 3, amendment 2, ruling (aj): THE GATE IS THE SHAPE THE CONSOLE MINTS. The 1.3.1 writer's open set is
    # the stop evaluator's (RB-8), and the evaluator answers a HALT only by a halt-ruling gate carrying its halt_id and a
    # binds_sha256 equal to the HALT's bytes. The mint itself is the console's alone (see .DESCRIPTION: its HARNESS-SESSION
    # and NOT-INTERACTIVE conditions fire in any agent session, and this instrument does not defeat a human touchpoint), so
    # the gate's bytes are taken from approve's own composition -- `approve -ComposeOnly`, which runs every refusal and
    # composition step, needs no token, runs none of the session conditions and writes nothing -- and the instrument writes
    # exactly those bytes where the mint would. The row first shows the evaluator answering the HALT: open HALTs as before.
    $preSnap = @(Get-W7Kind (Get-W7Feed -Root $S) 'mission_snapshot') | Select-Object -Last 1
    $openPre = if ($preSnap) { [int]$preSnap.obj.payload.counts.open_halts } else { -1 }
    $hHalt = Join-Path $S '.mission-runtime\halts\HALT-W7-02.md'
    Write-W7File $hHalt "# HALT-W7-02`n`n**Severity:** low`n`nThe WP-7 instrument's second HALT, answered by a halt-ruling gate.`n"
    $hSha = ([BitConverter]::ToString([System.Security.Cryptography.SHA256]::Create().ComputeHash([System.IO.File]::ReadAllBytes($hHalt)))).Replace('-', '').ToLowerInvariant()
    $hg = Join-Path $S '.mission\gates\halt-ruling-HALT-W7-02.yaml'
    $hc = Invoke-W7 -File (Join-Path $S 'tools\lam\mission-gate.ps1') -Argv @('approve', '-Kind', 'halt-ruling', '-Id', 'HALT-W7-02', '-Binds', '.mission-runtime\halts\HALT-W7-02.md',
                     '-Ruling', 'w7: HALT-W7-02 answered by the WP-7 instrument', '-MissionRoot', $S, '-ComposeOnly') -Env @{ VANGUARD_HOME = $H; CLAUDE_PROJECT_DIR = $null } -Cwd $S
    $hcw = @(@($hc.out) | ForEach-Object { [string]$_ } | Where-Object { $_ -match '^LAMCOMPOSE write ' })
    $hcName = ''; $hcBytes = $null
    if ($hcw.Count -eq 1) { $hcp = $hcw[0].Split(' '); $hcName = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($hcp[2])); $hcBytes = [Convert]::FromBase64String($hcp[4]) }
    $hcSha = @(@($hc.out) | ForEach-Object { [string]$_ } | Where-Object { $_ -match '^LAMCOMPOSE binds_sha256 ' } | ForEach-Object { $_.Split(' ')[2] }) -join ','
    if ($null -ne $hcBytes) { [System.IO.File]::WriteAllBytes($hg, $hcBytes) }
    $hgText = if (Test-Path -LiteralPath $hg) { [System.IO.File]::ReadAllText($hg) } else { '' }
    $gateOk = ($hc.code -eq 0) -and ($hcw.Count -eq 1) -and ($hcName -ceq 'halt-ruling-HALT-W7-02.yaml') -and ($hcSha -ceq $hSha) -and
              ([regex]::Matches($hgText, '(?m)^halt_id: HALT-W7-02\r?$').Count -eq 1) -and ([regex]::Matches($hgText, ('(?m)^binds_sha256: ' + $hSha + '\r?$')).Count -eq 1)
    $null = Invoke-W7Git $S @('add', '--', '.mission/gates/halt-ruling-HALT-W7-02.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: a halt-ruling gate answering HALT-W7-02')
    $null = & $revokeOffer   # the feed's snapshot brought up to this state
    $lastSnap = @(Get-W7Kind (Get-W7Feed -Root $S) 'mission_snapshot') | Select-Object -Last 1
    $openBefore = if ($lastSnap) { [int]$lastSnap.obj.payload.counts.open_halts } else { -1 }
    $hState = if ($lastSnap -and $lastSnap.obj.payload.halts -and $lastSnap.obj.payload.halts.'HALT-W7-02') { [string]$lastSnap.obj.payload.halts.'HALT-W7-02'.state } else { '(not in the snapshot)' }
    $preOk = $gateOk -and ($openPre -ge 0) -and ($openBefore -eq $openPre) -and ($hState -ceq 'answered')
    $d += "    the halt-ruling gate as approve composes it (mission-gate.ps1 approve -ComposeOnly, exit $($hc.code); one write $hcName; halt_id HALT-W7-02 and binds_sha256 the HALT's bytes: $gateOk), written where the mint writes it: HALT-W7-02 $hState, open_halts $openPre -> $openBefore (expect answered, unchanged) -> $preOk`n"
    Write-W7File $hg (([System.IO.File]::ReadAllText($hg)).TrimEnd() + "`nrevoked_at: 2026-11-02T00:00:00.000Z`nrevoked_by: w7-fixture`nrevoked_reason: `"w7: revoked by the WP-7 instrument`"`n")
    $bR = Get-W7Feed -Root $S
    $rv1 = & $revokeOffer
    $aR = Get-W7Feed -Root $S
    $sR = @(Get-W7Kind ($aR | Select-Object -Skip $bR.Count) 'mission_snapshot')
    $null = & $revokeOffer
    $aR2 = Get-W7Feed -Root $S
    $nR2 = @(Get-W7Kind ($aR2 | Select-Object -Skip $aR.Count) 'mission_snapshot').Count
    $null = Invoke-W7Git $S @('add', '--', '.mission/gates/halt-ruling-HALT-W7-02.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: the halt-ruling gate revoked')
    $mgText = [System.IO.File]::ReadAllText($mgVerb)
    # inside the revoke block (never past where settle's begins), after revoke's one write
    $revokeRead = [regex]::IsMatch($mgText, "(?s)'revoke' \{(?:(?!'settle' \{).)*?WriteAllBytes\(\`$p, \`$resultBytes\)(?:(?!'settle' \{).)*?Send-LamGateTelemetry -Snapshot")
    $rvCalled = @($rv1.out | Where-Object { $_ -eq 'CALLED Send-LamGateTelemetry' }).Count -eq 1
    $rvOk = $preOk -and $rvCalled -and ($openBefore -ge 0) -and ($sR.Count -eq 1) -and ([int]$sR[0].obj.payload.counts.open_halts -eq ($openBefore + 1)) -and -not (Test-W7Line $sR[0]) -and ($nR2 -eq 0) -and $revokeRead
    $d += "    revoke's stamp on a halt-ruling gate, then revoke's own Send-LamGateTelemetry -Snapshot (lifted from mission-gate.ps1: $rvCalled): $($sR.Count) snapshot(s) (expect 1)$(if ($sR.Count) { "; open_halts $openBefore -> $($sR[0].obj.payload.counts.open_halts) (expect +1)" }); the offer again, nothing changed: $nR2 (expect 0)`n"
    $d += "      read: mission-gate revoke offers the snapshot (Send-LamGateTelemetry -Snapshot) after its WriteAllBytes: $revokeRead -> $rvOk`n"
    # THE LAM RUNNER'S CLOSE (validator round 2's U-5): a handoff beside <id>.yaml closes the dispatch -- the snapshot counts
    # it open no longer. The runner's own Send-LamDispatchSnapshot is run after the handoff lands, and the runner is READ for
    # that call once the handoff is settled (worker-written or placed) and again after a rejection record is written.
    $dR = Join-Path $S '.mission\dispatches\D-W7R.yaml'
    Write-W7File $dR "id: D-W7R`nmission_id: $smokeMissionId`nkind: mainline`nfeature_id: F-W7`nassertion_targets: [A-W7]`n"
    $null = Invoke-W7Git $S @('add', '--', '.mission/dispatches/D-W7R.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: a dispatch D-W7R, open')
    # RELEASE-5 reading 3, ruling (aa): OPEN IS A WORKER SPAWNED AND NOT DONE (group B, RB-11). D-W7R is given the spawn-ledger
    # line a spawned worker has -- event spawn, its seq, kind worker, its dispatch_id -- so the writer reads it open before its
    # handoff and the count falls by one when the handoff lands. Appended, never overwriting: the smoke mission holds no
    # ledger of its own, and .mission-runtime is ignored, so the tree stays clean for the verbs.
    $dRLedger = Join-Path $S '.mission-runtime\lam\spawn-ledger.jsonl'
    New-Item -ItemType Directory -Path (Split-Path -Parent $dRLedger) -Force | Out-Null
    [System.IO.File]::AppendAllText($dRLedger, ('{"event":"spawn","seq":1,"kind":"worker","dispatch_id":"D-W7R"}' + "`n"), (New-Object System.Text.UTF8Encoding($false)))
    $null = & $closeOffer   # the feed's snapshot brought up to this state (D-W7R open)
    $lastSnap = @(Get-W7Kind (Get-W7Feed -Root $S) 'mission_snapshot') | Select-Object -Last 1
    $openD0 = if ($lastSnap) { [int]$lastSnap.obj.payload.counts.open_dispatches } else { -1 }
    Write-W7File (Join-Path $S '.mission\dispatches\D-W7R.handoff.yaml') "id: handoff-w7r`ndispatch_id: D-W7R`nterminated_reason: completed`n"
    $bC = Get-W7Feed -Root $S
    $cl1 = & $closeOffer
    $aC = Get-W7Feed -Root $S
    $sC = @(Get-W7Kind ($aC | Select-Object -Skip $bC.Count) 'mission_snapshot')
    $null = & $closeOffer
    $aC2 = Get-W7Feed -Root $S
    $nC2 = @(Get-W7Kind ($aC2 | Select-Object -Skip $aC.Count) 'mission_snapshot').Count
    $null = Invoke-W7Git $S @('add', '--', '.mission/dispatches/D-W7R.handoff.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: D-W7R handed off')
    $rnText = [System.IO.File]::ReadAllText($rnVerb)
    $closeReads = [ordered]@{
        'the function offers the snapshot (Invoke-MissionTelemetry -Snapshot)' = [regex]::IsMatch($rnText, '(?s)function Send-LamDispatchSnapshot \{.{0,700}?Invoke-MissionTelemetry -Root \$MissionRoot -Snapshot')
        'called once the handoff is settled, after the placement'              = [regex]::IsMatch($rnText, '(?s)Copy-Item -LiteralPath \$wtHandoffPath -Destination \$handoffPath.{0,6000}?\n[ \t]*Send-LamDispatchSnapshot[ \t]*\r?\n(?:[ \t]*\r?\n)*[ \t]*\$handoffProblems = @\(\)')
        'called after the rejection record, before exit 3'                     = [regex]::IsMatch($rnText, '(?s)WriteAllText\(\$handoffPath, \$body, [^\r\n]*\r?\n.{0,300}?Send-LamDispatchSnapshot.{0,600}?exit 3')
    }
    $clCalled = @($cl1.out | Where-Object { $_ -eq 'CALLED Send-LamDispatchSnapshot' }).Count -eq 1
    $clOk = $clCalled -and ($openD0 -ge 1) -and ($sC.Count -eq 1) -and ([int]$sC[0].obj.payload.counts.open_dispatches -eq ($openD0 - 1)) -and -not (Test-W7Line $sC[0]) -and ($nC2 -eq 0) -and (@($closeReads.Values | Where-Object { -not $_ }).Count -eq 0)
    $d += "    D-W7R's handoff lands, then the runner's own Send-LamDispatchSnapshot (lifted from lam\mission-dispatch.ps1: $clCalled): $($sC.Count) snapshot(s) (expect 1)$(if ($sC.Count) { "; open_dispatches $openD0 -> $($sC[0].obj.payload.counts.open_dispatches) (expect -1)" }); the offer again, nothing changed: $nC2 (expect 0)`n"
    foreach ($k in $closeReads.Keys) { $d += ("      read: the LAM runner -- {0}: {1}`n" -f $k, $closeReads[$k]) }
    $d += "      -> $clOk`n"
    # THE VALIDATOR RESULT WRITER (validator round 4's A-U5): a -Write that landed moves assertion status, so it offers the
    # snapshot; the same verb with nothing to change -- a check-only run, and a -Write the store refuses -- says nothing.
    $tx = Invoke-W7TranscribeOnce
    $sT = @(Get-W7Kind ($tx.after | Select-Object -Skip $tx.before.Count) 'mission_snapshot')
    $bT = Get-W7Feed -Root $X
    $tc1 = Invoke-W7 -File (Join-Path $X 'tools\lam\transcribe-validator-results.ps1') -Argv @('-Arc', 'w7', '-Assertion', 'A-W7-T1,A-W7-T2', '-PythonExe', $basePy) -Env $xEnv -Cwd $X
    $tc2 = Invoke-W7 -File (Join-Path $X 'tools\lam\transcribe-validator-results.ps1') -Argv @('-Arc', 'w7', '-Assertion', 'A-W7-T1,A-W7-T2', '-Write', '-PythonExe', $basePy) -Env $xEnv -Cwd $X
    $aT = Get-W7Feed -Root $X
    $nT = @($aT | Select-Object -Skip $bT.Count | Where-Object { $_.obj -and @('mission_snapshot', 'assertion_result') -contains $_.obj.kind }).Count
    $txOk = ($tx.run.code -eq 0) -and ($sT.Count -eq 1) -and ($sT[0].obj.payload.assertions.'A-W7-T1' -eq 'green') -and ($sT[0].obj.payload.assertions.'A-W7-T2' -eq 'red') -and -not (Test-W7Line $sT[0]) -and
            ($tc1.code -eq 0) -and ($tc2.code -ne 0) -and ($nT -eq 0)
    $d += "    transcribe-validator-results -Write (exit $($tx.run.code)): $($sT.Count) snapshot(s) (expect 1$(if ($sT.Count) { "; A-W7-T1 $($sT[0].obj.payload.assertions.'A-W7-T1'), A-W7-T2 $($sT[0].obj.payload.assertions.'A-W7-T2')" }))`n"
    $d += "      then check-only (exit $($tc1.code)) and a -Write the store refuses (exit $($tc2.code), expect non-zero): snapshot or assertion_result lines $nT (expect 0) -> $txOk`n"
    # THE ONLY WRITER, BY GREP: 'mission_snapshot' as code appears in exactly one tools file, in tools/lam/.
    # tools\ui\ (UI-1 S2) is the feed's READ-ONLY consumer (ADR-045) and names the kind to read it: its files are
    # read here as readers instead -- none calls the feed's writer or opens any file for writing (its tests\, which
    # write their own per-test homes, aside).
    $writers = @(); $readers = @(); $readerWrites = @()
    # Two Python environments are passed over, each by its full path (RELEASE-5 group A amendment 2, RA-22, V-15's rule):
    # tools\ui\.venv, the dashboard's, and tools\.venv, the host's own -- built on the host, never the framework's code.
    # A .venv anywhere else under tools is read. (__pycache__, as before.)
    $u5Envs = @(((Join-Path $repoRoot 'tools\ui\.venv') + '\'), ((Join-Path $repoRoot 'tools\.venv') + '\'))
    foreach ($fi in @(Get-ChildItem -LiteralPath (Join-Path $repoRoot 'tools') -Recurse -File -Include '*.ps1', '*.psm1', '*.py' -ErrorAction SilentlyContinue)) {
        if ($fi.FullName -match '\\__pycache__\\') { continue }
        if (@($u5Envs | Where-Object { $fi.FullName.StartsWith($_, [System.StringComparison]::OrdinalIgnoreCase) }).Count) { continue }
        $rel = $fi.FullName.Substring($repoRoot.Length).TrimStart('\')
        $txt = [System.IO.File]::ReadAllText($fi.FullName)
        if ($rel -match '^tools\\ui\\' -and $rel -notmatch '^tools\\ui\\tests\\') {
            if ($txt -match 'mission_snapshot') { $readers += $rel }
            if ($txt -match "Write-MissionEvent|Invoke-MissionTelemetry|open\([^)]*,\s*[`"'][wax]b?\+?[`"']|\.write_(text|bytes)\(") { $readerWrites += $rel }
            continue
        }
        if ($rel -match '^tools\\ui\\tests\\') { continue }
        if ($txt -match 'mission_snapshot') { $writers += $rel }
    }
    $fnDefs = @()
    foreach ($wr in $writers) { if ([System.IO.File]::ReadAllText((Join-Path $repoRoot $wr)) -match '(?m)^function Write-MissionSnapshot\b') { $fnDefs += $wr } }
    $grepOk = ($writers.Count -eq 1) -and ($writers[0] -match '^tools\\lam\\') -and ($fnDefs.Count -eq 1) -and ($readerWrites.Count -eq 0)
    $d += "    files under tools\ naming mission_snapshot: $(if ($writers.Count) { $writers -join ', ' } else { '(none)' }) (expect exactly one, in tools\lam\, defining Write-MissionSnapshot)`n"
    $d += "      the read-only consumer tools\ui\ names it in $(if ($readers.Count) { $readers -join ', ' } else { '(none)' }); of its files, writing: $(if ($readerWrites.Count) { $readerWrites -join ', ' } else { '(none)' }) (expect none) -> $grepOk`n"
    Check -Id 'U-5' -Title 'mission_snapshot: emitted by a stage-level verb when the derived state changed (ledger-append, design-start, revoke, transcribe -Write, the LAM runner close), never when it did not; one writer, in tools/lam' `
          -Ok (($n1 -le 1) -and ($n2 -eq 0) -and $chgOk -and ($n4 -eq 0) -and $dsOk -and $concSnapOk -and $rvOk -and $clOk -and $txOk -and $grepOk -and (@($r1.code, $r2.code, $r3.code, $r4.code) -notcontains 1)) -Detail $d
} catch { Write-W7Threw 'U-5' $_ } }

# =================================================================================================
# U-6 / U-7 / U-8 -- never blocks
# =================================================================================================
function Invoke-W7NeverBlocks {
    param([string]$Id, [scriptblock]$Break, [scriptblock]$Restore, [string]$What)
    $sess = ('w7' + $Id.Replace('-', '').ToLower() + '-') + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $did = 'w7-' + $Id.ToLower()
    $pay = { param($n) New-W7ToolPayload -Session $sess -Tool 'Edit' -ToolInput @{ file_path = (Join-Path $S "src\w7-$n.txt") } }
    $p0 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (& $pay 0) -Root $S -Dispatch $did -VHome $H   # starts the session
    $lastSeq = Get-W7LastSeq -Root $S
    $eSha0 = Get-W7Sha $EP
    $err0 = Get-W7ErrCount -Root $S -Dispatch $did
    $verr0 = Get-W7ErrCount -Root $S -Dispatch ($did + 'v')
    $brk = & $Break
    $p1 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (& $pay 1) -Root $S -Dispatch $did -VHome $H
    $vb = Invoke-W7LedgerAppend -Tag ($Id.ToLower()) -Dispatch ($did + 'v')
    $dirExists = Test-Path -LiteralPath (Join-Path $S '.mission-runtime\telemetry')
    $err1 = Get-W7ErrCount -Root $S -Dispatch $did
    $verr1 = Get-W7ErrCount -Root $S -Dispatch ($did + 'v')
    & $Restore $brk
    # E is hashed once it is back where it lives (U-7 takes the folder away), before anything appends again.
    $eSha1 = Get-W7Sha $EP
    $p2 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (& $pay 2) -Root $S -Dispatch $did -VHome $H
    $f2 = Get-W7Feed -Root $S
    $next = @($f2 | Where-Object { $_.obj -and $_.obj.kind -eq 'tool_call' -and $_.obj.payload.session_id -eq $sess }) | Select-Object -Last 1
    $nextSeq = if ($next) { [int64]$next.obj.seq } else { -1 }
    $r = [pscustomobject]@{
        hookExit = $p1.code; verbExit = $vb.code; unchanged = ($eSha0 -eq $eSha1); errDelta = ($err1 - $err0); verbErrDelta = ($verr1 - $verr0)
        nextSeq = $nextSeq; lastSeq = $lastSeq; dirExists = $dirExists; breakNote = $brk
        startOk = ($p0.code -eq 0) -and ($lastSeq -gt 0)
    }
    $r | Add-Member -NotePropertyName ok -NotePropertyValue ($r.startOk -and $r.hookExit -eq 0 -and $r.verbExit -eq 0 -and $r.unchanged -and $r.errDelta -eq 1 -and $r.verbErrDelta -ge 1 -and $r.nextSeq -eq ($r.lastSeq + 1))
    return $r
}
function Format-W7NeverBlocks { param($r)
    return ("    before: the session started and E's last seq is $($r.lastSeq) ($($r.startOk))`n" +
            "    broken ($($r.breakNote)): tool call exit $($r.hookExit) (expect 0); verb exit $($r.verbExit) (expect 0); E unchanged $($r.unchanged) (expect True)`n" +
            "    hook-errors.log entries naming the append: tool call +$($r.errDelta) (expect +1); verb +$($r.verbErrDelta) (expect >= 1)`n" +
            "    restored: the next tool_call's seq $($r.nextSeq) (expect $($r.lastSeq + 1), no gap)`n")
}
if (Want 'U-6') { try {
    $tdir = Join-Path $S '.mission-runtime\telemetry'
    $r = Invoke-W7NeverBlocks -Id 'U-6' -Break {
        $acl = Get-Acl -LiteralPath $tdir
        $me = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
        $rule = New-Object System.Security.AccessControl.FileSystemAccessRule($me, ([System.Security.AccessControl.FileSystemRights]'WriteData, AppendData, CreateDirectories, WriteAttributes, WriteExtendedAttributes, Delete'),
                    ([System.Security.AccessControl.InheritanceFlags]'ContainerInherit, ObjectInherit'), [System.Security.AccessControl.PropagationFlags]::None, [System.Security.AccessControl.AccessControlType]::Deny)
        $acl.AddAccessRule($rule); Set-Acl -LiteralPath $tdir -AclObject $acl
        return 'a Deny write/append ACE for the current user on the telemetry folder, inherited by E'
    } -Restore {
        param($n)
        $acl = Get-Acl -LiteralPath $tdir
        foreach ($ru in @($acl.Access | Where-Object { $_.AccessControlType -eq 'Deny' -and -not $_.IsInherited })) { [void]$acl.RemoveAccessRule($ru) }
        Set-Acl -LiteralPath $tdir -AclObject $acl
    }
    Check -Id 'U-6' -Title 'never blocks, folder read-only: exit 0 for the call and the verb, no line, one hook-errors entry naming the append, seq continues with no gap' -Ok $r.ok -Detail (Format-W7NeverBlocks $r)
} catch { Write-W7Threw 'U-6' $_ } }
if (Want 'U-7') { try {
    $tdir = Join-Path $S '.mission-runtime\telemetry'
    $away = Join-Path $S '.mission-runtime\telemetry-w7away'
    $r = Invoke-W7NeverBlocks -Id 'U-7' -Break {
        Rename-Item -LiteralPath $tdir -NewName 'telemetry-w7away'
        return 'the telemetry folder taken away between appends (renamed aside, so its E can come back and seq can be read on)'
    } -Restore { param($n) Rename-Item -LiteralPath $away -NewName 'telemetry' }
    $d = (Format-W7NeverBlocks $r) + "    the emitter created no directory while it was missing: $(-not $r.dirExists) (expect True)`n"
    Check -Id 'U-7' -Title 'never blocks, folder missing: the same four outcomes, and the emitter creates no directory' -Ok ($r.ok -and -not $r.dirExists) -Detail $d
} catch { Write-W7Threw 'U-7' $_ } }
if (Want 'U-8') { try {
    $d = ''
    $sess = 'w7u8-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $p0 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess -Tool 'Edit' -ToolInput @{ file_path = (Join-Path $S 'src\w7-u8.txt') }) -Root $S -Dispatch 'w7-u8' -VHome $H
    $eSha0 = Get-W7Sha $EP
    $err0 = Get-W7ErrCount -Root $S -Dispatch 'w7-u8'
    $timer = Join-Path $T 'timer.ps1'
    Write-W7File $timer @'
param([string]$Root, [string]$Lib)
. $Lib
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$ok = Write-MissionEvent -Root $Root -Kind 'tool_call' -Payload ([ordered]@{ tool = 'Edit'; exit_code = $null; paths = @(); session_id = 'w7u8-timer'; dispatch_id = 'w7-u8' }) -SourcePath '.mission/mission.yaml' -Hook 'PostToolUse' -DispatchId 'w7-u8'
$sw.Stop()
Write-Output ("ELAPSED_MS " + $sw.ElapsedMilliseconds + " RESULT " + $ok)
exit 0
'@
    $fs = $null
    try {
        $fs = [System.IO.File]::Open($EP, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
        $p1 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess -Tool 'Edit' -ToolInput @{ file_path = (Join-Path $S 'src\w7-u8b.txt') }) -Root $S -Dispatch 'w7-u8' -VHome $H
        $tm = Invoke-W7 -File $timer -Argv @('-Root', $S, '-Lib', (Join-Path $hooksDir 'lib\evidence-common.ps1')) -Env @{ VANGUARD_HOME = $H; MISSION_DISPATCH_ID = 'w7-u8'; CLAUDE_PROJECT_DIR = $S }
    } catch { $p1 = [pscustomobject]@{ code = -1; out = @("could not hold E: $($_.Exception.Message)") }; $tm = [pscustomobject]@{ out = @(); code = -1 } }
    finally { if ($fs) { $fs.Dispose() } }
    $el = -1; $res = ''
    $tl = @($tm.out | Where-Object { $_ -match '^ELAPSED_MS (\d+) RESULT (\S+)' }) | Select-Object -Last 1
    if ($tl -and ($tl -match '^ELAPSED_MS (\d+) RESULT (\S+)')) { $el = [int]$Matches[1]; $res = $Matches[2] }
    $eSha1 = Get-W7Sha $EP
    $err1 = Get-W7ErrCount -Root $S -Dispatch 'w7-u8'
    $bytes = [System.IO.File]::ReadAllBytes($EP)
    $endsLf = ($bytes.Length -gt 0) -and ($bytes[$bytes.Length - 1] -eq 10)
    $ok = ($p0.code -eq 0) -and ($p1.code -eq 0) -and ($el -ge 0) -and ($el -le 1500) -and ($res -eq 'False') -and ($eSha0 -eq $eSha1) -and (($err1 - $err0) -eq 2) -and $endsLf
    $d += "    E held open with FileShare.None by this process:`n"
    $d += "      tool call exit $($p1.code) (expect 0); Write-MissionEvent returned $res in $el ms (expect False, within 500 ms + 1000 ms slack)`n"
    $d += "      E unchanged: $($eSha0 -eq $eSha1); hook-errors.log entries naming the append: +$($err1 - $err0) (expect +2: the call's and the timed one's)`n"
    $d += "    E ends with LF: $endsLf (never a partial line)`n"
    Check -Id 'U-8' -Title 'never blocks, file locked: returns within the 500 ms bound, exit 0, no line, a hook-errors entry, never a partial line' -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-8' $_ } }

# =================================================================================================
# U-9 -- concurrency
# =================================================================================================
if (Want 'U-9') { try {
    $N = 25
    $app = Join-Path $T 'app.ps1'
    Write-W7File $app @'
param([string]$Root, [string]$Lib, [int]$N, [string]$Tag, [string]$Go)
. $Lib
while (-not (Test-Path -LiteralPath $Go)) { Start-Sleep -Milliseconds 20 }
$okN = 0
for ($i = 1; $i -le $N; $i++) {
    if (Write-MissionEvent -Root $Root -Kind 'tool_call' -Payload ([ordered]@{ tool = ('w7-' + $Tag); exit_code = $null; paths = @(); session_id = ('w7u9-' + $Tag); dispatch_id = 'w7-u9' }) -SourcePath '.mission/mission.yaml' -Hook 'PostToolUse' -DispatchId 'w7-u9') { $okN++ }
}
Write-Output "APPENDED $okN"
'@
    $go = Join-Path $T 'go'
    $lastSeq = Get-W7LastSeq -Root $S
    $saved = @{ V = $env:VANGUARD_HOME; C = $env:CLAUDE_PROJECT_DIR }
    $env:VANGUARD_HOME = $H; $env:CLAUDE_PROJECT_DIR = $S
    $libP = Join-Path $hooksDir 'lib\evidence-common.ps1'
    $pa = Start-Process -FilePath $psExe -ArgumentList (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$app`"", '-Root', "`"$S`"", '-Lib', "`"$libP`"", '-N', $N, '-Tag', 'A', '-Go', "`"$go`"") -join ' ') -PassThru -WindowStyle Hidden
    $pb = Start-Process -FilePath $psExe -ArgumentList (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$app`"", '-Root', "`"$S`"", '-Lib', "`"$libP`"", '-N', $N, '-Tag', 'B', '-Go', "`"$go`"") -join ' ') -PassThru -WindowStyle Hidden
    $env:VANGUARD_HOME = $saved.V; $env:CLAUDE_PROJECT_DIR = $saved.C
    Start-Sleep -Seconds 4
    Write-W7File $go 'go'
    $null = $pa.WaitForExit(240000); $null = $pb.WaitForExit(240000)
    $feed9 = Get-W7Feed -Root $S
    $mine = @($feed9 | Where-Object { $_.obj -and $_.obj.kind -eq 'tool_call' -and @('w7u9-A', 'w7u9-B') -contains [string]$_.obj.payload.session_id })
    $seqs = @($mine | ForEach-Object { [int64]$_.obj.seq } | Sort-Object)
    $expect = @(($lastSeq + 1)..($lastSeq + 2 * $N))
    $contig = ($seqs.Count -eq 2 * $N) -and ((Compare-Object $seqs $expect -SyncWindow 0).Count -eq 0)
    $allSeq = @($feed9 | Where-Object { $_.obj } | ForEach-Object { [int64]$_.obj.seq })
    $dups = $allSeq.Count - @($allSeq | Sort-Object -Unique).Count
    $bad = @($mine | ForEach-Object { Test-W7Line $_ } | Where-Object { $_ })
    $d = "    two processes x $N appends to one E at once: $($mine.Count) lines (expect $(2 * $N))`n"
    $d += "    their seqs are $($lastSeq + 1)..$($lastSeq + 2 * $N) with no gap: $contig; duplicate seqs anywhere in E: $dups (expect 0); lines that do not validate: $($bad.Count)`n"
    Check -Id 'U-9' -Title 'concurrency: 2N lines, seq 1..2N over the window with no gap and no duplicate, every line validates' -Ok ($contig -and $dups -eq 0 -and $bad.Count -eq 0) -Detail $d
} catch { Write-W7Threw 'U-9' $_ } }

# =================================================================================================
# U-10 -- a worktree writes its own stream
# =================================================================================================
if (Want 'U-10') { try {
    $wt = Invoke-W7Git $S @('worktree', 'add', '--detach', $W, 'HEAD')
    $pSha0 = Get-W7Sha $EP
    # A WORKTREE IS ITS OWN STREAM (ADR-045: the stream identity is the registry entry (host, checkout path)), and
    # git never brings the ignored telemetry folder along. Unregistered it writes NOTHING -- no feed, and no
    # hook-errors line on the feed's account; registered by the product's step (mission.ps1 register; the LAM
    # runner calls the same Register-MissionWorktree for the worktrees it cuts) it writes its own E from seq 1.
    $sess0 = 'w7u10a-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $r0 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess0 -Tool 'Edit' -ToolInput @{ file_path = (Join-Path $W 'README.md') }) -Root $W -Dispatch 'w7-u10' -VHome $H
    $unregSilent = ($r0.code -eq 0) -and -not (Test-Path -LiteralPath (Join-Path $W '.mission-runtime\telemetry')) -and ((Get-W7ErrCount -Root $W -Dispatch 'w7-u10') -eq 0)
    $rgW = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('register', '-Target', $W) -Env @{ VANGUARD_HOME = $H }
    $wRow = @(Get-W7Rows -VHome $H | Where-Object { $_.checkout_path -eq $W }).Count
    $sess = 'w7u10-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $r = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess -Tool 'Edit' -ToolInput @{ file_path = (Join-Path $W 'README.md') }) -Root $W -Dispatch 'w7-u10' -VHome $H
    $wf = Get-W7Feed -Root $W
    $pSha1 = Get-W7Sha $EP
    $first = if ($wf.Count) { $wf[0].obj } else { $null }
    $mineW = @($wf | Where-Object { $_.obj -and $_.obj.kind -eq 'tool_call' -and $_.obj.payload.session_id -eq $sess })
    $ok = ($wt.code -eq 0) -and $unregSilent -and ($rgW.code -eq 0) -and ($wRow -eq 1) -and ($r.code -eq 0) -and ($null -ne $first) -and ([int64]$first.seq -eq 1) -and
          ($mineW.Count -eq 1) -and ($first.mission_id -eq $smokeMissionId) -and ($first.host_id -eq $hostId) -and ($pSha0 -eq $pSha1)
    $d = "    git worktree add (exit $($wt.code)); before registration a hook call (exit $($r0.code)) wrote no feed, made no folder and no hook-errors line: $unregSilent`n"
    $d += "    mission.ps1 register -Target <worktree> (exit $($rgW.code)): its own registry row: $wRow (expect 1); then a hook call (exit $($r.code)) -> its tool_call in the worktree's E: $($mineW.Count) (expect 1)`n"
    $d += "    the worktree's E: $($wf.Count) line(s); first seq $(if ($first) { $first.seq }) (expect 1); mission_id $(if ($first) { $first.mission_id }) (expect $smokeMissionId); host_id equal: $(if ($first) { $first.host_id -eq $hostId })`n"
    $d += "    the primary's E unchanged: $($pSha0 -eq $pSha1)`n"
    Check -Id 'U-10' -Title "a worktree checkout writes its own E from seq 1, with the primary's mission_id and host_id; the primary's E is unchanged" -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-10' $_ } }

# =================================================================================================
# U-11 -- payload hygiene
# =================================================================================================
if (Want 'U-11') { try {
    $sent = 'W7SENTINEL' + [guid]::NewGuid().ToString('N')
    $sess = 'w7u11-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $b0 = Get-W7Feed -Root $S
    $r = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess -Tool 'Bash' -ToolInput @{ command = "echo $sent"; description = 'w7' } -ToolResponse @{ stdout = "$sent out"; stderr = "$sent err"; interrupted = $false }) -Root $S -Dispatch 'w7-u11' -VHome $H
    $a0 = Get-W7Feed -Root $S
    $new = @(Get-W7Kind ($a0 | Select-Object -Skip $b0.Count) 'tool_call' | Where-Object { $_.obj.payload.session_id -eq $sess })
    $raw = if (Test-Path -LiteralPath $EP) { [System.IO.File]::ReadAllText($EP) } else { '' }
    $hit = $raw.Contains($sent)
    $ok = ($r.code -eq 0) -and ($new.Count -eq 1) -and (-not $hit)
    $d = "    a Bash call whose command, stdout and stderr carry a sentinel: hook exit $($r.code); tool_call lines $($new.Count) (expect 1); the sentinel appears in E: $hit (expect False)`n"
    Check -Id 'U-11' -Title 'payload hygiene: a sentinel in the command and the output appears nowhere in E' -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-11' $_ } }

# =================================================================================================
# U-12 -- commit null when git is absent
# =================================================================================================
if (Want 'U-12') { try {
    $sess = 'w7u12-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $noGitPath = (Join-Path $env:SystemRoot 'System32') + ';' + (Split-Path -Parent $psExe)   # 5.1's folder, under 7 too (row 522)
    $b0 = Get-W7Feed -Root $S
    $r = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sess -Tool 'Edit' -ToolInput @{ file_path = (Join-Path $S 'README.md') }) -Root $S -Dispatch 'w7-u12' -VHome $H -ExtraEnv @{ PATH = $noGitPath }
    $a0 = Get-W7Feed -Root $S
    $new = @(Get-W7Kind ($a0 | Select-Object -Skip $b0.Count) 'tool_call' | Where-Object { $_.obj.payload.session_id -eq $sess })
    $gitThere = $false
    $sv = $env:PATH; try { $env:PATH = $noGitPath; $gitThere = [bool](Get-Command git -ErrorAction SilentlyContinue) } finally { $env:PATH = $sv }
    $ok = (-not $gitThere) -and ($r.code -eq 0) -and ($new.Count -eq 1) -and ($null -eq $new[0].obj.commit) -and (Get-W7Has $new[0].obj 'commit') -and -not (Test-W7Line $new[0])
    $d = "    PATH without git (git resolvable there: $gitThere, expect False); hook exit $($r.code); tool_call lines $($new.Count) (expect 1); commit = $(if ($new.Count) { if ($null -eq $new[0].obj.commit) { 'null' } else { $new[0].obj.commit } }) (expect null)`n"
    Check -Id 'U-12' -Title 'commit is null when git is absent from PATH, and the line is still written' -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-12' $_ } }

# =================================================================================================
# U-13 / U-14 / U-15 -- host_id, the registry, the ignore rule (the fresh init checkout f\, home h2\)
# =================================================================================================
$h2Id = if ($h2After) { ([System.Text.Encoding]::UTF8.GetString($h2Bytes1)).Trim() } else { '' }
if (Want 'U-13') { try {
    $F2 = Join-Path $T 'f2'
    New-Item -ItemType Directory -Path $F2 -Force | Out-Null
    $i2 = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $F2) -Env @{ VANGUARD_HOME = $H2 }
    $bytes2 = if (Test-Path -LiteralPath (Join-Path $H2 'host-id')) { [System.IO.File]::ReadAllBytes((Join-Path $H2 'host-id')) } else { [byte[]]@() }
    $same = ($h2Bytes1.Length -gt 0) -and ([Convert]::ToBase64String($h2Bytes1) -eq [Convert]::ToBase64String($bytes2))
    $isUuid = $h2Id -cmatch '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    $notHost = ($h2Id -ne $env:COMPUTERNAME) -and ($h2Id -ne [System.Net.Dns]::GetHostName()) -and ($h2Id -ne $env:USERNAME)
    $ok = (-not $h2Before) -and $h2After -and $isUuid -and $same -and $notHost -and ($i2.code -eq 0)
    $d = "    home h2 had no host-id before the first mission init: $(-not $h2Before); after it: $h2After`n"
    $d += "    host-id '$h2Id' is a lowercase UUID: $isUuid; a second init (of f2, exit $($i2.code)) left it byte-identical: $same; it is neither the hostname nor the user name: $notHost`n"
    Check -Id 'U-13' -Title 'host_id: mission init mints <VANGUARD_HOME>/host-id as a UUID once; a second run leaves it byte-identical; it is not the hostname or user name' -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-13' $_ } }
if (Want 'U-14') { try {
    $d = ''
    $rows0 = @(Get-W7Rows -VHome $H2)
    $fId = ''
    if (Test-Path -LiteralPath (Join-Path $F '.mission\mission.yaml')) { $mm = [regex]::Match([System.IO.File]::ReadAllText((Join-Path $F '.mission\mission.yaml')), '(?m)^id:\s*(\S+)'); if ($mm.Success) { $fId = $mm.Groups[1].Value } }
    $fRows = @($rows0 | Where-Object { $_.checkout_path -eq $F })
    $ver = ([System.IO.File]::ReadAllText((Join-Path $repoRoot 'VERSION'))).Trim()
    $shapeOk = ($fRows.Count -eq 1) -and ($fRows[0].host_id -eq $h2Id) -and ($fRows[0].mission_id -eq $fId) -and ($fRows[0].framework_version -eq $ver) -and ([string]$fRows[0].registered_at -match '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d{3})?Z$')
    $d += "    rows for f after its init: $($fRows.Count) (expect 1); host_id, mission_id ($fId), framework_version ($ver), registered_at as declared: $shapeOk`n"
    # the same checkout again: init refuses before writing, and the function init calls adds no row
    $i3 = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $F) -Env @{ VANGUARD_HOME = $H2 }
    $rg2 = Invoke-W7 -File $regScript -Argv @('-Root', $F, '-Lib', (Join-Path $repoRoot 'tools\lam\mission-telemetry.ps1')) -Env @{ VANGUARD_HOME = $H2 }
    $rows1 = @(Get-W7Rows -VHome $H2)
    $noDup = (@($rows1 | Where-Object { $_.checkout_path -eq $F }).Count -eq 1) -and ($rows1.Count -eq $rows0.Count)
    $d += "    a second init of f (exit $($i3.code)) and Register-MissionCheckout of f again (exit $($rg2.code)): rows for f $(@($rows1 | Where-Object { $_.checkout_path -eq $F }).Count), total $($rows1.Count) (was $($rows0.Count)) -> no row added: $noDup`n"
    # a row whose path is gone is left in place
    $Fg = Join-Path $T 'fg'
    New-Item -ItemType Directory -Path $Fg -Force | Out-Null
    $ig = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $Fg) -Env @{ VANGUARD_HOME = $H2 }
    Remove-Item -LiteralPath $Fg -Recurse -Force
    $Fh = Join-Path $T 'fh'
    New-Item -ItemType Directory -Path $Fh -Force | Out-Null
    $ih = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $Fh) -Env @{ VANGUARD_HOME = $H2 }
    $rows2 = @(Get-W7Rows -VHome $H2)
    $kept = (@($rows2 | Where-Object { $_.checkout_path -eq $Fg }).Count -eq 1) -and (@($rows2 | Where-Object { $_.checkout_path -eq $Fh }).Count -eq 1)
    $d += "    init of fg (exit $($ig.code)), fg deleted, init of fh (exit $($ih.code)): fg's row still present and fh's added: $kept`n"
    Check -Id 'U-14' -Title 'registry: mission init appends one {host_id, checkout_path, mission_id, registered_at, framework_version} row; none for a registered checkout; rows are never pruned' -Ok ($shapeOk -and $noDup -and $kept) -Detail $d
} catch { Write-W7Threw 'U-14' $_ } }
if (Want 'U-15') { try {
    # ITS OWN FRESH INSTALL, untouched by any verb: f\ has run spec-bump by now, and spec-bump leaves its commit
    # message file .mission-runtime/commit-msg-*.txt behind -- a porcelain line that is not the feed's (disclosed).
    $FI = Join-Path $T 'fi'
    New-Item -ItemType Directory -Path $FI -Force | Out-Null
    $iI = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $FI) -Env @{ VANGUARD_HOME = $H2 }
    $null = Invoke-W7Git $FI @('init', '-q'); $null = Invoke-W7Git $FI @('add', '-A'); $null = Invoke-W7Git $FI @('commit', '-q', '-m', 'w7 fixture: a fresh install')
    $st0 = Invoke-W7Git $FI @('status', '--porcelain')
    $ci = Invoke-W7Git $FI @('check-ignore', '-q', '.mission-runtime/telemetry/events.jsonl')
    $app5 = Join-Path $T 'app5.ps1'
    Write-W7File $app5 @'
param([string]$Root, [string]$Lib, [int]$N)
. $Lib
$okN = 0
for ($i = 1; $i -le $N; $i++) { if (Write-MissionEvent -Root $Root -Kind 'tool_call' -Payload ([ordered]@{ tool = 'w7-u15'; exit_code = $null; paths = @(); session_id = 'w7u15'; dispatch_id = 'w7-u15' }) -SourcePath '.mission/mission.yaml' -Hook 'PostToolUse' -DispatchId 'w7-u15') { $okN++ } }
Write-Output "APPENDED $okN"
'@
    $b0 = Get-W7Feed -Root $FI
    $ap = Invoke-W7 -File $app5 -Argv @('-Root', $FI, '-Lib', (Join-Path $hooksDir 'lib\evidence-common.ps1'), '-N', '5') -Env @{ VANGUARD_HOME = $H2; CLAUDE_PROJECT_DIR = $FI }
    $a0 = Get-W7Feed -Root $FI
    $added = $a0.Count - $b0.Count
    $st = Invoke-W7Git $FI @('status', '--porcelain')
    $clean = ($st.code -eq 0) -and (@($st.out | Where-Object { $_ }).Count -eq 0)
    $clean0 = (@($st0.out | Where-Object { $_ }).Count -eq 0)
    $ok = ($iI.code -eq 0) -and $clean0 -and ($ci.code -eq 0) -and ($added -eq 5) -and $clean
    $d = "    a fresh install: mission init (exit $($iI.code)), git init, everything committed; porcelain before the appends empty: $clean0`n"
    $d += "    git check-ignore .mission-runtime/telemetry/events.jsonl there: exit $($ci.code) (expect 0)`n"
    $d += "    5 appends: E gained $added line(s) (expect 5); git status --porcelain afterwards: $(if ($clean) { '(empty)' } else { ($st.out -join ' | ') })`n"
    Check -Id 'U-15' -Title "ignored, never committed: check-ignore succeeds in a fresh install and the porcelain stays empty after N appends" -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-15' $_ } }

# =================================================================================================
# U-16 -- every line validates
# =================================================================================================
if (Want 'U-16') { try {
    $d = ''
    $tot = 0; $rej = 0; $kindsSeen = @{}
    foreach ($rt in @($S, $F, $W, (Join-Path $T 'fi'), (Join-Path $T 'fd'), $X)) {
        $feed16 = Get-W7Feed -Root $rt
        $bad = @()
        foreach ($l in $feed16) {
            $tot++
            $v = Test-W7Line $l
            if ($v) { $rej++; $bad += $v }
            elseif ($l.obj) { $kindsSeen[[string]$l.obj.kind] = $true }
        }
        $d += "    $rt : $($feed16.Count) line(s), $($bad.Count) rejected$(if ($bad.Count) { ': ' + (($bad | Select-Object -First 3) -join '; ') })`n"
    }
    $need = @('tool_call', 'session_start', 'session_stop', 'dispatch_finalized', 'compact', 'ledger_row', 'spec_bumped', 'gate_expired', 'gate_minted', 'gate_consumed', 'halt_raised', 'halt_resolved', 'verify_result', 'tip_observed', 'mission_snapshot', 'dispatch_opened', 'assertion_result')
    $absentKinds = @($need | Where-Object { -not $kindsSeen.ContainsKey($_) })
    $d += "    lines: $tot; rejected: $rej (expect 0); kinds U-2..U-5 should have left that no stream carries: $(if ($absentKinds.Count) { $absentKinds -join ', ' } else { '(none)' })`n"
    $full = ($Only.Count -eq 0)
    $ok = ($tot -gt 0) -and ($rej -eq 0) -and ((-not $full) -or $absentKinds.Count -eq 0)
    Check -Id 'U-16' -Title 'after U-2..U-5 every line of every stream validates against the schema, zero rejections' -Ok $ok -Detail $d
} catch { Write-W7Threw 'U-16' $_ } }

# =================================================================================================
# U-17 -- snapshot milestones (UI-1 S2-AM1, s2-amendment-1.md)
# =================================================================================================
if (Want 'U-17') { try {
    $d = ''
    $tsRx = '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}Z$'
    $msKeys = @('title', 'status', 'assertions_total', 'assertions_green', 'started_ts', 'done_ts')
    $lastSnap17 = { param($Root) @(Get-W7Kind (Get-W7Feed -Root $Root) 'mission_snapshot') | Select-Object -Last 1 }
    $m1Of = { param($line) if ($line -and (Get-W7Has $line.obj.payload 'milestones') -and (Get-W7Has $line.obj.payload.milestones 'M-1')) { $line.obj.payload.milestones.'M-1' } else { $null } }
    # THE SPEC the smoke mission's current.txt names; a status line is written into (and taken out of) its M-1 block
    $tok17 = ([System.IO.File]::ReadAllText((Join-Path $S '.mission\spec\current.txt'))).Trim()
    $spec17 = Join-Path $S (".mission\spec\" + $tok17)
    $orig17 = [System.IO.File]::ReadAllText($spec17)
    $nameAt = [regex]::Match($orig17, '(?m)^[ \t]+name:[ \t]*"Smoke milestone"[^\n]*\n')
    $setStatus = { param([string]$St, [string]$Why)
        $text17 = if ($St) { $orig17.Insert($nameAt.Index + $nameAt.Length, "    status: $St`n") } else { $orig17 }
        Write-W7File $spec17 $text17
        $null = Invoke-W7Git $S @('add', '--', ('.mission/spec/' + $tok17)); $null = Invoke-W7Git $S @('commit', '-q', '-m', "w7 fixture: $Why")
    }
    # a stamped time: the ts form, and within 120 s of the line's own ts (the writer stamps it just before the append)
    $near = { param($v, $line)
        if (-not ($v -is [string]) -or ($v -notmatch $tsRx) -or -not $line) { return $false }
        $fmt17 = 'yyyy-MM-ddTHH:mm:ss.fffZ'; $ci = [System.Globalization.CultureInfo]::InvariantCulture
        return ([Math]::Abs(([datetime]::ParseExact($line.obj.ts, $fmt17, $ci) - [datetime]::ParseExact($v, $fmt17, $ci)).TotalSeconds) -lt 120)
    }
    $null = Invoke-W7LedgerAppend -Tag 'u17a'   # the feed's snapshot brought up to this state
    $prev = & $lastSnap17 $S
    $d += "    the smoke spec ($tok17): M-1 block found: $($nameAt.Success); the last snapshot before the changes: seq $(if ($prev) { $prev.obj.seq } else { '(none)' })`n"
    # A MILESTONE STATUS CHANGE MOVES snapshot_sha256: four changes, each one new snapshot carrying it; then none.
    $steps = @(); $chgOk = $nameAt.Success -and ($null -ne $prev)
    foreach ($st in @('active', 'passed', 'pending', 'active')) {
        & $setStatus $st "M-1 status $st"
        $before = Get-W7Feed -Root $S
        $rv = Invoke-W7LedgerAppend -Tag ('u17' + $st)
        $after = Get-W7Feed -Root $S
        $new = @(Get-W7Kind ($after | Select-Object -Skip $before.Count) 'mission_snapshot')
        $m = if ($new.Count) { & $m1Of $new[-1] } else { $null }
        $pm = & $m1Of $prev
        $ok1 = ($new.Count -eq 1) -and $m -and ($m.status -ceq $st) -and ($new[0].obj.payload.snapshot_sha256 -cne $prev.obj.payload.snapshot_sha256) -and -not (Test-W7Line $new[0])
        # the times: stamped on the observed transition, carried otherwise, null when pending
        $tsOk = $false
        if ($m) {
            switch ($st) {
                'passed'  { $tsOk = (& $near $m.done_ts $new[0]) -and ($m.started_ts -ceq $pm.started_ts) }
                'pending' { $tsOk = ($null -eq $m.started_ts) -and ($null -eq $m.done_ts) }
                'active'  { $tsOk = ($null -eq $m.done_ts) -and $(if ($pm.status -ceq 'pending') { & $near $m.started_ts $new[0] } else { $m.started_ts -ceq $pm.started_ts }) }
            }
        }
        $steps += "M-1 $($pm.status) -> ${st}: $($new.Count) snapshot(s) (expect 1), status $(if ($m) { $m.status }), started_ts $(if ($m) { $m.started_ts }), done_ts $(if ($m) { $m.done_ts }), times $tsOk, verb exit $($rv.code)"
        $chgOk = $chgOk -and $ok1 -and $tsOk
        if ($new.Count) { $prev = $new[-1] }
    }
    foreach ($stepLine in $steps) { $d += "      $stepLine`n" }
    $bU = Get-W7Feed -Root $S
    $null = Invoke-W7LedgerAppend -Tag 'u17same'
    $nSame = @(Get-W7Kind ((Get-W7Feed -Root $S) | Select-Object -Skip $bU.Count) 'mission_snapshot').Count
    $d += "    nothing changed, ledger-append again: $nSame snapshot(s) (expect 0) -> status changes $chgOk`n"
    # CONCURRENT OFFERS after ONE milestone change that stamps a time (-> passed): the times are kept out of the hash,
    # so three processes at once write ONE snapshot.
    & $setStatus 'passed' 'M-1 status passed, offered three times at once'
    $snap17 = Join-Path $T 'snap17.ps1'
    Write-W7File $snap17 @'
param([string]$Root, [string]$Tm, [string]$Go)
. $Tm
while (-not (Test-Path -LiteralPath $Go)) { Start-Sleep -Milliseconds 20 }
Invoke-MissionTelemetry -Root $Root -Snapshot -Verb 'w7-u17-concurrent'
'@
    $go17 = Join-Path $T 'go17'
    $bC = Get-W7Feed -Root $S
    $saved17 = $env:VANGUARD_HOME; $env:VANGUARD_HOME = $H
    $procs17 = @()
    try {
        foreach ($i in 1..3) {
            $procs17 += Start-Process -FilePath $psExe -ArgumentList (@('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$snap17`"", '-Root', "`"$S`"", '-Tm', ('"' + (Join-Path $S 'tools\lam\mission-telemetry.ps1') + '"'), '-Go', "`"$go17`"") -join ' ') -PassThru -WindowStyle Hidden
        }
    } finally { $env:VANGUARD_HOME = $saved17 }
    Start-Sleep -Seconds 4
    Write-W7File $go17 'go'
    foreach ($p17 in $procs17) { $null = $p17.WaitForExit(180000) }
    $sC = @(Get-W7Kind ((Get-W7Feed -Root $S) | Select-Object -Skip $bC.Count) 'mission_snapshot')
    $concOk = ($sC.Count -eq 1) -and ((& $m1Of $sC[0]).status -ceq 'passed') -and (& $near (& $m1Of $sC[0]).done_ts $sC[0])
    $d += "    three concurrent offers after M-1 -> passed: $($sC.Count) snapshot(s) (expect 1, done_ts stamped) -> $concOk`n"
    & $setStatus $null 'M-1 status line taken out again'
    $null = Invoke-W7LedgerAppend -Tag 'u17z'
    # THE DERIVATION: the smoke mission's latest map is its spec's milestone list, totals from the spec, green from the
    # snapshot's own assertion map; the fresh install x\ (milestones: []) carries an empty map.
    $ls = & $lastSnap17 $S
    $sec17 = [regex]::Match($orig17, '(?ms)^milestones:[^\r\n]*\r?\n(.*?)(?=^[A-Za-z_]|\z)')
    $specIds = @([regex]::Matches($sec17.Groups[1].Value, '(?m)^\s*-\s+id:\s*(\S+)') | ForEach-Object { $_.Groups[1].Value.Trim('"', "'") })
    $mapIds = if ($ls -and (Get-W7Has $ls.obj.payload 'milestones')) { @($ls.obj.payload.milestones.PSObject.Properties | ForEach-Object { $_.Name }) } else { @() }
    $al = [regex]::Match($sec17.Groups[1].Value, '(?m)^\s+assertions:\s*\[([^\]]*)\]')
    $listed = @($al.Groups[1].Value -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $mL = & $m1Of $ls
    $greenL = @($listed | Where-Object { $ls -and (Get-W7Has $ls.obj.payload.assertions $_) -and ($ls.obj.payload.assertions.$_ -ceq 'green') }).Count
    $statusL = @($listed | Where-Object { $ls -and (Get-W7Has $ls.obj.payload.assertions $_) -and ($ls.obj.payload.assertions.$_ -cne 'pending') }).Count
    $wantSt = if ($listed.Count -and $greenL -eq $listed.Count) { 'passed' } elseif (($ls.obj.payload.current_milestone -ceq 'M-1') -or $statusL) { 'active' } else { 'pending' }
    $derOk = ($specIds.Count -ge 1) -and ((@($mapIds) -join ',') -ceq (@($specIds | Sort-Object) -join ',')) -and $mL -and ($mL.title -ceq 'Smoke milestone') -and
             ($mL.assertions_total -eq $listed.Count) -and ($mL.assertions_green -eq $greenL) -and ($mL.status -ceq $wantSt)
    $d += "    derivation: spec ids $($specIds -join ',') = map ids $($mapIds -join ','); M-1 title '$($mL.title)', total $($mL.assertions_total) (spec lists $($listed.Count)), green $($mL.assertions_green) (snapshot says $greenL), status $($mL.status) -> $derOk`n"
    $xs = & $lastSnap17 $X
    $xOk = ($null -eq $xs) -or ((Get-W7Has $xs.obj.payload 'milestones') -and ($xs.obj.payload.milestones -is [System.Management.Automation.PSCustomObject]) -and (@($xs.obj.payload.milestones.PSObject.Properties).Count -eq 0))
    $d += "    x\ (milestones: [] in its spec): its last snapshot's map $(if ($xs) { 'has ' + @($xs.obj.payload.milestones.PSObject.Properties).Count + ' entr(ies)' } else { '(no snapshot in x)' }) (expect 0) -> $xOk`n"
    # PRESENT ON EVERY SNAPSHOT, every entry exactly the six fields
    $nSnap = 0; $shapeBad = @()
    foreach ($rt in @($S, $F, $W, (Join-Path $T 'fi'), (Join-Path $T 'fd'), $X)) {
        foreach ($l in @(Get-W7Kind (Get-W7Feed -Root $rt) 'mission_snapshot')) {
            $nSnap++
            if (-not (Get-W7Has $l.obj.payload 'milestones') -or -not ($l.obj.payload.milestones -is [System.Management.Automation.PSCustomObject])) { $shapeBad += "$rt seq $($l.obj.seq): no milestones map"; continue }
            foreach ($pp in @($l.obj.payload.milestones.PSObject.Properties)) {
                $e = $pp.Value
                $names = @($e.PSObject.Properties | ForEach-Object { $_.Name })
                $bad = (($names -join ',') -cne ($msKeys -join ',') -and ((@($names | Sort-Object) -join ',') -cne (@($msKeys | Sort-Object) -join ','))) -or
                       -not ($e.status -is [string]) -or -not (Test-W7Type $e.assertions_total 'integer') -or -not (Test-W7Type $e.assertions_green 'integer') -or
                       -not (($null -eq $e.started_ts) -or ([string]$e.started_ts -match $tsRx)) -or -not (($null -eq $e.done_ts) -or ([string]$e.done_ts -match $tsRx))
                if ($bad) { $shapeBad += "$rt seq $($l.obj.seq) $($pp.Name): fields $($names -join ',')" }
            }
        }
    }
    $shapeOk = ($nSnap -gt 0) -and ($shapeBad.Count -eq 0)
    $d += "    every mission_snapshot of every stream: $nSnap, without the map or with an entry not {$($msKeys -join ', ')}: $($shapeBad.Count)$(if ($shapeBad.Count) { ' -- ' + (($shapeBad | Select-Object -First 3) -join '; ') }) -> $shapeOk`n"
    # SS14 NAMES THE FIELD; THE SCHEMA FILE IS THE PINNED ONE (the S0 contract's file, sha256 pinned by s2-amendment-1.md's
    # batch, then amended, additively, by RELEASE-4 S1 F-P1b -- the milestone status enum, schema 1.1 -- and by UI-2 S1 A-2,
    # register row 500 -- the kind subagent_stop, schema 1.2; the pin moves with each amendment, 5df0c32e... at 1.1; 9c58a976...
    # at 1.3.2, the S0 file as RELEASE-4 S1 F-P1b and UI-2 S1 A-2 amended it, its LM2-ADR-045 citation qualified at UI-2 S1c
    # row 523; and UI-3 amendment 3, UC-37 (1.3.3): the kind goal_verdict and its payload, additive since framework 1.3.3, the
    # feed's schema_version unchanged (ruling (ab)) -- ed6a5f36..., the file as commit d6141a2 left it; and RELEASE-6 R6-6
    # (1.3.4, ruling (t)): the kind verify_admitted and its payload, additive since framework 1.3.4, no version step --
    # dc6ab6e5..., the file as RELEASE-6 R-6 framework 1's R6-6 commit leaves it)
    $row14 = @([System.IO.File]::ReadAllLines((Join-Path $repoRoot 'docs\framework\expanded-schemas.md')) | Where-Object { $_.StartsWith('| `mission_snapshot` |') })
    $docOk = ($row14.Count -eq 1) -and ($row14[0].Contains('`milestones`')) -and (@($msKeys | Where-Object { -not $row14[0].Contains('`' + $_ + '`') }).Count -eq 0)
    # read on the lock's fold-crlf-text basis (RELEASE-4 S1 F-P3, standing 147): an LF and a CRLF checkout of the same tree
    # read alike, a changed byte does not
    $schemaSha = Get-W7FoldSha $schemaPath
    $schemaOk = ($schemaSha -ceq 'dc6ab6e5c0ac321bb97fee2164669fdf27818eddf4ed361d9607cebbd40f7378')
    $d += "    expanded-schemas.md SS14 mission_snapshot row names milestones and its six fields: $docOk; mission-event.schema.json sha256 on the fold-crlf-text basis $schemaSha (expect dc6ab6e5..., the 1.3.3 file (ed6a5f36...: the 1.3.2 file with UI-3 amendment 3's UC-37 kind goal_verdict) with RELEASE-6 R6-6's kind verify_admitted, additive since 1.3.4) -> $schemaOk`n"
    Check -Id 'U-17' -Title 'every mission_snapshot carries milestones (title, status, assertion totals, observed times) from the one writer; a milestone change moves snapshot_sha256, an unchanged state emits none; SS14 names it, the schema file unchanged' `
          -Ok ($chgOk -and ($nSame -eq 0) -and $concOk -and $derOk -and $xOk -and $shapeOk -and $docOk -and $schemaOk) -Detail $d
} catch { Write-W7Threw 'U-17' $_ } }

# =================================================================================================
# THE 1.1.0 DASHBOARD PATCH (RELEASE-4 S1, group P; s1-falsifiers.md and its amendment 1) -- the members that need the
# fixture above. The fixture-free ones (U-19, U-20, U-22 .. U-27, U-30) stand before THE FIXTURE.
# =================================================================================================
# A spec status line written into (and taken out of) the smoke mission's M-1 block, committed: the writer reads the spec
# current.txt names.
function Set-W7MilestoneStatus { param([AllowNull()][string]$St, [string]$Why)
    $tok = ([System.IO.File]::ReadAllText((Join-Path $S '.mission\spec\current.txt'))).Trim()
    $sp = Join-Path $S (".mission\spec\" + $tok)
    if (-not $script:W7SpecOrig) { $script:W7SpecOrig = [System.IO.File]::ReadAllText($sp) }
    $na = [regex]::Match($script:W7SpecOrig, '(?m)^[ \t]+name:[ \t]*"Smoke milestone"[^\n]*\n')
    $tx = if ($St) { $script:W7SpecOrig.Insert($na.Index + $na.Length, "    status: $St`n") } else { $script:W7SpecOrig }
    Write-W7File $sp $tx
    $null = Invoke-W7Git $S @('add', '--', ('.mission/spec/' + $tok)); $null = Invoke-W7Git $S @('commit', '-q', '-m', "w7 fixture: $Why")
    return $na.Success
}
$w7Closed = @('passed', 'active', 'pending', 'withdrawn')

# U-18 -- F-P1a (register row 497, W-1): milestone status normalised at the one writer
if (Want 'U-18') { try {
    $d = ''
    $null = Invoke-W7LedgerAppend -Tag 'u18a'
    $steps = @(); $ok = $true
    # each spec word, written into M-1: the snapshot's M-1 status is the map's value (done -> passed, withdrawn -> withdrawn)
    # (pending first, so that each later word is a change of the derived state and a snapshot is due)
    foreach ($pair in @(@('pending', 'pending'), @('done', 'passed'), @('withdrawn', 'withdrawn'), @('active', 'active'))) {
        $found = Set-W7MilestoneStatus $pair[0] "M-1 spec status $($pair[0])"
        $before = Get-W7Feed -Root $S
        $rv = Invoke-W7LedgerAppend -Tag ('u18' + $pair[0])
        $new = @(Get-W7Kind ((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count) 'mission_snapshot')
        $st = if ($new.Count) { $new[-1].obj.payload.milestones.'M-1'.status } else { '(no snapshot)' }
        $one = $found -and ($new.Count -eq 1) -and ([string]$st -ceq $pair[1]) -and -not (Test-W7Line $new[-1])
        $steps += "spec word '$($pair[0])' -> $($new.Count) snapshot(s), M-1 status '$st' (expect '$($pair[1])') -> $one"
        $ok = $ok -and $one
    }
    # a spec word outside the map: refused with a named reason, no snapshot emitted (never a silent fifth value)
    $errLog = Join-Path $S '.mission-runtime\evidence\w7-u18\hook-errors.log'
    $null = Set-W7MilestoneStatus 'finished' 'M-1 spec status finished'
    $before = Get-W7Feed -Root $S
    $rv = Invoke-W7LedgerAppend -Tag 'u18finished' -Dispatch 'w7-u18'
    $newR = @(Get-W7Kind ((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count) 'mission_snapshot')
    $errs = @(if (Test-Path -LiteralPath $errLog) { [System.IO.File]::ReadAllLines($errLog) | Where-Object { $_ -match 'REFUSED' -and $_ -match "'finished'" -and $_ -match 'M-1' } })
    $refOk = ($newR.Count -eq 0) -and ($errs.Count -eq 1) -and ($rv.code -eq 0)
    $steps += "spec word 'finished' (outside the map) -> $($newR.Count) snapshot(s) (expect 0), verb exit $($rv.code), hook-errors lines naming the refusal: $($errs.Count) (expect 1)$(if ($errs.Count) { ' -- ' + $errs[0] }) -> $refOk"
    $null = Set-W7MilestoneStatus $null 'M-1 status line taken out again'
    $null = Invoke-W7LedgerAppend -Tag 'u18z'
    foreach ($sl in $steps) { $d += "    $sl`n" }
    # every snapshot of every stream of this run: milestone statuses within the closed set
    $bad = @(); $n = 0
    foreach ($rt in @($S, $F, $W, $X)) {
        foreach ($l in @(Get-W7Kind (Get-W7Feed -Root $rt) 'mission_snapshot')) {
            if (-not (Get-W7Has $l.obj.payload 'milestones')) { continue }
            foreach ($pp in @($l.obj.payload.milestones.PSObject.Properties)) { $n++; if ($w7Closed -cnotcontains [string]$pp.Value.status) { $bad += "$rt seq $($l.obj.seq) $($pp.Name) '$($pp.Value.status)'" } }
        }
    }
    $d += "    every milestone entry of every snapshot of this run ($n): status outside {$($w7Closed -join ', ')}: $($bad.Count)$(if ($bad.Count) { ' -- ' + (($bad | Select-Object -First 3) -join '; ') })`n"
    Check -Id 'U-18' -Title 'F-P1a (row 497): the one writer maps spec words at emit (done -> passed, withdrawn -> withdrawn); a word outside the map is refused with a named reason and no snapshot' `
          -Ok ($ok -and $refOk -and $bad.Count -eq 0) -Detail $d
} catch { Write-W7Threw 'U-18' $_ } }

# U-21 -- F-P2a (register row 500, W-4): SubagentStop registered in the settings template and the installed hook set; it
# emits one session_stop for the subagent's own session_start id, and never blocks the stop. RELEASE-4 S2 F-H15: the
# template is the file manifest row 2 names (what install.ps1 writes), held to that row, and the proposal byte-equal to it.
# provenance/ is not installed (RELEASE-4 S3 F-P1-fix: S2's P-1 kept this member from running in a project; once it ran there
# it threw on the absent manifest): where provenance\manifest.jsonl does not stand, the member SKIPS BY NAME.
$u21Why = if (Test-Path -LiteralPath (Join-Path $repoRoot 'provenance\manifest.jsonl') -PathType Leaf) { $null } else { "provenance\manifest.jsonl is not in this checkout (an installed framework: provenance/ is not installed), and the member holds the settings template to its manifest row (F-H15)" }
if ((Want 'U-21') -and $u21Why) { Check -Id 'U-21' -Title 'F-P2a as cured by UI-2 S1 A-2 (row 500; F-H15): SubagentStop is registered in the settings template a customer receives and the installed hook set; it appends ONE subagent_stop (agent_id and parent_session_id; else parent_session_id and subagent_ordinal), never a session_stop, and never blocks; the parent''s Stop with a running background task says nothing, its own Stop says session_stop then dispatch_finalized' -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $u21Why" }
elseif (Want 'U-21') { try {
    $d = ''
    # WHAT A CUSTOMER RECEIVES (RELEASE-4 S2 F-H15): the TEMPLATE the manifest row whose destination is .claude/settings.json
    # names -- the file install.ps1 writes into a project that has none, and only while the row's sha256 and bytes are the
    # file's (install.ps1 and release.ps1 refuse a source that is not). The proposal is read too, and must be byte-equal.
    $mf21 = @([System.IO.File]::ReadAllLines((Join-Path $repoRoot 'provenance\manifest.jsonl')) | Select-Object -Skip 1 | Where-Object { $_ } | ForEach-Object { $_ | ConvertFrom-Json } | Where-Object { [string]$_.destination -ceq '.claude/settings.json' })
    $row21 = if ($mf21.Count -eq 1) { $mf21[0] } else { $null }
    $tplPath = if ($row21) { Join-Path $repoRoot (([string]$row21.path) -replace '/', '\') } else { '' }
    $tplSha = if ($tplPath) { Get-W7Sha $tplPath } else { '' }
    $tplLen = if ($tplSha) { (Get-Item -LiteralPath $tplPath).Length } else { -1 }
    $rowOk = [bool]$row21 -and ([string]$row21.class -ceq 'TEMPLATE') -and $tplSha -and ($tplSha -ceq [string]$row21.sha256) -and ($tplLen -eq [long]$row21.bytes)
    $d += "    manifest rows with destination .claude/settings.json: $($mf21.Count) (expect 1)$(if ($row21) { '; class ' + $row21.class + ', row ' + ([string]$row21.sha256).Substring(0, 8) + '/' + $row21.bytes + ', file ' + $(if ($tplSha) { $tplSha.Substring(0, 8) } else { '(absent)' }) + '/' + $tplLen }) -> the row is the file's (what install.ps1 accepts): $rowOk`n"
    $propPath = Join-Path $repoRoot 'tools\evidence-hooks-next\claude-settings.proposed.json'
    $propEq = $tplSha -and ((Get-W7Sha $propPath) -ceq $tplSha)
    $d += "    claude-settings.proposed.json byte-equal to that template: $propEq`n"
    $tpl = if ($tplSha) { [System.IO.File]::ReadAllText($tplPath) | ConvertFrom-Json } else { $null }
    $reg = @(); if ($tpl -and (Get-W7Has $tpl.hooks 'SubagentStop')) { foreach ($g21 in @($tpl.hooks.SubagentStop)) { foreach ($hk21 in @($g21.hooks)) { $reg += [pscustomobject]@{ matcher = [string]$g21.matcher; type = [string]$hk21.type; cmd = [string]$hk21.command; timeout = $hk21.timeout } } } }
    $ssHook = 'evidence-subagent-stop.ps1'
    $regOk = $rowOk -and $propEq -and (@($reg | Where-Object { $_.matcher -ceq '*' -and $_.type -ceq 'command' -and $_.cmd.Contains('$CLAUDE_PROJECT_DIR/tools/evidence-hooks-next/hooks/' + $ssHook) }).Count -eq 1)
    $setOk = Test-Path -LiteralPath (Join-Path $hooksDir $ssHook) -PathType Leaf
    $d += "    the template registers SubagentStop (matcher *, a command naming the next-gen $ssHook): $regOk$(if ($reg.Count) { ' -- ' + (($reg | ForEach-Object { $_.cmd }) -join '; ') }); the installed hook set holds it: $setOk`n"
    # UI-2 S1 (A-2, register row 500), AS THE LIVE HARNESS SENDS IT (A-3, Claude Code 2.1.312): a subagent's hooks carry the
    # PARENT's session_id -- its tool calls are stamped with the parent -- and SubagentStop carries agent_id, agent_type and
    # agent_transcript_path besides, while the Agent call itself runs in the background (the parent's turn may end first).
    # So: the parent's first PostToolUse starts the parent's session; the subagent's SubagentStop must append ONE
    # subagent_stop naming agent_id and parent_session_id (form (i)) -- never a session_stop, never a dispatch_finalized; a
    # payload with no agent id gets form (ii), parent_session_id and subagent_ordinal. RELEASE-4's F-P2a read a subagent's
    # stop as a stop of "the subagent's own session", a session the harness never gives it.
    $sub = 'w7u21-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $aid = 'a' + [guid]::NewGuid().ToString('N').Substring(0, 16)
    $p0 = Invoke-W7Hook -Hook 'evidence-post-tool-use.ps1' -Payload (New-W7ToolPayload -Session $sub -Tool 'Agent' -ToolInput @{ description = 'w7'; prompt = 'w7'; subagent_type = 'general-purpose' }) -Root $S -Dispatch $null -VHome $H
    $starts = @(Get-W7Kind (Get-W7Feed -Root $S) 'session_start' | Where-Object { $_.obj.payload.session_id -ceq $sub })
    $bgRun = @(@{ id = $aid; type = 'subagent'; status = 'running'; description = 'w7'; agent_type = 'general-purpose' })
    $stopPay = @{ session_id = $sub; hook_event_name = 'SubagentStop'; stop_hook_active = $false; transcript_path = ''; agent_id = $aid; agent_type = 'general-purpose'
                  agent_transcript_path = (Join-Path $S ".claude\subagents\agent-$aid.jsonl"); background_tasks = $bgRun }
    # never blocks: the feed held exclusively by another process's handle (U-8's case) -- exit 0, no line, a hook-errors entry
    $EP21 = Get-W7FeedPath -Root $S
    $eSha0 = Get-W7Sha $EP21
    $did21 = if ($starts.Count) { [string]$starts[0].obj.payload.dispatch_id } else { "session-$sub" }
    $err0 = Get-W7ErrCount -Root $S -Dispatch $did21
    $lock = $null; $sl = $null
    $d += "    the subagent's first PostToolUse: exit $($p0.code)$(if ($p0.code -ne 0 -or -not $starts.Count) { ' -- ' + ((@($p0.out) | Select-Object -Last 4) -join ' | ') })`n"
    if ($setOk -and (Test-Path -LiteralPath $EP21 -PathType Leaf)) {
        $lock = [System.IO.File]::Open($EP21, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
        try { $sl = Invoke-W7Hook -Hook $ssHook -Payload $stopPay -Root $S -Dispatch $null -VHome $H } finally { $lock.Dispose() }
    }
    $eSha1 = Get-W7Sha $EP21
    $err1 = Get-W7ErrCount -Root $S -Dispatch $did21
    $nbOk = $setOk -and ($sl.code -eq 0) -and ($eSha0 -ceq $eSha1) -and (($err1 - $err0) -ge 1) -and ($sl.ms -lt 15000)
    $d += "    SubagentStop with the feed locked: exit $(if ($sl) { $sl.code } else { '(not run)' }) (expect 0) in $(if ($sl) { $sl.ms } else { '-' }) ms; E unchanged $($eSha0 -ceq $eSha1); hook-errors entries naming the append +$($err1 - $err0) (expect >= 1) -> $nbOk`n"
    # then, unlocked: form (i) -- exactly one new line, a valid subagent_stop naming agent_id and parent_session_id
    $before = Get-W7Feed -Root $S
    $s2 = if ($setOk) { Invoke-W7Hook -Hook $ssHook -Payload $stopPay -Root $S -Dispatch $null -VHome $H } else { $null }
    $new2 = @((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count)
    $sa = @(Get-W7Kind $new2 'subagent_stop')
    $i1 = ($sa.Count -eq 1) -and ([string]$sa[0].obj.payload.agent_id -ceq $aid) -and ([string]$sa[0].obj.payload.parent_session_id -ceq $sub) -and ([string]$sa[0].obj.payload.dispatch_id -ceq "session-$sub") -and -not (Test-W7Line $sa[0])
    $emitOk = ($p0.code -eq 0) -and ($starts.Count -eq 1) -and $s2 -and ($s2.code -eq 0) -and ($new2.Count -eq 1) -and $i1
    $d += "    the parent's first PostToolUse (the Agent call): session_start lines for it $($starts.Count) (expect 1); the subagent's SubagentStop (agent_id in the payload) exit $(if ($s2) { $s2.code } else { '(not run)' }): new lines $($new2.Count) (expect 1), kinds $(@($new2 | ForEach-Object { $_.obj.kind }) -join ', ') (expect subagent_stop), agent_id and parent_session_id the payload's: $i1 -> $emitOk`n"
    # form (ii): the same stop with no agent id and no agent transcript -- subagent_stop with the parent's id and an ordinal
    $pay2 = @{ session_id = $sub; hook_event_name = 'SubagentStop'; stop_hook_active = $false; transcript_path = '' }
    $before = Get-W7Feed -Root $S
    $s3 = if ($setOk) { Invoke-W7Hook -Hook $ssHook -Payload $pay2 -Root $S -Dispatch $null -VHome $H } else { $null }
    $new3 = @((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count)
    $i2 = ($new3.Count -eq 1) -and ($new3[0].obj.kind -ceq 'subagent_stop') -and ([string]$new3[0].obj.payload.parent_session_id -ceq $sub) -and ([int]$new3[0].obj.payload.subagent_ordinal -eq 2) -and -not (Get-W7Has $new3[0].obj.payload 'agent_id') -and -not (Test-W7Line $new3[0])
    $d += "    form (ii), a SubagentStop with no agent id: new lines $($new3.Count) (expect 1), kinds $(@($new3 | ForEach-Object { $_.obj.kind }) -join ', ') (expect subagent_stop), subagent_ordinal $(if ($new3.Count) { $new3[0].obj.payload.subagent_ordinal }) (expect 2: the session's second subagent stop) -> $i2`n"
    # the dispatch_finalized rule (A-2): the parent's Stop while a background task still runs is the end of a TURN -- no
    # session_stop, no dispatch_finalized; the parent's next Stop (no running background task) then says dispatch_finalized
    # for the seal. UI-2 S2 B-14 (register row 528): no Stop says session_stop -- SessionEnd does, once, at the session's end
    $before = Get-W7Feed -Root $S
    $st1 = Invoke-W7Hook -Hook 'evidence-stop-finalize.ps1' -Payload @{ session_id = $sub; hook_event_name = 'Stop'; stop_hook_active = $false; background_tasks = $bgRun } -Root $S -Dispatch "session-$sub" -VHome $H
    $new4 = @((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count | Where-Object { $_.obj -and @('session_stop', 'dispatch_finalized') -contains $_.obj.kind })
    $before = Get-W7Feed -Root $S
    $st2 = Invoke-W7Hook -Hook 'evidence-stop-finalize.ps1' -Payload @{ session_id = $sub; hook_event_name = 'Stop'; stop_hook_active = $false; background_tasks = @() } -Root $S -Dispatch "session-$sub" -VHome $H
    $new5 = @((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count | Where-Object { $_.obj -and @('session_stop', 'dispatch_finalized') -contains $_.obj.kind })
    $before = Get-W7Feed -Root $S
    $se21 = Invoke-W7Hook -Hook 'evidence-session-end.ps1' -Payload @{ session_id = $sub; hook_event_name = 'SessionEnd'; reason = 'other' } -Root $S -Dispatch "session-$sub" -VHome $H
    $new6 = @((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count | Where-Object { $_.obj -and @('session_stop', 'dispatch_finalized') -contains $_.obj.kind })
    $stopOk = ($st1.code -eq 0) -and ($new4.Count -eq 0) -and ($st2.code -eq 0) -and ($new5.Count -eq 1) -and ($new5[0].obj.kind -ceq 'dispatch_finalized') -and ([string]$new5[0].obj.payload.dispatch_id -ceq "session-$sub") -and -not (Test-W7Line $new5[0]) -and
              ($se21.code -eq 0) -and ($new6.Count -eq 1) -and ($new6[0].obj.kind -ceq 'session_stop') -and ([string]$new6[0].obj.payload.session_id -ceq $sub) -and -not (Test-W7Line $new6[0])
    $d += "    the parent's Stop with a background subagent running: exit $($st1.code), session_stop/dispatch_finalized lines $($new4.Count) (expect 0); its next Stop (no running task): exit $($st2.code), kinds $(@($new5 | ForEach-Object { $_.obj.kind }) -join ', ') (expect dispatch_finalized: a turn's end says no session_stop, B-14); SessionEnd: exit $($se21.code), kinds $(@($new6 | ForEach-Object { $_.obj.kind }) -join ', ') (expect session_stop) -> $stopOk`n"
    Check -Id 'U-21' -Title 'F-P2a as cured by UI-2 S1 A-2 and S2 B-14 (rows 500, 528; F-H15): SubagentStop is registered in the settings template a customer receives and the installed hook set; it appends ONE subagent_stop (agent_id and parent_session_id; else parent_session_id and subagent_ordinal), never a session_stop, and never blocks; the parent''s Stop with a running background task says nothing, its next Stop says dispatch_finalized, SessionEnd says session_stop' `
          -Ok ($regOk -and $setOk -and $nbOk -and $emitOk -and $i2 -and $stopOk) -Detail $d
} catch { Write-W7Threw 'U-21' $_ } }

# U-50 -- B-12 (UI-2 S2, decision 11): A SUBAGENT'S OWN CALLS, ATTRIBUTED. The harness stamps a subagent's hooks with the
# PARENT's session_id and gives its PostToolUse payload agent_id and agent_type (A-3, Claude Code 2.1.312). The hook half:
# the installed PostToolUse hook, driven in the smoke fixture with a subagent's payload, appends a tool_call carrying both
# (valid at schema 1.2), and with the parent's own payload carries neither; planted, a copy of the hook set with the agent_id
# line taken out appends the subagent's call without it. The API half (tests\lam\wp7-group-b.py u50): header.subagent_calls
# over :cured-agent: as derived from its lines, none over :cured:, none from a planted tools/ui. The browser half:
# ui\tests\u50.spec.ts, the subagent under its parent's row; its planted face must fail it.
$t50 = 'B-12 (decision 11): a subagent''s own tool_call lines carry agent_id and agent_type where the harness gives them, a parent''s carry neither; /api/missions/{id} header.subagent_calls and the Project screen attribute them to the subagent under its parent; the hook with its agent_id line removed fails it'
if (Want 'U-50') { try {
    $d = ''
    $par50 = 'w7u50-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $aid50 = 'a' + [guid]::NewGuid().ToString('N').Substring(0, 16)
    $readIn = @{ file_path = (Join-Path $S 'README.md') }
    $subPay = { param([string]$Tool) $p = New-W7ToolPayload -Session $par50 -Tool $Tool -ToolInput $readIn; $p['agent_id'] = $aid50; $p['agent_type'] = 'general-purpose'; $p }
    $read50 = { param([string]$HookDir, [hashtable]$Pay)
        $before = Get-W7Feed -Root $S
        $json = ($Pay | ConvertTo-Json -Compress -Depth 8)
        $r = Invoke-W7 -File (Join-Path $HookDir 'evidence-post-tool-use.ps1') -Env @{ CLAUDE_PROJECT_DIR = $S; MISSION_DISPATCH_ID = $null; VANGUARD_HOME = $H; LAM_DISPATCH = $null } -Stdin $json
        $tc = @(Get-W7Kind @((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count) 'tool_call')
        return [pscustomobject]@{ code = $r.code; tc = $tc } }
    $pp0 = & $read50 $hooksDir (New-W7ToolPayload -Session $par50 -Tool 'Agent' -ToolInput @{ description = 'w7'; prompt = 'w7'; subagent_type = 'general-purpose' })
    $ps1 = & $read50 $hooksDir (& $subPay 'Read')
    $parOk = ($pp0.code -eq 0) -and ($pp0.tc.Count -eq 1) -and -not (Get-W7Has $pp0.tc[0].obj.payload 'agent_id') -and -not (Get-W7Has $pp0.tc[0].obj.payload 'agent_type') -and -not (Test-W7Line $pp0.tc[0])
    $subOk = ($ps1.code -eq 0) -and ($ps1.tc.Count -eq 1) -and ([string]$ps1.tc[0].obj.payload.agent_id -ceq $aid50) -and ([string]$ps1.tc[0].obj.payload.agent_type -ceq 'general-purpose') -and
             ([string]$ps1.tc[0].obj.payload.session_id -ceq $par50) -and -not (Test-W7Line $ps1.tc[0])
    $d += "    the installed hook, the parent's own Agent call: exit $($pp0.code), tool_call lines $($pp0.tc.Count) (expect 1), agent_id present $(if ($pp0.tc.Count) { Get-W7Has $pp0.tc[0].obj.payload 'agent_id' }) (expect False) -> $parOk`n"
    $d += "    the subagent's Read (payload agent_id, agent_type; the parent's session_id): exit $($ps1.code), tool_call lines $($ps1.tc.Count) (expect 1), agent_id the payload's $(if ($ps1.tc.Count) { [string]$ps1.tc[0].obj.payload.agent_id -ceq $aid50 }), agent_type '$(if ($ps1.tc.Count) { $ps1.tc[0].obj.payload.agent_type })', session_id the parent's, valid at schema 1.2 -> $subOk`n"
    # planted: the hook set copied to the run's own folder at its own relative place (its library dot-sources A1's
    # library beside it, tools\framework\hooks\lib), the agent_id line taken out of its PostToolUse hook
    $plantRoot50 = Join-Path $T 'u50-plant'
    if (Test-Path -LiteralPath $plantRoot50) { Remove-Item -LiteralPath $plantRoot50 -Recurse -Force }
    $plant50 = Join-Path $plantRoot50 'tools\evidence-hooks-next\hooks'
    New-Item -ItemType Directory -Path (Split-Path -Parent $plant50), (Join-Path $plantRoot50 'tools\framework') -Force | Out-Null
    Copy-Item -LiteralPath $hooksDir -Destination $plant50 -Recurse
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools\framework\hooks') -Destination (Join-Path $plantRoot50 'tools\framework\hooks') -Recurse
    $hp50 = Join-Path $plant50 'evidence-post-tool-use.ps1'
    $src50 = [System.IO.File]::ReadAllText($hp50)
    $cut50 = [regex]::Replace($src50, "(?m)^\s*\`$evPayload\['agent_id'\] = \`$evAgentId\s*\r?\n", '')
    [System.IO.File]::WriteAllText($hp50, $cut50, (New-Object System.Text.UTF8Encoding($false)))
    $pl1 = & $read50 $plant50 (& $subPay 'Read')
    $plOk = ($cut50.Length -lt $src50.Length) -and ($pl1.code -eq 0) -and ($pl1.tc.Count -eq 1) -and -not (Get-W7Has $pl1.tc[0].obj.payload 'agent_id')
    $d += "    planted: a copy of the hook set with the agent_id line taken out ($(if ($cut50.Length -lt $src50.Length) { 'cut' } else { 'NOT cut' })): the subagent's Read appends a tool_call with agent_id $(if ($pl1.tc.Count) { Get-W7Has $pl1.tc[0].obj.payload 'agent_id' } else { '(no line)' }) (expect False: the member fails on it) -> $plOk`n"
    $ok50 = $parOk -and $subOk -and $plOk
    if ($pNoPy) { $d += "    the API and browser halves SKIPPED BY NAME: $pNoPy`n"; Check -Id 'U-50' -Title $t50 -Ok $false -Skipped:$ok50 -Detail $d }
    else {
        $a50 = Invoke-W7Group -Member 'U-50' -Extra @('u50', (Join-Path $pRoot 'g-u50')); $d += $a50.detail; $ok50 = $ok50 -and $a50.ok
        if ($pWhy) { $d += "    the browser half SKIPPED BY NAME: $pWhy`n"; Check -Id 'U-50' -Title $t50 -Ok $false -Skipped:$ok50 -Detail $d }
        else {
            $sp50 = Get-W7PSpec 50; $d += $sp50.detail; $ok50 = $ok50 -and $sp50.ok
            $pf50 = Invoke-W7Group -Member 'U-50' -Extra @('plant-face', 'u50', (Join-Path $pRoot 'pf-u50')); $d += $pf50.detail; $ok50 = $ok50 -and $pf50.ok
            Check -Id 'U-50' -Title $t50 -Ok $ok50 -Detail $d
        }
    }
} catch { Write-W7Threw 'U-50' $_ } }

# U-51 -- B-14 (UI-2 S2, register row 528; operator ruling 2026-11-08): THE SESSION'S END IS SessionEnd's. Claude Code fires
# Stop at every turn's end and SessionEnd once, at the session's end (2.1.312). The hook half, in the smoke fixture: the
# settings template a customer receives registers SessionEnd (matcher *, the next-gen evidence-session-end.ps1) and the
# installed hook set holds it; one session of two turns -- a call and a Stop, a call and a Stop -- says session_start once
# and NO session_stop at either Stop; SessionEnd then says ONE session_stop (valid at schema 1.2) and releases the session's
# start marker, so a call of the same session after it (a resumed session) says session_start again. Planted: a copy of
# the hook set whose Stop says session_stop again (UI-2 S1's Stop) says it at the first turn's end. The API half
# (tests\lam\wp7-group-b.py u51): the session reads running between its turns and stopped after SessionEnd's line.
$t51 = 'B-14 (row 528): Stop says no session_stop at a turn''s end; SessionEnd, registered in the settings template, says the one session_stop and a resumed session says session_start again; the API reads a two-turn session running between its turns; a Stop copy that says session_stop fails it'
if ((Want 'U-51') -and $u21Why) { Check -Id 'U-51' -Title $t51 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $u21Why" }
elseif (Want 'U-51') { try {
    $d = ''
    # the template a customer receives (the manifest row whose destination is .claude/settings.json, held to that row) and
    # the proposal byte-equal to it, as U-21 reads them
    $mf51 = @([System.IO.File]::ReadAllLines((Join-Path $repoRoot 'provenance\manifest.jsonl')) | Select-Object -Skip 1 | Where-Object { $_ } | ForEach-Object { $_ | ConvertFrom-Json } | Where-Object { [string]$_.destination -ceq '.claude/settings.json' })
    $tpl51 = if ($mf51.Count -eq 1) { Join-Path $repoRoot (([string]$mf51[0].path) -replace '/', '\') } else { '' }
    $tplOk51 = $tpl51 -and ((Get-W7Sha $tpl51) -ceq [string]$mf51[0].sha256) -and ((Get-W7Sha (Join-Path $repoRoot 'tools\evidence-hooks-next\claude-settings.proposed.json')) -ceq (Get-W7Sha $tpl51))
    $tj51 = if ($tplOk51) { [System.IO.File]::ReadAllText($tpl51) | ConvertFrom-Json } else { $null }
    $seHook = 'evidence-session-end.ps1'
    $reg51 = @(); if ($tj51 -and (Get-W7Has $tj51.hooks 'SessionEnd')) { foreach ($g in @($tj51.hooks.SessionEnd)) { foreach ($hk in @($g.hooks)) { if (([string]$g.matcher -ceq '*') -and ([string]$hk.type -ceq 'command') -and ([string]$hk.command).Contains('$CLAUDE_PROJECT_DIR/tools/evidence-hooks-next/hooks/' + $seHook)) { $reg51 += $hk } } } }
    $setOk51 = Test-Path -LiteralPath (Join-Path $hooksDir $seHook) -PathType Leaf
    $regOk51 = $tplOk51 -and ($reg51.Count -eq 1) -and $setOk51
    $d += "    the template (held to its manifest row, the proposal byte-equal): $tplOk51; SessionEnd registrations naming the next-gen ${seHook}: $($reg51.Count) (expect 1); the installed hook set holds it: $setOk51 -> $regOk51`n"
    # two turns, then the session's end, then a resumed call -- driven with a given hook set
    $drive51 = { param([string]$HookDir, [string]$Sess)
        $did = "session-$Sess"
        $hk = { param([string]$Name, [hashtable]$Pay) Invoke-W7 -File (Join-Path $HookDir $Name) -Env @{ CLAUDE_PROJECT_DIR = $S; MISSION_DISPATCH_ID = $null; VANGUARD_HOME = $H; LAM_DISPATCH = $null } -Stdin ($Pay | ConvertTo-Json -Compress -Depth 8) }
        $mine = { param($Lines) @($Lines | Where-Object { $_.obj -and ((([string]$_.obj.payload.session_id) -ceq $Sess) -or (([string]$_.obj.payload.dispatch_id) -ceq $did)) }) }
        $steps = @()
        foreach ($st in @(@('turn 1 call', 'evidence-post-tool-use.ps1', (New-W7ToolPayload -Session $Sess -Tool 'Read' -ToolInput @{ file_path = (Join-Path $S 'README.md') })),
                          @('turn 1 Stop', 'evidence-stop-finalize.ps1', @{ session_id = $Sess; hook_event_name = 'Stop'; stop_hook_active = $false; background_tasks = @() }),
                          @('turn 2 call', 'evidence-post-tool-use.ps1', (New-W7ToolPayload -Session $Sess -Tool 'Read' -ToolInput @{ file_path = (Join-Path $S 'README.md') })),
                          @('turn 2 Stop', 'evidence-stop-finalize.ps1', @{ session_id = $Sess; hook_event_name = 'Stop'; stop_hook_active = $false; background_tasks = @() }),
                          @('SessionEnd', $seHook, @{ session_id = $Sess; hook_event_name = 'SessionEnd'; reason = 'other' }),
                          @('a resumed call', 'evidence-post-tool-use.ps1', (New-W7ToolPayload -Session $Sess -Tool 'Read' -ToolInput @{ file_path = (Join-Path $S 'README.md') })))) {
            $before = Get-W7Feed -Root $S
            $r = & $hk $st[1] $st[2]
            $new = & $mine @((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count)
            $steps += [pscustomobject]@{ step = $st[0]; code = $r.code; kinds = @($new | ForEach-Object { [string]$_.obj.kind }); lines = $new }
        }
        return $steps }
    $kOf = { param($Steps, [string]$Step) @(($Steps | Where-Object { $_.step -ceq $Step }).kinds) }
    $s51 = 'w7u51-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $g51 = & $drive51 $hooksDir $s51
    foreach ($x in $g51) { $d += "    $($x.step): exit $($x.code), lines $(if ($x.kinds.Count) { $x.kinds -join ', ' } else { '(none)' })`n" }
    $stops51 = @((& $kOf $g51 'turn 1 Stop') + (& $kOf $g51 'turn 2 Stop') | Where-Object { $_ -ceq 'session_stop' }).Count
    $starts51 = @((& $kOf $g51 'turn 1 call') | Where-Object { $_ -ceq 'session_start' }).Count + @((& $kOf $g51 'turn 2 call') | Where-Object { $_ -ceq 'session_start' }).Count
    $endL = @(($g51 | Where-Object { $_.step -ceq 'SessionEnd' }).lines)
    $endOk = ($endL.Count -eq 1) -and ([string]$endL[0].obj.kind -ceq 'session_stop') -and ([string]$endL[0].obj.payload.session_id -ceq $s51) -and -not (Test-W7Line $endL[0])
    $resOk = (& $kOf $g51 'a resumed call')[0] -ceq 'session_start'
    $codesOk = @($g51 | Where-Object { $_.code -ne 0 }).Count -eq 0
    $hookOk51 = $codesOk -and ($stops51 -eq 0) -and ($starts51 -eq 1) -and $endOk -and $resOk
    $d += "    session_stop at the two turns' Stops: $stops51 (expect 0); session_start over the two turns: $starts51 (expect 1); SessionEnd: one valid session_stop of the session $endOk; the resumed call says session_start first $resOk -> $hookOk51`n"
    # planted: the hook set copied (with A1's beside it, which the Stop gate runs), its Stop saying session_stop again
    $plantRoot51 = Join-Path $T 'u51-plant'
    if (Test-Path -LiteralPath $plantRoot51) { Remove-Item -LiteralPath $plantRoot51 -Recurse -Force }
    $plant51 = Join-Path $plantRoot51 'tools\evidence-hooks-next\hooks'
    New-Item -ItemType Directory -Path (Split-Path -Parent $plant51), (Join-Path $plantRoot51 'tools\framework') -Force | Out-Null
    Copy-Item -LiteralPath $hooksDir -Destination $plant51 -Recurse
    Copy-Item -LiteralPath (Join-Path $repoRoot 'tools\framework\hooks') -Destination (Join-Path $plantRoot51 'tools\framework\hooks') -Recurse
    $sp51 = Join-Path $plant51 'evidence-stop-finalize.ps1'
    $ss51 = [System.IO.File]::ReadAllText($sp51)
    $anchor51 = '            $held = Test-MissionTelemetryMarker -Root $root -Name $pending'
    $put51 = '            $null = Write-MissionEvent -Root $root -Kind ''session_stop'' -SourcePath $sf.source -Hook ''Stop'' -SessionId $sessionId -DispatchId $did -Payload ([ordered]@{ session_id = $sessionId; dispatch_id = $did; manifest_state = $sf.manifest_state; entry_count = $sf.entry_count; evidence_state = $sf.evidence_state })' + "`n" + $anchor51
    $cut51 = $ss51.Replace($anchor51, $put51)
    [System.IO.File]::WriteAllText($sp51, $cut51, (New-Object System.Text.UTF8Encoding($false)))
    $p51 = & $drive51 $plant51 ('w7u51p-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    $pStops = @((& $kOf $p51 'turn 1 Stop') | Where-Object { $_ -ceq 'session_stop' }).Count
    $plOk51 = ($cut51 -ne $ss51) -and ($pStops -ge 1)
    $d += "    planted: a copy of the hook set whose Stop says session_stop again ($(if ($cut51 -ne $ss51) { 'put back' } else { 'NOT put back' })): session_stop at the first turn's Stop $pStops (expect >= 1: the member fails on it) -> $plOk51`n"
    $ok51 = $regOk51 -and $hookOk51 -and $plOk51
    if ($pNoPy) { $d += "    the API half SKIPPED BY NAME: $pNoPy`n"; Check -Id 'U-51' -Title $t51 -Ok $false -Skipped:$ok51 -Detail $d }
    else { $a51 = Invoke-W7Group -Member 'U-51' -Extra @('u51', (Join-Path $pRoot 'g-u51')); $d += $a51.detail; Check -Id 'U-51' -Title $t51 -Ok ($ok51 -and $a51.ok) -Detail $d }
} catch { Write-W7Threw 'U-51' $_ } }

# U-52 -- B-10's emitter (UI-2 S2, open decision 2, ruled; contract amendment S1-AM1 to A-8): install.ps1 -Verify appends
# ONE verify_result line, divergence_list as it prints each difference, to a REGISTERED project's feed, and writes nothing
# under the installed set or the lock. The subject is a real install: a fresh project made by mission init under its own
# home (a registered telemetry stream), and a synthetic expanded release (falsify.ps1's form: this checkout's install.ps1,
# VERSION, a RELEASE, a manifest of three installer-owned rows, and this release's feed writer beside it) installed into it
# with -SkipPythonSet. -Verify clean: exit 0, one PASS line, 0 listed. One file changed and one removed: exit 3, two printed,
# one FAIL line listing exactly those two (CHANGED, MISSING) with their digests; the lock and the unchanged file byte-equal
# before and after; the API's verify card over that feed reads 2. The same install unregistered: -Verify writes no feed at
# all. Planted: a copy of install.ps1 that lists no MISSING difference reads 1, not 2.
$t52 = 'B-10''s emitter (S1-AM1): install.ps1 -Verify appends one verify_result with divergence_list to a registered project''s feed and nothing under the installed set or the lock; one file changed and one removed list CHANGED and MISSING and read 2 on the line and on the verify card; an unregistered project gets no line'
$u52Why = if (-not (Test-Path -LiteralPath (Join-Path $repoRoot 'mission.ps1') -PathType Leaf)) { 'mission.ps1 is not in this checkout (an installed framework), and the member makes its registered project with mission init' } else { $null }
if ((Want 'U-52') -and $u52Why) { Check -Id 'U-52' -Title $t52 -Ok $false -Skipped -Detail "    SKIPPED BY NAME: $u52Why" }
elseif (Want 'U-52') { try {
    $d = ''
    $nb52 = New-Object System.Text.UTF8Encoding($false)
    $ver52 = ([System.IO.File]::ReadAllText((Join-Path $repoRoot 'VERSION'))).Trim()
    $mkRel52 = { param([string]$Dir, [string]$Installer)
        New-Item -ItemType Directory -Path (Join-Path $Dir 'provenance') -Force | Out-Null
        Copy-Item -LiteralPath $Installer -Destination (Join-Path $Dir 'install.ps1')
        [System.IO.File]::WriteAllText((Join-Path $Dir 'VERSION'), "$ver52`n", $nb52)
        # this release's feed writer beside install.ps1, at its own relative place (its library dot-sources A1's)
        foreach ($sub in @('tools\evidence-hooks-next\hooks\lib', 'tools\framework\hooks\lib')) { New-Item -ItemType Directory -Path (Join-Path $Dir (Split-Path -Parent $sub)) -Force | Out-Null; Copy-Item -LiteralPath (Join-Path $repoRoot $sub) -Destination (Join-Path $Dir $sub) -Recurse }
        $man = @('{"manifest":"provenance","note":"a synthetic release source built by WP-7 U-52"}')
        foreach ($n in @('a', 'b', 'c')) {
            $rel = "w7u52/file-$n.txt"; $b = [System.Text.Encoding]::UTF8.GetBytes("WP-7 U-52 synthetic installer-owned file $n`n")
            $fp = Join-Path $Dir ($rel -replace '/', '\'); New-Item -ItemType Directory -Path (Split-Path -Parent $fp) -Force | Out-Null; [System.IO.File]::WriteAllBytes($fp, $b)
            $man += ('{"source":"host","path":"' + $rel + '","class":"MOVE","sha256":"' + (Get-W7Sha $fp) + '","bytes":' + $b.Length + ',"destination":"' + $rel + '"}')
        }
        $mp = Join-Path $Dir 'provenance\manifest.jsonl'
        [System.IO.File]::WriteAllText($mp, (($man -join "`n") + "`n"), $nb52)
        [System.IO.File]::WriteAllText((Join-Path $Dir 'RELEASE'), "name: vanguard-collective`nversion: $ver52`nframework_repo_tip: $('0' * 40)`nmanifest_sha256: $(Get-W7Sha $mp)`n", $nb52) }
    $rel52 = Join-Path $T 'u52-release'; & $mkRel52 $rel52 (Join-Path $repoRoot 'install.ps1')
    # the registered project: mission init under its own home
    $p52 = Join-Path $T 'u52-project'; $h52 = Join-Path $T 'u52-home'
    New-Item -ItemType Directory -Path $p52 -Force | Out-Null
    $mi52 = Invoke-W7 -File (Join-Path $repoRoot 'mission.ps1') -Argv @('init', '-Target', $p52) -Env @{ VANGUARD_HOME = $h52 }
    $in52 = Invoke-W7 -File (Join-Path $rel52 'install.ps1') -Argv @('-Target', $p52, '-SkipPythonSet') -Env @{ VANGUARD_HOME = $h52 }
    $ep52 = Get-W7FeedPath -Root $p52
    $setOk52 = ($mi52.code -eq 0) -and ($in52.code -eq 0) -and (Test-Path -LiteralPath (Join-Path $p52 'framework.lock') -PathType Leaf) -and (Test-Path -LiteralPath $ep52 -PathType Leaf)
    $d += "    the registered project: mission init exit $($mi52.code); the synthetic release (3 installer-owned files) installed with -SkipPythonSet exit $($in52.code)$(if ($in52.code -ne 0) { ' -- ' + ((@($in52.out) | Select-Object -Last 3) -join ' | ') }); framework.lock and the feed present -> $setOk52`n"
    $ver52r = { param([string]$Installer, [string]$Proj, [string]$VH)
        $before = Get-W7Feed -Root $Proj
        $r = Invoke-W7 -File $Installer -Argv @('-Target', $Proj, '-Verify') -Env @{ VANGUARD_HOME = $VH }
        $new = @(Get-W7Kind @((Get-W7Feed -Root $Proj) | Select-Object -Skip $before.Count) 'verify_result')
        $printed = @(@($r.out) | Where-Object { $_ -match '^install\.ps1:   (CHANGED|MISSING|REFUSED) ' }).Count
        return [pscustomobject]@{ code = $r.code; new = $new; printed = $printed; out = @($r.out) } }
    $v0 = & $ver52r (Join-Path $rel52 'install.ps1') $p52 $h52
    $cleanOk = ($v0.code -eq 0) -and ($v0.new.Count -eq 1) -and ([string]$v0.new[0].obj.payload.verdict -ceq 'PASS') -and ([int]$v0.new[0].obj.payload.divergences -eq 0) -and (@($v0.new[0].obj.payload.divergence_list).Count -eq 0) -and -not (Test-W7Line $v0.new[0])
    $d += "    -Verify over the clean install: exit $($v0.code) (expect 0); verify_result lines appended $($v0.new.Count) (expect 1), verdict $(if ($v0.new.Count) { $v0.new[0].obj.payload.verdict }), divergences $(if ($v0.new.Count) { $v0.new[0].obj.payload.divergences }), listed $(if ($v0.new.Count) { @($v0.new[0].obj.payload.divergence_list).Count }) (expect PASS, 0, 0) -> $cleanOk`n"
    # one file changed, one removed; the lock and the third file read before and after
    $fA = Join-Path $p52 'w7u52\file-a.txt'; $fB = Join-Path $p52 'w7u52\file-b.txt'; $fC = Join-Path $p52 'w7u52\file-c.txt'
    $lockA = Get-W7Sha (Join-Path $p52 'framework.lock'); $cA = Get-W7Sha $fC; $aBefore = Get-W7Sha $fA; $bBefore = Get-W7Sha $fB
    [System.IO.File]::AppendAllText($fA, "a local edit`n"); Remove-Item -LiteralPath $fB -Force
    $aNow = Get-W7Sha $fA
    $v1 = & $ver52r (Join-Path $rel52 'install.ps1') $p52 $h52
    $lst = if ($v1.new.Count) { @($v1.new[0].obj.payload.divergence_list) } else { @() }
    $byPath = @{}; foreach ($x in $lst) { $byPath[[string]$x.path] = $x }
    $listOk = ($lst.Count -eq 2) -and $byPath.ContainsKey('w7u52/file-a.txt') -and $byPath.ContainsKey('w7u52/file-b.txt') -and
              ([string]$byPath['w7u52/file-a.txt'].kind -ceq 'CHANGED') -and ([string]$byPath['w7u52/file-a.txt'].lock_sha256 -ceq $aBefore) -and ([string]$byPath['w7u52/file-a.txt'].now_sha256 -ceq $aNow) -and
              ([string]$byPath['w7u52/file-b.txt'].kind -ceq 'MISSING') -and ([string]$byPath['w7u52/file-b.txt'].lock_sha256 -ceq $bBefore) -and ($null -eq $byPath['w7u52/file-b.txt'].now_sha256)
    $untouched = ((Get-W7Sha (Join-Path $p52 'framework.lock')) -ceq $lockA) -and ((Get-W7Sha $fC) -ceq $cA) -and -not (Test-Path -LiteralPath $fB)
    $divOk = ($v1.code -eq 3) -and ($v1.printed -eq 2) -and ($v1.new.Count -eq 1) -and ([string]$v1.new[0].obj.payload.verdict -ceq 'FAIL') -and ([int]$v1.new[0].obj.payload.divergences -eq 2) -and $listOk -and -not (Test-W7Line $v1.new[0])
    $d += "    one file changed, one removed: -Verify exit $($v1.code) (expect 3), differences printed $($v1.printed) (expect 2); the new verify_result: divergences $(if ($v1.new.Count) { $v1.new[0].obj.payload.divergences }), listed $(@($lst | ForEach-Object { "$($_.kind) $($_.path)" }) -join '; ') (expect CHANGED file-a with its lock and now digests, MISSING file-b with now null) -> $divOk`n"
    $d += "    nothing written under the installed set or the lock: framework.lock and file-c byte-equal before and after, file-b still absent -> $untouched`n"
    # the API's verify card over that feed
    if ($pNoPy) { $a52 = [pscustomobject]@{ ok = $true; detail = "    the API half SKIPPED BY NAME: $pNoPy`n" } }
    else { $a52 = Invoke-W7Group -Member 'U-52' -Extra @('u52', (Join-Path $pRoot 'g-u52'), $ep52) }
    $d += $a52.detail
    # unregistered: the same release installed into a plain folder, no home row and no telemetry folder
    $q52 = Join-Path $T 'u52-plain'; $qh52 = Join-Path $T 'u52-plain-home'
    New-Item -ItemType Directory -Path $q52 -Force | Out-Null
    $iq = Invoke-W7 -File (Join-Path $rel52 'install.ps1') -Argv @('-Target', $q52, '-SkipPythonSet') -Env @{ VANGUARD_HOME = $qh52 }
    $vq = Invoke-W7 -File (Join-Path $rel52 'install.ps1') -Argv @('-Target', $q52, '-Verify') -Env @{ VANGUARD_HOME = $qh52 }
    $plainOk = ($iq.code -eq 0) -and ($vq.code -eq 0) -and -not (Test-Path -LiteralPath (Join-Path $q52 '.mission-runtime')) -and (@($vq.out | Where-Object { $_ -match 'not a registered telemetry stream; no feed line' }).Count -eq 1)
    $d += "    unregistered: install exit $($iq.code), -Verify exit $($vq.code); .mission-runtime absent after it, and it says no feed line was written -> $plainOk`n"
    # planted: a copy of install.ps1 that does not list a MISSING difference
    $relP = Join-Path $T 'u52-release-plant'
    $instSrc = [System.IO.File]::ReadAllText((Join-Path $repoRoot 'install.ps1'))
    $instCut = $instSrc.Replace("Say `"  MISSING  `$p`"; & `$addDiv `$p 'MISSING' `$e.sha256 `$null `$null; continue", "Say `"  MISSING  `$p`"; continue")
    $instP = Join-Path $T 'u52-install-plant.ps1'; [System.IO.File]::WriteAllText($instP, $instCut, $nb52)
    & $mkRel52 $relP $instP
    $vp = & $ver52r (Join-Path $relP 'install.ps1') $p52 $h52
    $pl52 = ($instCut -ne $instSrc) -and ($vp.new.Count -eq 1) -and (@($vp.new[0].obj.payload.divergence_list).Count -eq 1)
    $d += "    planted: a copy of install.ps1 that lists no MISSING difference ($(if ($instCut -ne $instSrc) { 'cut' } else { 'NOT cut' })): the line lists $(if ($vp.new.Count) { @($vp.new[0].obj.payload.divergence_list).Count } else { '(no line)' }) (expect 1, not 2: the member fails on it) -> $pl52`n"
    Check -Id 'U-52' -Title $t52 -Ok ($setOk52 -and $cleanOk -and $divOk -and $untouched -and $a52.ok -and $plainOk -and $pl52) -Detail $d
} catch { Write-W7Threw 'U-52' $_ } }

# U-25 -- F-P5a (register row 502, W-6): the mission name, carried snapshot -> API -> card and breadcrumb. The snapshot
# carries mission_name from the mission's own record (.mission/mission.yaml's name, which mission init writes); the API
# returns it on the fleet and the project endpoints; the card and the breadcrumb render it -- exactly, a scrubbed token
# included -- and fall back to the GUID only when no snapshot carries a name.
if (Want 'U-25') { try {
    $t25 = 'F-P5a (row 502): mission_name from the mission''s own record (what mission init writes) in the snapshot, on /api/missions and /api/missions/{id}, on the card and the breadcrumb, exactly; the GUID only when no snapshot carries one'
    $d = ''
    # the writer: mission init's record and its first snapshot (f\, a fresh init checkout)
    $fRec = [System.IO.File]::ReadAllText((Join-Path $F '.mission\mission.yaml'))
    $fName = [regex]::Match($fRec, "(?m)^name:[ \t]*'?([^'\r\n]*)'?[ \t]*\r?$")
    $fSnap = @(Get-W7Kind (Get-W7Feed -Root $F) 'mission_snapshot') | Select-Object -Last 1
    $initOk = $fName.Success -and ($fName.Groups[1].Value -ceq (Split-Path -Leaf $F)) -and $fSnap -and ($fSnap.obj.payload.mission_name -ceq $fName.Groups[1].Value)
    $d += "    mission init's record (f\): name '$(if ($fName.Success) { $fName.Groups[1].Value } else { '(none)' })' (expect the target folder's name, '$(Split-Path -Leaf $F)'); its snapshot's mission_name '$(if ($fSnap) { $fSnap.obj.payload.mission_name } else { '(no snapshot)' })' -> $initOk`n"
    # a record whose name changes: the next snapshot carries the new name (it is part of the derived state)
    $mf25 = Join-Path $S '.mission\mission.yaml'
    $orig25 = [System.IO.File]::ReadAllText($mf25)
    $null = Invoke-W7LedgerAppend -Tag 'u25a'
    Write-W7File $mf25 ($orig25 -replace '(?m)^id: smoke\r?\n', "id: smoke`nname: 'Smoke [HARD-1] #2 name'  # F-H13: a '#' in the quoted name, then a comment`n")
    $null = Invoke-W7Git $S @('add', '--', '.mission/mission.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: a mission name')
    $before = Get-W7Feed -Root $S
    $null = Invoke-W7LedgerAppend -Tag 'u25b'
    $ns = @(Get-W7Kind ((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count) 'mission_snapshot')
    $renOk = ($ns.Count -eq 1) -and ($ns[0].obj.payload.mission_name -ceq 'Smoke [HARD-1] #2 name') -and -not (Test-W7Line $ns[0])
    $d += "    a name written into the smoke record: $($ns.Count) new snapshot(s) (expect 1), mission_name '$(if ($ns.Count) { $ns[0].obj.payload.mission_name })' (expect 'Smoke [HARD-1] #2 name', the '#' kept, the trailing comment not) -> $renOk`n"
    # F-H13 (RELEASE-4 S2; S1 F5): the record's scalar reader itself, over the forms a '#' can take
    $yq = @(
        @("name: 'Project #2'", 'Project #2'), @('name: "Project #2"', 'Project #2'), @('name: Project#2', 'Project#2'),
        @('name: Project # a comment', 'Project'), @("name: 'It''s #3'  # c", "It's #3"), @('name: # only a comment', $null), @("name: 'Smoke'", 'Smoke')
    )
    $yqBad = @()
    foreach ($q in $yq) {
        $got = $null
        try { $got = & { param($Tm, $Tx) . $Tm; Get-MissionTelemetryYamlScalar -Text $Tx -Key 'name' } (Join-Path $S 'tools\lam\mission-telemetry.ps1') ($q[0] + "`n") } catch { $got = '(threw)' }
        if (-not (($null -eq $q[1] -and $null -eq $got) -or ($null -ne $q[1] -and $got -ceq $q[1]))) { $yqBad += ("{0} -> '{1}' (expect '{2}')" -f $q[0], $got, $q[1]) }
    }
    $renOk = $renOk -and ($yqBad.Count -eq 0)
    $d += "    Get-MissionTelemetryYamlScalar over $($yq.Count) forms of a name with '#': wrong $($yqBad.Count)$(if ($yqBad.Count) { ' -- ' + ($yqBad -join '; ') })`n"
    Write-W7File $mf25 $orig25
    $null = Invoke-W7Git $S @('add', '--', '.mission/mission.yaml'); $null = Invoke-W7Git $S @('commit', '-q', '-m', 'w7 fixture: the name taken out again')
    # a record with no name (a mission made before init wrote one -- the smoke record has none): the snapshot carries the name
    # init would have written, the checkout's own folder name; a linked worktree's is the primary checkout's
    $before = Get-W7Feed -Root $S
    $null = Invoke-W7LedgerAppend -Tag 'u25c'
    $nf = @(Get-W7Kind ((Get-W7Feed -Root $S) | Select-Object -Skip $before.Count) 'mission_snapshot')
    $W25 = Join-Path $T 'w25'   # a linked worktree of s\ of this member's own, under a folder name of its own
    $null = Invoke-W7Git $S @('worktree', 'add', '-q', '--detach', $W25)
    $wName = '(no worktree)'
    if (Test-Path -LiteralPath (Join-Path $W25 '.git') -PathType Leaf) {
        try { $wName = & { param($Tm, $R) . $Tm; Get-MissionCheckoutName -Root $R } (Join-Path $S 'tools\lam\mission-telemetry.ps1') $W25 } catch { $wName = '(threw: ' + $_.Exception.Message + ')' }
    }
    $null = Invoke-W7Git $S @('worktree', 'remove', '--force', $W25)
    $fbOk = ($nf.Count -eq 1) -and ($nf[0].obj.payload.mission_name -ceq (Split-Path -Leaf $S)) -and ($wName -ceq (Split-Path -Leaf $S))
    $d += "    the name taken out of the smoke record again: $($nf.Count) new snapshot(s) (expect 1), mission_name '$(if ($nf.Count) { $nf[0].obj.payload.mission_name })' (expect the checkout's folder name '$(Split-Path -Leaf $S)'); a linked worktree of it (w25\) is named '$wName' (expect the primary's) -> $fbOk`n"
    $renOk = $renOk -and $fbOk
    # the API over the real-feed home: named (the latest snapshot re-issued as the cured writer writes it) and as cut
    $an = Invoke-W7Reader @('api', (Join-Path $pRoot 'u25a'), '--mission-name', '[HARD-2] mission')
    $ac = Invoke-W7Reader @('api', (Join-Path $pRoot 'u25b'))
    $cardOf = { param($r) if ($r.obj) { @($r.obj.missions.missions | Where-Object { $_.mission_id -ceq $r.obj.mission_id })[0] } else { $null } }
    $cn = & $cardOf $an; $cc = & $cardOf $ac
    $apiOk = $cn -and ($cn.mission_name -ceq '[HARD-2] mission') -and ($an.obj.mission.mission_name -ceq '[HARD-2] mission') -and
             $cc -and ($null -eq $cc.mission_name) -and ($null -eq $ac.obj.mission.mission_name) -and (Get-W7Has $cc 'mission_name')
    $d += "    API, named: card '$(if ($cn) { $cn.mission_name })', project '$(if ($an.obj) { $an.obj.mission.mission_name })'; as cut (no snapshot carries a name): card $(if ($cc -and (Get-W7Has $cc 'mission_name')) { if ($null -eq $cc.mission_name) { 'null' } else { "'" + $cc.mission_name + "'" } } else { '(no field)' }) -> $apiOk`n"
    if ($pWhy) { $d += "    the browser half SKIPPED BY NAME: $pWhy`n"; $spOk = $false; $skip25 = $true } else { $sp = Get-W7PSpec 25; $d += $sp.detail; $spOk = $sp.ok; $skip25 = $false }
    if ($skip25) { Check -Id 'U-25' -Title $t25 -Ok $false -Skipped -Detail $d }
    else { Check -Id 'U-25' -Title $t25 -Ok ($initOk -and $renOk -and $apiOk -and $spOk) -Detail $d }
} catch { Write-W7Threw 'U-25' $_ } }
} catch { Write-W7TopThrew 'region 4 of 4, the U members' $_ }

if (-not $KeepFixture) {
    try { $null = Invoke-W7Git $S @('worktree', 'remove', '--force', $W) } catch { }
    try { Remove-Item -LiteralPath $T -Recurse -Force -ErrorAction Stop } catch { Write-Host "  (the fixture root could not be removed: $($_.Exception.Message))" }
} else { Write-Host ""; Write-Host "fixture kept at $T" }
if ($script:pRootToRemove) { Remove-Item -LiteralPath $script:pRootToRemove -Recurse -Force -ErrorAction SilentlyContinue }

Write-W7Close
exit $failures
