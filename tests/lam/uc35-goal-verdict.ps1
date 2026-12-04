#Requires -Version 5.1
<#
  UI-3 amendment 3 (1.3.3, seat "U-3 framework 1b"), group V -- THE EVALUATOR'S HALF: UC-34 (after each evaluation, hook or
  hand, exactly one goal_verdict line through the feed's one writer, its source the verdict file, following the verify_result
  line it read, carrying the reading and the identity of that run) and UC-35 (the append cannot change an evaluation: with the
  feed present, absent, and present but not writable, the verdict, the exit code, the printed lines and the verdict file --
  its own timestamps aside -- are identical, to each other and to v1.3.2's evaluator; the verdict file is complete on disk
  before the append begins; the time of an evaluation with and without the append is measured).

  A sandbox under %TEMP%: a mission root registered as a telemetry stream in a Vanguard home of its own (VANGUARD_HOME, host-id,
  projects.yaml), a goal with one verify_pass_or_dib detector pointed (`path`) at a stub verify that writes its report and its
  verify_result line through the real writer (tools/lam/mission-telemetry.ps1 -> Write-MissionEvent) and prints a report the
  evaluator admits as PASS-DIB. The real evaluator (tools/lam/mission-goal-check.ps1) runs in Windows PowerShell 5.1 as the
  Stop hook runs it. "Without the append" is v1.3.2's evaluator, a clean extract of the tag (git archive), over the same sandbox.

  powershell -NoProfile -ExecutionPolicy Bypass -File tests\lam\uc35-goal-verdict.ps1 [-Runs 5] [-KeepSandbox]
  RELEASE-6 (1.3.4), row 620 -- UC-34a: the goal_verdict boundary keeps a web address whole, both scrub sites run in-process
  with the account name and the home folder pinned inside the unit.

  UC-34b (R6-8b): a user name, password or token before the host of an address is written <credential>, in the boundary
  and in the two forms a snapshot reason takes.

  UC-34c (R6-8c): that part runs to the LAST @ before the host; each case compared whole in all three forms.

  UC-34d (R6-8c, validator round 1): a part holding a drive or UNC start is cut by the path scrubber as on v1.3.3.

  Prints one [PASS]/[FAIL] line per check (UC-34, UC-34a, UC-34b, UC-34c, UC-34d, UC-35) and EXIT: <failures>; exits with the failure count.
#>
param([int]$Runs = 5, [switch]$KeepSandbox)
$ErrorActionPreference = 'Stop'

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$ps51 = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$evalNew = Join-Path $repo 'tools\lam\mission-goal-check.ps1'
$T = Join-Path ([System.IO.Path]::GetTempPath()) ('uc35-' + [guid]::NewGuid().ToString('n').Substring(0, 8))
$M = Join-Path $T 'mission'
$VH = Join-Path $T 'vhome'
$stub = Join-Path $T 'stub\verify.ps1'
$goal = 'G-UC35'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$failures = 0

function Write-Utf8 { param([string]$Path, [string]$Text)
    $d = Split-Path -Parent $Path; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Text, $utf8)
}
function Get-Sha { param([string]$Path) (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant() }
function Check { param([string]$Id, [string]$Title, [bool]$Ok, [string[]]$Detail)
    Write-Host ''
    Write-Host ("[{0}] {1} -- {2}" -f $(if ($Ok) { 'PASS' } else { 'FAIL' }), $Id, $Title)
    foreach ($l in @($Detail)) { Write-Host "    $l" }
    if (-not $Ok) { $script:failures++ }
}
function Get-FeedLines {
    $p = Join-Path $M '.mission-runtime\telemetry\events.jsonl'
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { return @() }
    $out = @()
    foreach ($ln in [System.IO.File]::ReadAllLines($p)) { if ($ln.Trim()) { $out += ,([pscustomobject]@{ text = $ln; obj = ($ln | ConvertFrom-Json) }) } }
    return $out
}
function Invoke-Eval { param([string]$Evaluator, [string]$GoalId, [switch]$Hook, [string]$Dispatch = '', [string]$GoalFile = '')
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $ps51
    $a = "-NoProfile -ExecutionPolicy Bypass -File `"$Evaluator`" -Goal $GoalId -MissionRoot `"$M`""
    if ($GoalFile) { $a += " -GoalFile `"$GoalFile`"" }
    if ($Hook) { $a += ' -AsStopHook' }
    $psi.Arguments = $a
    $psi.WorkingDirectory = $M
    $psi.UseShellExecute = $false
    $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $psi.EnvironmentVariables['VANGUARD_HOME'] = $VH
    $psi.EnvironmentVariables['UC35_REPO'] = $repo
    if ($Dispatch) { $psi.EnvironmentVariables['LAM_DISPATCH'] = $Dispatch } elseif ($psi.EnvironmentVariables.ContainsKey('LAM_DISPATCH')) { $psi.EnvironmentVariables.Remove('LAM_DISPATCH') }
    if ($psi.EnvironmentVariables.ContainsKey('MISSION_DISPATCH_ID')) { $psi.EnvironmentVariables.Remove('MISSION_DISPATCH_ID') }
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $p = [System.Diagnostics.Process]::Start($psi)
    $p.StandardInput.Write('{"hook_event_name":"Stop","stop_hook_active":false}'); $p.StandardInput.Close()
    $outTask = $p.StandardOutput.ReadToEndAsync(); $errTask = $p.StandardError.ReadToEndAsync()
    $p.WaitForExit(); $sw.Stop()
    $vp = Join-Path $M ".mission\goals\$GoalId.verdict.yaml"
    $vb = if (Test-Path -LiteralPath $vp) { [System.IO.File]::ReadAllText($vp) } else { '' }
    return [pscustomobject]@{ code = $p.ExitCode; out = $outTask.Result; err = $errTask.Result; ms = $sw.ElapsedMilliseconds
                              verdictText = $vb; verdictSha = $(if ($vb) { Get-Sha $vp } else { '' }); verdictPath = $vp }
}
# "its own timestamps aside": the verdict file's evaluated_at line; printed text: any ISO-8601 UTC stamp, and the folder the
# evaluator ran from (the extract's or this tree's -- the same file names under both)
function Format-Comparable { param([string]$Text, [string]$EvalDir)
    $t = $Text -replace '(?m)^evaluated_at: .*\r?\n', ''
    $t = $t -replace '\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d+)?Z', '<ts>'
    if ($EvalDir) { $t = $t.Replace($EvalDir, '<tools-lam>') }
    return $t
}
function Get-Verdict { param([string]$Text) $m = [regex]::Match($Text, '(?m)^verdict: (\S+)'); if ($m.Success) { $m.Groups[1].Value } else { '' } }

try {
    # ---- the sandbox ------------------------------------------------------------------------------------------------------
    $hostId = [guid]::NewGuid().ToString()
    Write-Utf8 (Join-Path $VH 'host-id') $hostId
    Write-Utf8 (Join-Path $VH 'projects.yaml') ("- host_id: $hostId`n  checkout_path: '" + ($M -replace "'", "''") + "'`n  mission_id: 'uc35-mission'`n  registered_at: '2026-11-19T00:00:00.000Z'`n  framework_version: '1.3.2'`n")
    Write-Utf8 (Join-Path $M '.mission\mission.yaml') "id: uc35-mission`nstate: executing`n"
    Write-Utf8 (Join-Path $M '.mission\dispatches\D-UC35.anchors.yaml') "dispatch: D-UC35`n"
    New-Item -ItemType Directory -Force -Path (Join-Path $M '.mission-runtime\telemetry') | Out-Null
    Write-Utf8 (Join-Path $M ".mission\goals\$goal.yaml") ("id: $goal`ndescription: `"uc35 member goal: one detector, the verify`"`ndetectors:`n  - type: verify_pass_or_dib`n    path: $stub`n    against: .mission/dispatches/D-UC35.anchors.yaml`n")
    # the stub verify: its report under .mission/evidence/<verify_id>/, its verify_result line through the real writer, then the
    # report printed (verify_id, write_evidence_root, the three suite subjects ABSENT at the increment boundary), exit 1
    Write-Utf8 $stub @'
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$against = ''; for ($i = 0; $i -lt $args.Count; $i++) { if ($args[$i] -eq '--against') { $against = [string]$args[$i + 1] } }
$id = 'verify-' + ([guid]::NewGuid().ToString('n').Substring(0, 12))
$ev = Join-Path $root '.mission\evidence'
$subj = @('suite.passed', 'suite.failed', 'suite.skipped')
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("verify_version: '1'")
[void]$sb.AppendLine("verify_id: $id")
[void]$sb.AppendLine("against:")
[void]$sb.AppendLine("  path: $against")
[void]$sb.AppendLine("arms:")
foreach ($s in $subj) {
    [void]$sb.AppendLine("  - arm: ANCHOR")
    [void]$sb.AppendLine("    subject: $s")
    [void]$sb.AppendLine("    outcome: ABSENT")
    [void]$sb.AppendLine("    residual: 'Suite EXECUTION is not implemented in this increment (uc35 stub)'")
    [void]$sb.AppendLine("    write_evidence_root: '" + ($ev -replace "'", "''") + "'")
}
[void]$sb.AppendLine("gate: REFUSE")
[void]$sb.AppendLine("refused_by:")
foreach ($s in $subj) { [void]$sb.AppendLine("  - ANCHOR/$s") }
$text = $sb.ToString()
$rp = Join-Path (Join-Path $ev $id) 'verify-report.yaml'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $rp) | Out-Null
[System.IO.File]::WriteAllText($rp, $text, (New-Object System.Text.UTF8Encoding($false)))
. (Join-Path $env:UC35_REPO 'tools\lam\mission-telemetry.ps1')
Invoke-MissionTelemetry -Root $root -Verb 'mission-verify' -Events @(
    @{ Kind = 'verify_result'; SourcePath = $rp; Payload = [ordered]@{ verdict = 'REFUSE'; arms_run = @('ANCHOR'); against = $against; divergences = 3
                                                                      refused_by = @($subj | ForEach-Object { "ANCHOR/$_" }) } })
Write-Output $text
exit 1
'@
    # v1.3.2's evaluator: a clean extract of the tag's tools/lam
    $x = Join-Path $T 'v132'
    New-Item -ItemType Directory -Force -Path $x | Out-Null
    $tar = Join-Path $T 'v132.tar'
    & git -C $repo archive --format=tar -o $tar v1.3.2 tools/lam
    if ($LASTEXITCODE -ne 0) { throw 'git archive v1.3.2 failed' }
    & tar -xf $tar -C $x
    if ($LASTEXITCODE -ne 0) { throw 'tar -xf failed' }
    $evalOld = Join-Path $x 'tools\lam\mission-goal-check.ps1'
    $dirNew = Split-Path -Parent $evalNew; $dirOld = Split-Path -Parent $evalOld
    $feedPath = Join-Path $M '.mission-runtime\telemetry\events.jsonl'
    $telDir = Join-Path $M '.mission-runtime\telemetry'

    # ---- UC-34: the line, by hook and by hand ------------------------------------------------------------------------------
    $d34 = @(); $ok34 = $true
    foreach ($mode in @('hook', 'hand')) {
        $before = @(Get-FeedLines)
        $r = Invoke-Eval -Evaluator $evalNew -GoalId $goal -Hook:($mode -eq 'hook')
        $new = @(Get-FeedLines | Select-Object -Skip $before.Count)
        $gv = @($new | Where-Object { $_.obj.kind -eq 'goal_verdict' }); $vr = @($new | Where-Object { $_.obj.kind -eq 'verify_result' })
        $one = ($gv.Count -eq 1) -and ($vr.Count -eq 1)
        $d34 += "$mode : exit $($r.code), verdict $(Get-Verdict $r.verdictText); new lines: $(@($new | ForEach-Object { $_.obj.kind + '#' + $_.obj.seq }) -join ', ') (expect verify_result then exactly one goal_verdict)"
        if (-not $one) { $ok34 = $false; continue }
        $g = $gv[0].obj; $v = $vr[0].obj; $p = $g.payload
        $order = ([int64]$g.seq -gt [int64]$v.seq) -and ([string]$g.ts -ge [string]$v.ts)
        $src = ($g.source_path -ceq ".mission/goals/$goal.verdict.yaml") -and ($g.sha256 -ceq $r.verdictSha)
        $vt = $r.verdictText
        $hdr = ($p.goal -ceq $goal) -and ($p.verdict -ceq (Get-Verdict $vt)) -and
               ($p.evaluated_at -ceq [regex]::Match($vt, '(?m)^evaluated_at: (\S+)').Groups[1].Value) -and ($p.hook_or_hand -ceq $mode) -and
               ($g.schema_version -ceq '1.2')
        $rd = @($p.verify_readings)
        $detAdm = [regex]::Match($vt, "admitted: ((?:\S+, )*\S+)").Groups[1].Value -split ', '
        $read = ($rd.Count -eq 1) -and ($rd[0].word -ceq 'PASS-DIB') -and ($rd[0].ok -eq $true) -and ($rd[0].admits -eq $true) -and
                ($rd[0].exit_code -eq 1) -and ((@($rd[0].admitted) -join '|') -ceq ($detAdm -join '|')) -and
                ($rd[0].against -ceq '.mission/dispatches/D-UC35.anchors.yaml') -and ($rd[0].against_checked -eq $true)
        $ident = ($rd.Count -eq 1) -and ($rd[0].report_path -ceq $v.source_path) -and ($rd[0].report_sha256 -ceq $v.sha256)
        $keys = (@($p.PSObject.Properties.Name) -join ',') -ceq 'goal,verdict,evaluated_at,hook_or_hand,verify_readings'
        $rkeys = ($rd.Count -eq 1) -and ((@($rd[0].PSObject.Properties.Name) -join ',') -ceq 'detector,ok,exit_code,word,admits,admitted,boundary,against,against_checked,report_path,report_sha256')
        $words = @($T, $M, $env:USERPROFILE, $env:COMPUTERNAME) + $(if ($env:USERNAME.Length -gt 3) { @($env:USERNAME) } else { @() })
        $hostWord = @($words | Where-Object { $_ -and $gv[0].text.IndexOf($_, [System.StringComparison]::OrdinalIgnoreCase) -ge 0 })
        $d34 += "  order: goal_verdict seq $($g.seq) after verify_result seq $($v.seq), ts $($g.ts) >= $($v.ts) -> $order"
        $d34 += "  source: $($g.source_path) sha256 = the verdict file's bytes after the run -> $src"
        $d34 += "  goal/verdict/evaluated_at/hook_or_hand as the file holds them, schema_version 1.2 as the writer stamps it -> $hdr"
        $d34 += "  reading: word $($rd[0].word), admits $($rd[0].admits), admitted [$(@($rd[0].admitted) -join ', ')] (the verdict detail's: [$($detAdm -join ', ')]) -> $read"
        $d34 += "  identity: report_path $($rd[0].report_path), report_sha256 = the verify_result's source_path and sha256 -> $ident"
        $d34 += "  payload keys exactly the eleven named (no transcript, no credential) -> $($keys -and $rkeys); host words in the line: $($hostWord.Count) -> $($hostWord.Count -eq 0)"
        if ($mode -eq 'hook') { $d34 += "  payload: " + ($gv[0].text -replace '^.*"payload":', '' -replace ',"source_path".*$', '') }
        $ok34 = $ok34 -and $order -and $src -and $hdr -and $read -and $ident -and $keys -and $rkeys -and ($hostWord.Count -eq 0)
    }
    # an absent goal is an evaluation with a verdict file: one line, no reading; the worker guard is no evaluation: none
    $before = @(Get-FeedLines)
    $ra = Invoke-Eval -Evaluator $evalNew -GoalId 'G-NONE' -Hook
    $na = @(Get-FeedLines | Select-Object -Skip $before.Count | Where-Object { $_.obj.kind -eq 'goal_verdict' })
    $absOk = ($na.Count -eq 1) -and ($na[0].obj.payload.verdict -ceq 'GOAL_ABSENT') -and (@($na[0].obj.payload.verify_readings).Count -eq 0) -and ($na[0].obj.sha256 -ceq $ra.verdictSha)
    $d34 += "absent goal (hook): $($na.Count) goal_verdict line(s), verdict '$(if ($na.Count) { $na[0].obj.payload.verdict })', readings $(if ($na.Count) { @($na[0].obj.payload.verify_readings).Count }) -> $absOk"
    $before = @(Get-FeedLines)
    $rw = Invoke-Eval -Evaluator $evalNew -GoalId $goal -Hook -Dispatch 'uc35-worker'
    $nw = @(Get-FeedLines | Select-Object -Skip $before.Count | Where-Object { $_.obj.kind -eq 'goal_verdict' })
    $d34 += "a dispatched worker's stop (the worker guard, no evaluation): $($nw.Count) goal_verdict line(s) (expect 0) -> $($nw.Count -eq 0)"
    $ok34 = $ok34 -and $absOk -and ($nw.Count -eq 0)
    # builder review: a goal file outside the checkout puts its verdict outside it -- no line, and no hook-errors.log line for it
    $outGoal = Join-Path $T 'outside\G-OUT.yaml'
    Write-Utf8 $outGoal ((Get-Content -LiteralPath (Join-Path $M ".mission\goals\$goal.yaml") -Raw) -replace "id: $goal", 'id: G-OUT')
    $errCount = { @(Get-ChildItem -LiteralPath (Join-Path $M '.mission-runtime') -Recurse -File -Filter 'hook-errors.log' -ErrorAction SilentlyContinue | ForEach-Object { [System.IO.File]::ReadAllLines($_.FullName) } | Where-Object { $_ -match 'goal_verdict' }).Count }
    $e0 = & $errCount
    $before = @(Get-FeedLines)
    $ro = Invoke-Eval -Evaluator $evalNew -GoalId 'G-OUT' -Hook -GoalFile $outGoal
    $no = @(Get-FeedLines | Select-Object -Skip $before.Count | Where-Object { $_.obj.kind -eq 'goal_verdict' })
    $outOk = ($no.Count -eq 0) -and ((& $errCount) -eq $e0) -and (Test-Path -LiteralPath (Join-Path $T 'outside\G-OUT.verdict.yaml'))
    $d34 += "a goal file outside the checkout (-GoalFile): verdict beside it, $($no.Count) goal_verdict line(s), $((& $errCount) - $e0) new hook-errors.log line(s) naming goal_verdict (expect 0, 0) -> $outOk"
    # UC-34a's cases (RELEASE-6, row 620), read by the unit below under USERNAME jdoe, USERPROFILE C:\Users\jdoe and no HOME:
    # the text, the boundary wanted, and what the case shows. An invented address; no host word.
    $WebCases = New-Object System.Collections.ArrayList
    [void]$WebCases.Add(@('origin https://github.com/acme/repo.git is ahead', 'origin https://github.com/acme/repo.git is ahead', 'an https address survives whole: scheme, host and path'))
    [void]$WebCases.Add(@('see http://example.org/a/b.html, then', 'see http://example.org/a/b.html, then', 'an http address survives whole'))
    [void]$WebCases.Add(@('pushed to https://github.com/jdoesmith/repo.git by jdoesmith', 'pushed to https://github.com/jdoesmith/repo.git by jdoesmith', 'the account name inside a longer word is no longer replaced'))
    [void]$WebCases.Add(@('pushed to https://github.com/jdoe/repo.git', 'pushed to https://github.com/<user>/repo.git', 'the account name as a whole segment of an address is still replaced: the owner''s name wins'))
    [void]$WebCases.Add(@('run by jdoe and by JDOE', 'run by <user> and by <user>', 'the account name as a whole word is still replaced, in any letter case'))
    [void]$WebCases.Add(@('refused: C:\x\y.yaml is stale', 'refused: <outside the mission root>/y.yaml is stale', 'a drive-rooted path is still scrubbed to its leaf'))
    [void]$WebCases.Add(@('read D:/a/b.txt.', 'read <outside the mission root>/b.txt', 'a drive-rooted path with forward slashes is still scrubbed to its leaf'))
    [void]$WebCases.Add(@('refused: \\server\share\z.yaml is stale', 'refused: <outside the mission root>/z.yaml is stale', 'a UNC path is still scrubbed to its leaf'))
    [void]$WebCases.Add(@('under C:\Users\jdoe\docs\a.yaml', 'under ~\docs\a.yaml', 'the home folder is still written ~'))
    [void]$WebCases.Add(@('at file:///C:/x/y.yaml', 'at fil<outside the mission root>/y.yaml', 'a file address is still scrubbed to its leaf exactly as on v1.3.3'))
    # validator round 1: only the scheme of an http or https address is passed over -- a drive with two slashes after a
    # letter or a digit, and every other scheme, are scrubbed exactly as on v1.3.3
    [void]$WebCases.Add(@('see HTTPS://Example.org/a/b', 'see HTTPS://Example.org/a/b', 'an https address in capitals survives whole'))
    [void]$WebCases.Add(@('at aC://x/y', 'at a<outside the mission root>/y', 'a drive with two slashes after a letter is still scrubbed, as on v1.3.3'))
    [void]$WebCases.Add(@('at 1C://x/y', 'at 1<outside the mission root>/y', 'a drive with two slashes after a digit is still scrubbed, as on v1.3.3'))
    [void]$WebCases.Add(@('at file://server/share/z.yaml', 'at fil<outside the mission root>/z.yaml', 'an address of another scheme is still scrubbed, as on v1.3.3'))
    # UC-34b's cases (RELEASE-6, row 620, R6-8b; ruling (z)), read by the same unit under the same pins: the text, the
    # boundary wanted (both sites, the payload's order), the part that must reach no output ('' for a control), and what the
    # case shows. Invented user names, passwords and tokens; an invented address; no host word.
    $CredCases = New-Object System.Collections.ArrayList
    [void]$CredCases.Add(@('origin https://user:pw@github.com/acme/repo.git is ahead', 'origin https://<credential>@github.com/acme/repo.git is ahead', 'user:pw', 'a user name and password before the host of an https address'))
    [void]$CredCases.Add(@('fetch https://tok123@github.com/acme/repo.git', 'fetch https://<credential>@github.com/acme/repo.git', 'tok123', 'a token standing alone before the host'))
    [void]$CredCases.Add(@('see HTTP://U:P@Example.org/a', 'see HTTP://<credential>@Example.org/a', 'U:P', 'an http address in capitals'))
    [void]$CredCases.Add(@('origin https://user:pw@example.org is ahead', 'origin https://<credential>@example.org is ahead', 'user:pw', 'nothing after the host'))
    [void]$CredCases.Add(@('pushed to https://jdoe@example.org/x', 'pushed to https://<credential>@example.org/x', 'jdoe', 'the pinned account name as the part'))
    [void]$CredCases.Add(@('origin ftp://user:pw@example.org is ahead', 'origin ft<outside the mission root>/<credential>@example.org is ahead', 'user:pw', 'another scheme with nothing after the host: the path scrubber as on v1.3.3, the part replaced'))
    [void]$CredCases.Add(@('origin ftp://user:pw@example.org/a/b.txt is ahead', 'origin ft<outside the mission root>/b.txt is ahead', 'user:pw', 'CONTROL another scheme with a path: cut to its leaf as on v1.3.3'))
    [void]$CredCases.Add(@('see https://example.org/a/b@c.html', 'see https://example.org/a/b@c.html', '', 'CONTROL an @ after the first /'))
    [void]$CredCases.Add(@('origin https://github.com/acme/repo.git is ahead', 'origin https://github.com/acme/repo.git is ahead', '', 'CONTROL no part'))
    [void]$CredCases.Add(@('mail someone@example.org now', 'mail someone@example.org now', '', 'CONTROL no scheme'))
    # UC-34c's cases (RELEASE-6, row 620, R6-8c; amendment 4, D1): the part runs to the LAST @ before the first /, ?, #,
    # white space or quote after ://. The text, and the output wanted in each of the three forms (the goal_verdict boundary;
    # no-host-path alone; plain alone), compared whole. Invented names, passwords and hosts.
    $LastAtCases = New-Object System.Collections.ArrayList
    [void]$LastAtCases.Add(@('fetch https://user@corp.example:pw@example.org/x', 'fetch https://<credential>@example.org/x', 'fetch https://<credential>@example.org/x', 'fetch https://<credential>@example.org/x', 'an @ inside the user name, a path after the host'))
    [void]$LastAtCases.Add(@('origin https://user@corp.example:pw@example.org is ahead', 'origin https://<credential>@example.org is ahead', 'origin https://<credential>@example.org is ahead', 'origin https://<credential>@example.org is ahead', 'an @ inside the user name, nothing after the host'))
    [void]$LastAtCases.Add(@('see https://user:pw@example.org/a/b@c.html', 'see https://<credential>@example.org/a/b@c.html', 'see https://<credential>@example.org/a/b@c.html', 'see https://<credential>@example.org/a/b@c.html', 'CONTROL an @ after the first / is no part of it'))
    [void]$LastAtCases.Add(@('from https://a:b@one.example/x to https://c:d@two.example/y', 'from https://<credential>@one.example/x to https://<credential>@two.example/y', 'from https://<credential>@one.example/x to https://<credential>@two.example/y', 'from https://<credential>@one.example/x to https://<credential>@two.example/y', 'CONTROL two addresses on one line'))
    # UC-34d's cases (R6-8c, validator round 1): a part that itself holds a drive or UNC start. The path scrubber cuts there
    # as it did on v1.3.3 (scheme kept, as R6-8 keeps it for http and https), and the part reaches none of the three forms.
    # The text, and the output wanted in the boundary, no-host-path alone and plain alone. Invented names and hosts.
    $PathPartCases = New-Object System.Collections.ArrayList
    [void]$PathPartCases.Add(@('origin s3://C:\zzus\zzpw@bucket/a/b', 'origin s3://<outside the mission root>/b', 'origin s3://<outside the mission root>/b', 'origin s3://<credential>@bucket/a/b', 'a drive start in the part, another scheme, a path: cut as on v1.3.3'))
    [void]$PathPartCases.Add(@('origin s3://\\zzus\zzpw@bucket/a/b', 'origin s3://<outside the mission root>/b', 'origin s3://<outside the mission root>/b', 'origin s3://<credential>@bucket/a/b', 'a UNC start in the part: cut as on v1.3.3'))
    [void]$PathPartCases.Add(@('origin s3://zzus:D:\zzpw@bucket/a/b', 'origin s3://<outside the mission root>/b', 'origin s3://<outside the mission root>/b', 'origin s3://<credential>@bucket/a/b', 'a drive start inside the part: cut, the user name before it removed too (more than v1.3.3, never less)'))
    [void]$PathPartCases.Add(@('origin s3://C:\zzus\zzpw@bucket is ahead', 'origin s3://<outside the mission root>/<credential>@bucket is ahead', 'origin s3://<outside the mission root>/<credential>@bucket is ahead', 'origin s3://<credential>@bucket is ahead', 'a drive start in the part, nothing after the host: the leaf carries <credential>, not the password'))
    [void]$PathPartCases.Add(@('fetch https://C:\zzus\zzpw@example.org/x', 'fetch https://<outside the mission root>/x', 'fetch https://<outside the mission root>/x', 'fetch https://<credential>@example.org/x', 'https: the address kept up to the drive path, which is cut to its leaf (as 3a89e46)'))
    # builder review: the boundary never carries the home folder or the user's name (a home folder holding a space included);
    # a goal id the scalar reader reads as null falls back to the file's name
    $unit = & {
        param($Lib, $Tm, $Root)
        . $Tm; . $Lib
        $saved = $env:USERPROFILE
        try {
            $env:USERPROFILE = 'C:\Users\Jane Doe'
            $b = Get-MissionTelemetryNoHostPath -Text (Remove-GoalVerdictUserWords -Text 'refused: C:\Users\Jane Doe\other\x.anchors.yaml is stale' -Root $Root) -Root $Root
        } finally { $env:USERPROFILE = $saved }
        $vp = Join-Path $Root '.mission\goals\null.verdict.yaml'
        [System.IO.File]::WriteAllText($vp, "goal: null`nevaluated_at: 2026-11-19T00:00:00.000Z`nverdict: NOT_MET`nhook_or_hand: hand`ndetectors: []`n")
        $pl = New-GoalVerdictPayload -Root $Root -VerdictPath $vp
        Remove-Item -LiteralPath $vp -Force
        # RELEASE-6, row 620 (UC-34a): the boundary keeps a web address whole. The account name and the home folder are
        # PINNED HERE, inside the unit, and put back after: the two scrub sites read them, so a member that took them
        # from the host would read differently on every host.
        $web = @()
        $savedWeb = @{ USERNAME = $env:USERNAME; USERPROFILE = $env:USERPROFILE; HOME = $env:HOME }
        try {
            $env:USERNAME = 'jdoe'; $env:USERPROFILE = 'C:\Users\jdoe'; $env:HOME = $null
            foreach ($c in $WebCases) {
                $web += ,[pscustomobject]@{ text = $c[0]; want = $c[1]; why = $c[2]
                                            got = (Get-MissionTelemetryNoHostPath -Text (Remove-GoalVerdictUserWords -Text $c[0] -Root $Root) -Root $Root) }
            }
            # UC-34b (R6-8b): the same pins; the goal_verdict boundary (both sites, the payload's order) and the two forms a
            # snapshot reason takes (Get-MissionTelemetryNoHostPath alone; Get-MissionTelemetryPlainWhy alone)
            $cred = @()
            foreach ($c in $CredCases) {
                $cred += ,[pscustomobject]@{ text = $c[0]; want = $c[1]; part = $c[2]; why = $c[3]
                                             got = (Get-MissionTelemetryNoHostPath -Text (Remove-GoalVerdictUserWords -Text $c[0] -Root $Root) -Root $Root)
                                             hostPath = (Get-MissionTelemetryNoHostPath -Text $c[0] -Root $Root)
                                             plainWhy = (Get-MissionTelemetryPlainWhy -Text $c[0] -Root $Root) }
            }
            # UC-34c (R6-8c): the same pins; the same three forms, each compared whole below
            $lastAt = @()
            foreach ($c in $LastAtCases) {
                $lastAt += ,[pscustomobject]@{ text = $c[0]; wantBoundary = $c[1]; wantHostPath = $c[2]; wantPlain = $c[3]; why = $c[4]
                                               boundary = (Get-MissionTelemetryNoHostPath -Text (Remove-GoalVerdictUserWords -Text $c[0] -Root $Root) -Root $Root)
                                               hostPath = (Get-MissionTelemetryNoHostPath -Text $c[0] -Root $Root)
                                               plain = (Get-MissionTelemetryPlainWhy -Text $c[0] -Root $Root) }
            }
            # UC-34d (R6-8c, validator round 1): the same pins; the same three forms, each compared whole below
            $pathPart = @()
            foreach ($c in $PathPartCases) {
                $pathPart += ,[pscustomobject]@{ text = $c[0]; wantBoundary = $c[1]; wantHostPath = $c[2]; wantPlain = $c[3]; why = $c[4]
                                                 boundary = (Get-MissionTelemetryNoHostPath -Text (Remove-GoalVerdictUserWords -Text $c[0] -Root $Root) -Root $Root)
                                                 hostPath = (Get-MissionTelemetryNoHostPath -Text $c[0] -Root $Root)
                                                 plain = (Get-MissionTelemetryPlainWhy -Text $c[0] -Root $Root) }
            }
        } finally { $env:USERNAME = $savedWeb.USERNAME; $env:USERPROFILE = $savedWeb.USERPROFILE; $env:HOME = $savedWeb.HOME }
        [pscustomobject]@{ boundary = $b; goal = $pl.goal; web = $web; cred = $cred; lastAt = $lastAt; pathPart = $pathPart }
    } (Join-Path $repo 'tools\lam\goal-verdict-event.ps1') (Join-Path $repo 'tools\lam\mission-telemetry.ps1') $M
    $unitOk = ($unit.boundary -notmatch 'Jane|Doe') -and ($unit.goal -ceq 'null')
    $d34 += "boundary over a home folder holding a space: '$($unit.boundary)' (no 'Jane', no 'Doe'); a goal named null reads goal '$($unit.goal)' -> $unitOk"
    $ok34 = $ok34 -and $outOk -and $unitOk
    Check -Id 'UC-34' -Title 'after each evaluation, hook or hand, exactly one goal_verdict line follows the verify_result it read, its source the verdict file' -Ok $ok34 -Detail $d34

    # ---- UC-34a (RELEASE-6, row 620): the boundary keeps a web address whole -------------------------------------------
    # Both scrub sites, in the order the payload runs them (Remove-GoalVerdictUserWords, then Get-MissionTelemetryNoHostPath),
    # with USERNAME jdoe and USERPROFILE C:\Users\jdoe pinned inside the unit above. Each case is compared whole.
    $d34a = @(); $ok34a = (@($unit.web).Count -eq $WebCases.Count)
    foreach ($w in @($unit.web)) {
        $same = ($w.got -ceq $w.want)
        $d34a += "$($w.why): '$($w.text)' -> '$($w.got)' (want '$($w.want)') -> $same"
        $ok34a = $ok34a -and $same
    }
    Check -Id 'UC-34a' -Title 'the goal_verdict boundary keeps a web address whole; a drive-rooted or UNC path and the account name as a whole word or path segment are still scrubbed' -Ok $ok34a -Detail $d34a

    # ---- UC-34b (RELEASE-6, row 620, R6-8b): a user name, password or token before the host is written <credential> ------
    # The goal_verdict boundary is compared whole; in the two forms a snapshot reason takes, the part must stand nowhere.
    $d34b = @(); $ok34b = (@($unit.cred).Count -eq $CredCases.Count)
    foreach ($w in @($unit.cred)) {
        $same = ($w.got -ceq $w.want)
        $noPart = (-not $w.part) -or (($w.hostPath.IndexOf($w.part, [System.StringComparison]::Ordinal) -lt 0) -and ($w.plainWhy.IndexOf($w.part, [System.StringComparison]::Ordinal) -lt 0))
        $d34b += "$($w.why): '$($w.text)' -> '$($w.got)' (want '$($w.want)') -> $same"
        $d34b += "    snapshot reason forms: no-host-path '$($w.hostPath)'; plain '$($w.plainWhy)'; the part in neither -> $noPart"
        $ok34b = $ok34b -and $same -and $noPart
    }
    Check -Id 'UC-34b' -Title 'a user name, password or token before the host of an address is written <credential>, in the goal_verdict boundary and in the snapshot reasons; the rest of the address as R6-8 leaves it' -Ok $ok34b -Detail $d34b

    # ---- UC-34c (RELEASE-6, row 620, R6-8c; amendment 4, D1): the part runs to the LAST @ before the host -----------------
    # Each case compared WHOLE in all three forms: the goal_verdict boundary, no-host-path alone, plain alone.
    $d34c = @(); $ok34c = (@($unit.lastAt).Count -eq $LastAtCases.Count)
    foreach ($w in @($unit.lastAt)) {
        $okB = ($w.boundary -ceq $w.wantBoundary); $okH = ($w.hostPath -ceq $w.wantHostPath); $okP = ($w.plain -ceq $w.wantPlain)
        $d34c += "$($w.why): '$($w.text)'"
        $d34c += "    boundary '$($w.boundary)' (want '$($w.wantBoundary)') -> $okB"
        $d34c += "    no-host-path '$($w.hostPath)' (want '$($w.wantHostPath)') -> $okH"
        $d34c += "    plain '$($w.plain)' (want '$($w.wantPlain)') -> $okP"
        $ok34c = $ok34c -and $okB -and $okH -and $okP
    }
    Check -Id 'UC-34c' -Title 'the part before the host runs to the LAST @ before the first /, ?, #, white space or quote after :// -- in the goal_verdict boundary and in both snapshot reason forms, each compared whole' -Ok $ok34c -Detail $d34c

    # ---- UC-34d (RELEASE-6, row 620, R6-8c, validator round 1): a part that holds a drive or UNC start -------------------
    $d34d = @(); $ok34d = (@($unit.pathPart).Count -eq $PathPartCases.Count)
    foreach ($w in @($unit.pathPart)) {
        $okB = ($w.boundary -ceq $w.wantBoundary); $okH = ($w.hostPath -ceq $w.wantHostPath); $okP = ($w.plain -ceq $w.wantPlain)
        $d34d += "$($w.why): '$($w.text)'"
        $d34d += "    boundary '$($w.boundary)' (want '$($w.wantBoundary)') -> $okB"
        $d34d += "    no-host-path '$($w.hostPath)' (want '$($w.wantHostPath)') -> $okH"
        $d34d += "    plain '$($w.plain)' (want '$($w.wantPlain)') -> $okP"
        $ok34d = $ok34d -and $okB -and $okH -and $okP
    }
    Check -Id 'UC-34d' -Title 'a part that holds a drive or UNC start: the path scrubber cuts there as on v1.3.3, and the part reaches none of the three forms, each compared whole' -Ok $ok34d -Detail $d34d

    # ---- UC-35: the three cases, against v1.3.2's evaluator ---------------------------------------------------------------
    $d35 = @(); $ok35 = $true
    $cases = @('present', 'absent', 'not writable')
    $ref = @{}
    foreach ($mode in @('hook', 'hand')) {
        $old = Invoke-Eval -Evaluator $evalOld -GoalId $goal -Hook:($mode -eq 'hook')
        $ref[$mode] = [pscustomobject]@{ code = $old.code; verdict = Get-Verdict $old.verdictText; out = (Format-Comparable $old.out $dirOld)
                                        err = (Format-Comparable $old.err $dirOld); file = (Format-Comparable $old.verdictText '') }
        $d35 += "v1.3.2 ($mode): exit $($old.code), verdict $($ref[$mode].verdict), $(@($old.out -split "`n" | Where-Object { $_.Trim() }).Count) printed line(s)"
    }
    foreach ($case in $cases) {
        if ($case -eq 'absent') { Remove-Item -LiteralPath $telDir -Recurse -Force }
        if ($case -eq 'not writable') { New-Item -ItemType Directory -Force -Path $telDir | Out-Null; Write-Utf8 $feedPath "{}`n"; (Get-Item -LiteralPath $feedPath).IsReadOnly = $true }
        $feedBefore = if (Test-Path -LiteralPath $feedPath) { Get-Sha $feedPath } else { '(none)' }
        foreach ($mode in @('hook', 'hand')) {
            $r = Invoke-Eval -Evaluator $evalNew -GoalId $goal -Hook:($mode -eq 'hook')
            $same = ($r.code -eq $ref[$mode].code) -and ((Get-Verdict $r.verdictText) -ceq $ref[$mode].verdict) -and
                    ((Format-Comparable $r.out $dirNew) -ceq $ref[$mode].out) -and ((Format-Comparable $r.err $dirNew) -ceq $ref[$mode].err) -and
                    ((Format-Comparable $r.verdictText '') -ceq $ref[$mode].file)
            $d35 += "feed $case ($mode): exit $($r.code), verdict $(Get-Verdict $r.verdictText); exit, verdict, printed lines (stdout and stderr) and verdict file equal to v1.3.2's -> $same"
            $ok35 = $ok35 -and $same
        }
        $feedAfter = if (Test-Path -LiteralPath $feedPath) { Get-Sha $feedPath } else { '(none)' }
        if ($case -ne 'present') { $d35 += "  the feed after: $(if ($feedAfter -eq $feedBefore) { 'unchanged' } else { 'CHANGED' }) ($feedAfter)"; $ok35 = $ok35 -and ($feedAfter -eq $feedBefore) }
        $errLogs = @(Get-ChildItem -LiteralPath (Join-Path $M '.mission-runtime') -Recurse -File -Filter 'hook-errors.log' -ErrorAction SilentlyContinue)
        $d35 += "  hook-errors.log lines so far (the writer's own SS14 trace of a failed append): $(@($errLogs | ForEach-Object { [System.IO.File]::ReadAllLines($_.FullName) }).Count)"
        if ($case -eq 'not writable') { (Get-Item -LiteralPath $feedPath).IsReadOnly = $false; Remove-Item -LiteralPath $feedPath -Force }
    }
    # complete before the append: the line's sha256 is the verdict file's final bytes (checked under UC-34, present case);
    # restated here over a fresh hook run
    $before = @(Get-FeedLines)
    $rc = Invoke-Eval -Evaluator $evalNew -GoalId $goal -Hook
    $gc = @(Get-FeedLines | Select-Object -Skip $before.Count | Where-Object { $_.obj.kind -eq 'goal_verdict' })
    $complete = ($gc.Count -eq 1) -and ($gc[0].obj.sha256 -ceq $rc.verdictSha)
    $d35 += "the verdict file complete on disk before the append: the line binds sha256 $(if ($gc.Count) { $gc[0].obj.sha256.Substring(0, 12) }) = the file's final bytes $($rc.verdictSha.Substring(0, 12)) -> $complete"
    $ok35 = $ok35 -and $complete
    # the time of one evaluation, with (this tree) and without (v1.3.2) the append, alternated, feed present
    foreach ($mode in @('hook', 'hand')) {
        $tn = @(); $to = @()
        for ($i = 0; $i -lt $Runs; $i++) {
            $tn += (Invoke-Eval -Evaluator $evalNew -GoalId $goal -Hook:($mode -eq 'hook')).ms
            $to += (Invoke-Eval -Evaluator $evalOld -GoalId $goal -Hook:($mode -eq 'hook')).ms
        }
        $mn = ($tn | Sort-Object)[[int][Math]::Floor($Runs / 2)]; $mo = ($to | Sort-Object)[[int][Math]::Floor($Runs / 2)]
        $d35 += "time of one evaluation ($mode, $Runs runs each, alternated): with the append median $mn ms [$($tn -join ', ')]; without (v1.3.2) median $mo ms [$($to -join ', ')]; difference $($mn - $mo) ms"
    }
    Check -Id 'UC-35' -Title 'the append cannot change an evaluation: feed present, absent, not writable -- verdict, exit, printed lines, verdict file as v1.3.2' -Ok $ok35 -Detail $d35
}
catch {
    Check -Id 'TOP' -Title 'the member threw' -Ok $false -Detail @($_.Exception.Message, ("line " + $_.InvocationInfo.ScriptLineNumber))
}
finally {
    try { if (Test-Path -LiteralPath (Join-Path $M '.mission-runtime\telemetry\events.jsonl')) { (Get-Item -LiteralPath (Join-Path $M '.mission-runtime\telemetry\events.jsonl')).IsReadOnly = $false } } catch { }
    if (-not $KeepSandbox) { Remove-Item -LiteralPath $T -Recurse -Force -ErrorAction SilentlyContinue } else { Write-Host "sandbox kept at $T" }
}
Write-Host ''
Write-Host "EXIT: $failures"
exit $failures
