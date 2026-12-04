<#
.SYNOPSIS
    Check one LAM handoff file with the runner's own handoff check, before the worker exits.

.DESCRIPTION
    RELEASE-6 R6-3a (register row 638): A WORKER CAN CHECK ITS OWN HANDOFF, AND THE CHECK IS THE RUNNER'S. The runner
    (mission-dispatch.ps1) judges a handoff with ONE definition, Get-HandoffProblems -- the strict-YAML parse, the twelve
    required fields, the two closed enums and their rules -- and rejects the dispatch (rc 3) on any problem it returns.
    This entry applies THAT definition to one file: the function and every function of the runner it calls are lifted
    by the PowerShell parser, their text exactly as the runner holds it (Get-MissionLiftedModule, mission-telemetry.ps1,
    the lift the console's verbs already use for rules other tools own). No rule is restated here, so the runner and
    this entry cannot give two answers to one file; tools/tests/cli/test_handoff_check.py drives the real runner over a
    corpus and holds the two equal.

    It prints the runner's own problem lines -- each one names the field and, for a closed enum, the allowed words --
    exactly as the runner prints them under "handoff REJECTED". It reads the file and writes nothing.

    Run it from the project's root, over the handoff the dispatch names:
        powershell -NoProfile -ExecutionPolicy Bypass -File tools/lam/handoff-check.ps1 .mission/dispatches/<dispatch id>.handoff.yaml

    Exit codes:
        0  the runner's check finds no problem in the file
        1  the runner's check finds problems; each is printed as "  - <problem>"
        2  no verdict: there is no file at the path, or the runner's definition could not be read

    The strict-YAML half asks a real parser (handoff-strict-parse.py, beside the runner, run by the python on PATH).
    Where none can be reached the runner proceeds on the schema check alone and says so; this entry does the same and
    says so in one line.
#>
param([Parameter(Mandatory = $true, Position = 0)][string]$Path)
$ErrorActionPreference = 'Stop'

$full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
    Write-Output "handoff-check: no file at $full -- nothing was checked."
    exit 2
}

try {
    . (Join-Path $PSScriptRoot 'mission-telemetry.ps1')
    # The runner's rule, lifted -- never restated: Get-HandoffProblems and every runner function it calls.
    $lam = Get-MissionLiftedModule -Path (Join-Path $PSScriptRoot 'mission-dispatch.ps1') -Roots @('Get-HandoffProblems')
    # The one runner value its rule reads at run time: the parse probe beside the runner. The runner sets it as
    # Join-Path $PSScriptRoot 'handoff-strict-parse.py'; a lifted module has no $PSScriptRoot, and this entry lives in
    # the runner's folder, so the same expression here names the same file.
    & $lam { param($ProbePath) $script:StrictYamlProbeScript = $ProbePath; $script:StrictYamlLast = $null } (Join-Path $PSScriptRoot 'handoff-strict-parse.py')
} catch {
    Write-Output "handoff-check: the runner's handoff check could not be read from tools/lam/mission-dispatch.ps1 -- $($_.Exception.Message)"
    exit 2
}

$found = @(& $lam { param($HandoffPath) @(Get-HandoffProblems -Path $HandoffPath) } $full)
$strict = & $lam { $script:StrictYamlLast }

if ($strict -and ($strict.outcome -eq 'unavailable')) {
    Write-Output "handoff-check: strict YAML parse UNAVAILABLE -- $($strict.detail); the runner judges on the schema check alone, and so does this check."
}
if ($found.Count -gt 0) {
    Write-Output "handoff-check: handoff REJECTED by the runner's check (Get-HandoffProblems, tools/lam/mission-dispatch.ps1): $full"
    foreach ($p in $found) { Write-Output "  - $p" }
    exit 1
}
Write-Output "handoff-check: handoff valid by the runner's check (Get-HandoffProblems, tools/lam/mission-dispatch.ps1): $full"
exit 0
