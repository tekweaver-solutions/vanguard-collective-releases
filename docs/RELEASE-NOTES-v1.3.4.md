# Vanguard Collective 1.3.4 -- release notes

1.3.4 supersedes 1.3.3. These notes say what changed since 1.3.3; a reader coming from 1.3.2 reads the 1.3.3 notes
first, which this release carries unedited, and one coming from 1.3.0 the 1.3.2 notes before them. Free to use under
LICENSE; support by subscription: support@tekweaver.ca. It is the release of batch RELEASE-6, a patch: the dispatch
runner's own lines in the feed, a handoff check a worker can run and the worker's commits read for an attribution line;
the stop evaluator's text keeping a web address whole and a credential out; the seat tool writing the operator-wait
line; and the dashboard's counts brought to one figure each. What this release does not do comes first.

## 1. Known limits

- **Two chains the shell cure does not reach.** The framework's hooks under a Claude Code session started from a
  PowerShell 7 terminal, and its pre-push hook under a `git push` typed at a PowerShell 7 prompt, are not cured in 1.3.4
  either -- the sealed hooks are byte for byte 1.3.3's, which are 1.3.2's -- and were not measured; until 1.4, start
  Claude Code and `git push` from Windows PowerShell 5.1. A stop evaluation started below a PowerShell 7 parent other
  than by `&` writes no `goal_verdict` line (the 1.3.3 notes, section 2.3; read at 1.3.3 and not taken again).
- **An install or upgrade whose Python set step cannot complete.** With no CPython 3.14 on the machine, or no network to
  PyPI, an install or an upgrade still leaves every file and `framework.lock` in place, exits 4 and prints the two
  commands that build `tools\ui\.venv`, and `vanguard ui` does not start until they have been run (the 1.3.2 notes,
  section 2.1; `install.ps1` is unchanged since 1.3.2).
- **An upgrade run under PowerShell 7 exits 4.** Where `install.ps1` itself runs under PowerShell 7
  (`pwsh -File install.ps1 ...`, read on 7.7.0) over a project whose `tools\ui\.venv` an earlier release made, it reads
  that folder as an interpreter that does not run and leaves it untouched: `-WhatIf` says so and exits 4, and the run
  writes every file and `framework.lock` -- the counts of section 3 -- prints `PYTHON SET NOT INSTALLED` and exits 4.
  The set the earlier release installed stays as it stood, `-Verify` reads 0 differences and the project's dashboard
  starts. Read for 1.3.4 over a project 1.3.3 installed and over one 1.3.2 installed, alike. The command INSTALL.md
  writes, `powershell -NoProfile -ExecutionPolicy Bypass -File ...\install.ps1`, typed at a PowerShell 7 prompt, runs
  the installer under Windows PowerShell 5.1, and the same two upgrades then end with exit 0. A fresh install into an
  empty folder run under PowerShell 7 ends with exit 0, `-Verify` 0 differences, `mission init` and `mission smoke` MET.
  `install.ps1` is unchanged since 1.3.2. Remedy: run the upgrade from Windows PowerShell 5.1, or by INSTALL.md's
  command.
- **A missing dashboard environment on a project already at this version.** Running `install.ps1` again over such a
  project -- with `-Python` or without -- builds nothing: a run over a target already at this version writes nothing.
  The two commands of the 1.3.2 notes, section 2.1, build it. Where the project folder's name holds a character outside
  the console's code page (a curly quote among them) and the Python set step fails, the installer's printed commands
  show that name wrongly and do not paste; use INSTALL.md section 5's commands instead, the folder written in, any
  single quote in it written twice.
- **The snapshot writer's cost.** The snapshot writer reads the close tool's and the stop evaluator's own rules, and, for
  closed work whose result file is gone, the validators archive, which grows by one file for each result the runner
  files. It takes about as long as 1.3.3's. Measured on a fresh project of each release (the release's ZIP installed into
  a new git project with `-SkipPythonSet` -- for 1.3.4, a build whose installed files are the released ZIP's --, the
  empty mission `mission init` writes, `mission register`, committed), with one verb that runs the snapshot writer,
  `tools\mission-ledger-append.ps1` (a lesson row, with its commit): 11 runs each, interleaved, each its own Windows
  PowerShell 5.1 process timed from its start to its exit, start-up included -- 1.3.4 a median of 1173 ms (1161 to
  1237 ms), 1.3.3 a median of 1175 ms (1155 to 1245 ms); one snapshot line was appended in each project over its 11
  runs. It derives the whole state on every lifecycle command, also where nothing changed and no snapshot is written.
  The dispatch reading grows faster than the number of dispatches: each dispatch scans every file name in the dispatch
  folder, so a mission with many dispatches pays more per dispatch. This is accepted for 1.3.4 and recorded for 1.4.
- **The stop evaluation's cost.** Each evaluation appends its `goal_verdict` line after its verdict file is written and
  before the Stop hook prints its decision. It takes about as long as 1.3.3's. Measured on fresh projects made as for the
  snapshot writer's cost above: one evaluation of the goal `mission init` writes (`SMOKE-MISSION`), as the Stop hook runs
  it (`tools\lam\mission-goal-check.ps1 -Goal SMOKE-MISSION -MissionRoot <project> -AsStopHook`, the Stop event on its
  input), 11 runs each, interleaved, each its own Windows PowerShell 5.1 process timed from its start to its exit,
  start-up included -- 1.3.4 a median of 945 ms (927 to 965 ms), 1.3.3 a median of 946 ms (923 to 954 ms), each run
  adding its one `goal_verdict` line; a bare `powershell -NoProfile` start-up took a median of 148 ms (144 to 164 ms) in
  the same runs. Where a checkout is registered but its feed folder is missing or its feed cannot be written, each
  evaluation also adds one line to the hooks' `hook-errors.log` (read at 1.3.3, and not taken again: the feed's writer
  is in the sealed hooks, byte for byte 1.3.3's). This is accepted for 1.3.4.
- **What the dashboard does not read (group B).** A snapshot is written only by a lifecycle command, and only when the
  mission's derived state has changed; until a project's first snapshot written by 1.3.2 or later, its pages show each
  reading such a snapshot adds as not in this snapshot. The remedy is the command the pages print,
  `powershell -NoProfile -ExecutionPolicy Bypass -File .\mission.ps1 register -Target` with the project's folder, run
  once from the release folder after the project is upgraded (section 3). A validator round numbered 0 is not shown. A
  Stop hook goal given by position rather than by `-Goal`, or registered only in the user's own settings, is not read:
  the HALT card then uses the evaluator's default scan and says that no goal was read. The snapshot's agreement flag
  (`halt_reading.agrees`, which no page shows) reads false where an open HALT lies in a goal's declared folder that
  overlaps a folder the scan already reads: the evaluator lists that file once for each folder that holds it, the
  snapshot writer once.
- **The verify cards before an evaluation's line.** The verify cards read the stop evaluator's reading from its
  `goal_verdict` lines and from the newest snapshot. A verify run that neither holds then shows its own verdict, a
  refusal blocking and listed among the errors -- unless a `verify_admitted` line names it (section 2.4) -- until a line
  or a snapshot holds the evaluator's reading of it. Remedy: one evaluation (section 3).
- **A goal file outside the checkout.** An evaluation whose goal file lies outside the checkout (`-GoalFile` naming
  another folder) writes no `goal_verdict` line: the verdict file beside that goal cannot be a feed line's source, so the
  verify cards have no line of that goal to read. Remedy: keep the goal file in the project's `.mission\goals\`.
- **A second `goal_verdict` line for one evaluation.** Where the evaluator's error handler fires after an evaluation's
  line was written and rewrites the verdict file (`NOT_MET`, with an `evaluator_error` detector), a second line follows
  for that evaluation, so the feed's newest line of the goal is the verdict on disk; the dashboard reads a goal's newest
  line. A reader that expects one line per evaluation finds two there. Read at 1.3.3; the stop evaluator is unchanged
  since 1.3.3.
- **A goal path with a space.** Where a goal file or the stop evaluator lies outside the project and cannot be read,
  and its path holds a space, part of that path can appear in the snapshot's goal reason and on the page.
- **A work tree with no snapshot of its own.** Its HALTs are placed by a rule restated from the stop evaluator's, which
  does not match the evaluator's in every shape, and its reading can turn on another checkout's snapshot. The main
  checkout is not affected once it has a snapshot of its own, which `mission init` and `mission.ps1 register` write.
  Remedy: run `mission.ps1 register -Target <work tree>`, which writes the work tree's own snapshot.
- **Milestone times where more than one live checkout writes snapshots.** A checkout that never showed a milestone
  closed changes nothing about that milestone, but where a mission's snapshots come from more than one live checkout, a
  lagging checkout's snapshot can still move another milestone's clock, give a Milestones row its title and assertion
  counts, and name the milestone-progress tile's current milestone, whose formula text still says each status is read
  from the latest snapshot's map; this is recorded for a later release.
- **Milestone times rest on snapshots alone.** The feed carries no signal of work started other than a snapshot: a
  milestone is taken as started when a snapshot shows it the mission's next milestone or active, so its window opens at
  that snapshot, whenever work on it began; where the snapshot's current milestone names a planned milestone while an
  earlier one is active, both run at once; and a milestone that goes from planned to passed without ever being the next
  or seen active has no time (`not recorded: passed without being seen started`). A signal of work started is recorded
  for a later release.
- **A withdrawn milestone with a measured time.** The API's `withdrawn` lists every withdrawn milestone, measured or not
  (section 2.4): one that has a measured window is named "withdrawn, not counted" and is still drawn as a bar in the
  elapsed strip. This was not tested, and is recorded for a later release.
- **The ahead-of-origin error where two writers name origin's tip.** The push hook writes `tip_observed` with origin's
  live tip, a verify with the local remote-tracking ref. Where the local ref is stale the two can name different tips in
  turn, and each change starts the run again (section 2.4): while that lasts, "since" can read later than the truth.
- **The folder tail of a checkout directly under the user's folder.** The Framework version card shows each checkout by
  the last two parts of its folder; for a checkout directly under the user's own folder those are the user's folder and
  the project's, `<user folder>\<project>`, as the tails of the other cards already show them. This is recorded for a
  later release.
- **Closed work read from kept evidence.** From 1.3.3 the dispatch runner files each result it places in the validators
  archive. Results placed before 1.3.3 are not filed retroactively: for those, a host still copies each placed result
  file, under its own name, into any folder under `.mission-runtime\lam\validators` before the next round's preparation
  removes the working copy. An assertion held on the record alone shows the verdict the spawn ledger's `complete` line
  states; its bytes were not verified, and the page marks it so. An archive copy that cannot be opened, or a folder under
  the archive that cannot be listed, leaves the assertion not judged where no other copy holds the bound bytes, and its
  reason says so. Links (junctions, symbolic links) under the archive are not followed. `mission close-milestone` still
  demands the working copy: the archive is the dashboard's reading only.
- **A result file named another way, and a dispatch id ending in a dot.** The archive's reader finds a copy by the name
  `validator-<assertion id>.result.yaml`. A result file declared under another name of that shape -- one with a round
  suffix, `validator-A-1-r2.result.yaml` -- is filed with no note, but the reader does not find it by that name; a name
  outside the shape is filed with a note that says the reader will not look for it. A dispatch id ending in a dot
  (`D-1.`) is printed with the dot in the filed path, while Windows makes the folder without it (`D-1`). Remedy: declare
  each validator's result as `validator-<assertion id>.result.yaml`, and end no dispatch id with a dot.
- **Evidence paths beyond 260 characters where Windows long paths are off.** The Project page shows a long evidence path
  whole once it is read, but 1.3.4 adds no long-path handling to the reader or to the close tool: where Windows long
  paths are off, a working or archive copy whose path is longer than 260 characters may read as absent -- record alone,
  or not judged -- as it could in 1.3.3.
- **The kept-evidence panel's length.** The Project page prints each judged assertion's evidence, its reason and its
  path whole; a mission with many closed assertions makes that list long, and 1.3.4 does not shorten it.
- **The smoke mission's replayed feed holds no `dispatch_opened` line.** The feed `tests\lam\wp7-smoke-feed.ps1` replays
  from the smoke mission's history, a snapshot per commit, carries snapshot lines alone, so over it the dashboard counts
  no dispatch in the smoke milestone's window. A replay that carries the dispatch runner's own lines is recorded for a
  later release.
- **The operator wait (the 1.3.2 notes, section 2.5) covers one act at a time.** A host act and a ruling that is not a
  gate still need a HALT; a HALT outranks a wait; `settled` is for a push only; a second wait while one is unreleased is
  refused. The seat tool's wait mode (section 2.3) writes the line and changes none of this.
- **The seat tool's wait mode, as built.** It reads the grammar from the evaluator beside `seat.py`, not from one under
  `--root`; in an installed project they are one file. It reads neither the gate nor the release record: a wait they
  rule out is placed, and the evaluator refuses or releases it at the stop, as before. A wait line left at the head after
  its release blocks a further `--place-wait` and is no HANDOFF head for `--replace-handoff`: remove it by hand before
  the next. A line ending in a tab is admitted by the evaluator and refused by the line file's own law; the writer is the
  stricter. Known and unchanged since 1.3.3: `--place-handoff` over a `STATUS.md` that opens with a UTF-16 mark places
  ASCII bytes above the mark.
- **The handoff check a worker runs.** The check is the copy in the worker's own tree: a dispatch whose base commit is
  older than 1.3.4 has no `tools\lam\handoff-check.ps1`, and one whose base carries an older rule checks by that older
  rule. Where the runner judges a handoff left in the worker's tree, its lines carry a prefix the check's lines do not;
  the verdict is the same. Whether the installed CLI's own permission mode admits the command for a real worker is not
  established.
- **The worker's commits read for an attribution line.** The runner reads the commits of the worker tree's own chain
  only: a commit a worker makes elsewhere -- in the mission root through `--add-dir`, or on another branch -- is not
  read. The form of the attribution setting was read from the installed CLI (build 2.1.332) alone. The runner reads a
  dispatch gate's id back as the sealed writer does; that is tested where the gate's `push_id` is absent, null or
  followed by a comment.
- **What the credential rule leaves.** The part written `<credential>` ends at a quote, white space or `/` written
  inside it, so a password that holds one of these unencoded is not replaced, or not wholly: `https://u:zz'pw@h` keeps
  `u:zz'pw`. A typographic quote does not end the part (more is removed, never less); `https://a:b@c:/x`, a host of one
  letter followed by `:/`, is read as a drive after the part is replaced; the home folder or the account name inside a
  part is written `~` or `<user>` first. A secret written in an address's query (`?token=...`) reaches the text in 1.3.4
  as in 1.3.3, and the snapshot copies each verify detail as the verdict file holds it, through neither scrub, in 1.3.4
  as in 1.3.3. These are recorded for 1.4: credentials in feed text, read by an address parser.
- **The sealed hooks, recorded for 1.4 and not changed here.** The hooks capture no tool exit codes, because the harness
  gives the post-tool hook none: every `tool_call` line carries `exit_code: null`. No page shows a tool-call failure
  rate; the API keeps its figure, `not captured` while no exit code is. A `dispatch_finalized` line names the session
  (`session-D-x`), not the dispatch, because the runner gives its worker the session id as the dispatch id; the
  dashboard joins the two and the feed lines stay as they are written. A session with a failed tool call always leaves a
  capture-gap record: the post-tool hook is not called for a failed call, so its manifest is sealed FINALIZED with
  `partial: true`.
- **The zero-host-data gate's SOFT residual.** `tools/lam/gate-host-data.ps1` lists SOFT hits over the release tree and
  over the expanded ZIP for review, and they never block: bare row, ledger and gate numbers, hex tokens neither repository
  resolves, and UUIDs, most of them inside the pinned bases under `tests/` and their data. The HARD reading at the tag,
  over the operator's own pattern file, is the operator's gate, and its SOFT counts are read in the same run.
- **The limits the 1.3.3 notes state in their section 1 stand** where these notes do not restate or correct them
  (section 2.5), and so do **the limits the 1.3.2 notes state in their section 2** and **1.3.0's known limits**, as
  the 1.3.3 notes give them.

**Not yet seen on a live mission.** Four things this release builds have been shown on the framework's own fixtures and
not yet on a live mission's arc: the dispatch gate's `gate_consumed` line written by the runner at spawn, a verify the
runner's gate admitted shown as admitted on the page, a real worker running the handoff check before it exits, and a
real worker's commits carrying no attribution line under the settings template. Each gets its first look at the first
dispatch of the next product arc.

**A dispatch refused with `LOGIN-PROBE-TIMEOUT` is run again.** The runner's login probe (`claude -p`, from an empty
scratch folder, bound by 120 seconds) did not answer: the runner refused before the spawn and exited 7, and started
nothing -- no evidence session, run record, worktree, dispatch-gate stamp or anchors -- so the same dispatch id runs again
unchanged.

**The acceptance instruments under PowerShell 7 (row 538).** The acceptance runner (`tools\lam\lam-instrument-run.ps1`) starts each instrument with `& powershell`, so WP-1, WP-2, WP-3 and WP-4 run under Windows PowerShell 5.1 whatever shell starts the runner. Their reading under a PowerShell 7 host was not taken for 1.3.4, and these notes claim none.

**The CLI build behind the operator's readings.** The operator's readings of the acceptance instruments over this
batch's build were taken with Claude Code CLI build 2.1.332; the last such readings of 1.3.3 were taken with 2.1.312.

## 2. What changed since 1.3.3

1.3.4 adds sections 2.1 to 2.4 and corrects the places of the 1.3.3 notes it makes false (section 2.5). Every figure in
sections 1 to 4 was taken for 1.3.4 unless it names the release that read it; `install.ps1` is unchanged since 1.3.2.

### 2.1 The runner

**A dispatch gate consumed at spawn is shown consumed.** When the LAM runner (`tools\lam\mission-dispatch.ps1`) consumes
a dispatch gate at spawn, it writes one `gate_consumed` line to the feed of a registered checkout, through the same
sealed writer the other gate kinds use: its `gate_id` the minted one, its `kind` dispatch, its `consumed_at` the stamp.
A later spawn over the consumed gate writes none; an unregistered checkout gets none. A line that cannot be written is
one printed line -- the gate stays consumed and the spawn stands -- and never fails a dispatch. Which gate kinds have a
consume path: push, amendment-material and reclose are consumed by the console's settle (push also by the in-session
hook that follows a session's push), and dispatch by the runner at spawn; halt-ruling, witness-attested, supersession
and completion-acceptance have none, and none is added. A halt-ruling gate is never shown consumed: that is its design,
not a fault.

**`verify_admitted`, a new kind.** When the runner's verify gate admits a verify (`PASS-DIB`), the runner writes one
`verify_admitted` line in a registered checkout, its source the dispatch artifact. Its payload, as the shipped schema
names it (`docs/framework/mission-event.schema.json`; expanded-schemas §14): `report_path` and `report_sha256` -- the
verify it admitted, by the identity a `goal_verdict` reading names a `verify_result` by, that line's `source_path` and
`sha256`, null where the runner does not hold them -- `against`, `word` (`PASS-DIB`), `exit_code`, `admits` (true),
`admitted` (the subjects admitted, the verify's `refused_by`), `by` (`runner-gate`) and `dispatch_id`. A line that
cannot be written is one printed line and never changes the gate's decision. The schema version does not move: the
lines carry the feed writer's `1.2`, the kind is additive since framework 1.3.4, and a reader of 1.3.3 or earlier counts
it among its unknown kinds. Verifies admitted before 1.3.4 have no such line and are not re-read: they keep the reading
1.3.3 gave them.

**A handoff check a worker can run.** `tools\lam\handoff-check.ps1`, installed beside the runner, applies the runner's
own definition of a valid handoff -- its function lifted from the runner's file, never restated -- to one handoff file:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/lam/handoff-check.ps1 .mission/dispatches/<id>.handoff.yaml
```

On any problem it exits 1 and prints the runner's own problem lines, each naming the field and the allowed words, for
example `field procedure_adherence has value 'followed', outside the closed enum (confirmed|deviated)`; on a valid file
it exits 0; it writes nothing. The runner adds nothing to a worker's prompt: the dispatch's author writes into the
dispatch the line that tells the worker to run the check, as the operator's guide, section 3, says. Section 1 states its
limits.

**Commit attribution, prevented and detected.** The worker settings template, `tools\lam\settings\worker.json`, turns
the CLI's commit and pull-request attribution off, `"attribution": { "commit": "", "pr": "" }`, beside a note key that
says why. After a worker exits, the runner reads the whole message of every commit the worker made in its tree, from the
tip the tree stood at before the spawn to its tip. A commit carrying an attribution line -- a line beginning
`Co-Authored-By:` in any letter case, or one naming `noreply@anthropic.com` or "Generated with [Claude Code]" -- is the
named finding `WORKER-COMMIT-ATTRIBUTION`, which names the commit and the line: the handoff is not placed, and the run
ends non-zero (`handoff REJECTED`, exit 3). The commits stay exactly as made; nothing rewrites them. Section 1 states the
limits.

### 2.2 The stop evaluator's text

**A web address is kept whole.** The `goal_verdict` line's text keeps the scheme, host and path of an `http` or `https`
address. A drive-rooted or UNC path is still written `<outside the mission root>/<its leaf>`, also inside such an
address, which is kept up to it. Addresses of other schemes are cut as in 1.3.3.

**The account name is replaced as a whole word only.** A word character is a letter, a digit or the underscore; the
name is written `<user>` where none stands on either side of it: `jdoe-smith` gives `<user>-smith`, as in 1.3.3, while
`jdoesmith`, `jdoe_x` and `jdoe2` keep the name. Where an address holds the name as a whole path segment, that segment is
still written `<user>`.

**A credential before the host is written `<credential>`.** A user name, password or token written before the host of
an address -- `https://user:pw@host/...`, `https://<token>@host/...`, any scheme -- is written `<credential>` in the
`goal_verdict` line's text and in the snapshot's reasons. The part runs from `://` to the last `@` before the first `/`,
`?`, `#`, white space or quote, so a user name holding an `@` of its own is replaced whole, the password with it. In 1.3.3
that part was removed from the `goal_verdict` text only where the path scrubber happened to cut the address before it;
an address with nothing after its host, and the snapshot reasons that take no path scrub, carried it. Where the part
itself holds a drive or UNC path, the address is cut there as in 1.3.3 and the part reaches no output. The path
scrubber's work on an address is otherwise as in 1.3.3, `http` and `https` apart; where the part held one of
`( ) < > [ ]`, or a drive or UNC path after other characters, more is removed than in 1.3.3, never less. Section 1 states
what the rule leaves. Lines written to the feed by 1.3.3 keep their text.

### 2.3 The seat tool writes the operator-wait line

`seat.py head` has a third mode:

```powershell
python tools/lam/seat.py head --root . --line-file <file> --place-wait
```

It places the line file's lines, the wait first, at the head of `.mission-runtime\lam\STATUS.md`, every prior byte kept
beneath them, under the head writer's own law (one temporary file, one replace, the result proved), by the grammar it
reads from the stop evaluator's own file, so the writer and the reader cannot disagree on a line. It refuses, exit 2 and
nothing written: a line that grammar refuses; a wait above a HANDOFF head; a wait above a standing wait line; a
`STATUS.md` that opens with a UTF-16 or UTF-32 mark, by name; and a `STATUS.md` that does not exist, which it does not
make. The two existing modes still refuse a wait line. Section 1 states its limits.

The stop form's acceptance text is finished inside its decision record,
`tools\mission-cli\config\adr-046-operator-wait-stop-bound-to-a-gate.md`: the draft amendment is the accepted text,
kept there, unnumbered. It gains two statements -- that an installed tool now writes the line, and the record of the
form's use on a live mission's arc -- and loses none.

### 2.4 The pages

**"Not recorded" is one figure.** The Milestones note and the elapsed strip read the chart's count of milestones not
recorded, which leaves withdrawn milestones out; a withdrawn milestone left out is named apart, `withdrawn, not counted:
<ids>`, also where no milestone is not recorded. The API's `milestone_timing` gains `withdrawn`, the ids. Section 1
states the case of a withdrawn milestone with a measured time.

**The HALTs tile counts one population.** The Stats tile's "raised", "resolved" and "over N measured" are over every
HALT the mission has, the snapshot's halts maps together with the feed's lines, as the HALT card reads them. "Resolved"
counts a HALT answered, answered by the governing goal's legacy allowlist, or withdrawn; a HALT set apart is counted
raised and neither open nor resolved. Where no snapshot carries a halts map, the figures are read from the feed's lines
as in 1.3.3. The mean time to resolve is unchanged.

**The Fleet stats picker shows the mission's name.** The picker and the "Slowest milestones across the fleet" chart
show each mission's name, its id only where it has none; `fleet_stats.slowest_milestones` rows gain `mission_name`.

**"Verify detail" keeps inside its card.** A long path or address wraps inside the card, and the verify's `against`
path is shown whole.

**Feed health shows one line for removed checkouts.** The card shows one block per live checkout and one collapsed line
for the removed ones (`<n> removed checkouts`), opened to show each.

**The ahead-of-origin error's "since".** The errors list's `main ahead of origin ... since <ts>` counts from when
origin's tip last moved: a `tip_observed` line naming another origin tip ends the run, as a line with ahead 0 does.
Section 1 states the case of two writers.

**A verify the runner's gate admitted is shown as admitted.** A `verify_result` that a `verify_admitted` line names is
no error: it is in no errors list and no error count, and raises no "need attention". The Last verify tile's and Verify
detail's headline reads `admitted by the runner's gate`, not styled as a failure, and the verify's own verdict and check
count stand beneath. Where the stop evaluator's reading of the run exists, it leads, as in 1.3.3. A line naming another
verify changes nothing, and a feed with no such line reads as in 1.3.3. The API's `last_verify` and `verify_card` gain
`runner_gate`, `leads` and `runner_rule`. The Fleet page's card does not pass the reading to its verify line, for a run
the runner admits as for one the evaluator admits in 1.3.3: it shows the verify's own verdict. Shown on the framework's
cards fixture, whose open HALTs keep "need attention" above zero there, the admitted verify adds no error and the card's
count equals its list.

### 2.5 Places of the 1.3.3 notes that 1.3.4 corrects

`docs/RELEASE-NOTES-v1.3.3.md` ships unedited, as 1.3.3 released it. These places no longer hold:

- Section 2.1, "The evaluator's word leads", ends "A run with no admitting reading stays an error as in 1.3.2." From
  1.3.4 a run that a `verify_admitted` line names, with no evaluator reading, is no error either (section 2.4).
- Section 1, "The verify cards after an upgrade, until the first evaluation", says such a run shows "a refusal blocking
  and listed among the errors". From 1.3.4 a refusal that a `verify_admitted` line names is neither (section 2.4).
- Section 2.3, "The payload, as the schema names it", ends "No transcript text and no credential." In 1.3.3 a user
  name, password or token written before the host of an address with nothing after its host could reach the line's
  `boundary`. From 1.3.4 it is written `<credential>`, with the limits section 1 states (section 2.2).

## 3. Upgrading from 1.3.3

Over a project 1.3.3 installed, in your own Windows PowerShell 5.1 terminal (run under PowerShell 7 this upgrade exits 4:
section 1), from the expanded release (`C:\dl\vanguard-collective-v1.3.4`, after INSTALL.md sections 1 to 4) or from a
clone at the tag `v1.3.4`:

1. **Run `install.ps1`** against the project as INSTALL.md sections 5 and 6 write it: `-WhatIf` first if you like, then
   `-ReleaseZip <the ZIP>` (no `-ReleaseZip` from a clone). One refusal refuses the whole upgrade and names itself;
   nothing is then written. Over a project the 1.3.3 ZIP installed and nobody edited since, the upgrade ends:

   ```text
   install.ps1: done: written=21 already-identical=356 kept=11 retired=4 refused=0
   ```

   -- 16 files upgraded and 5 installed (`tools\lam\handoff-check.ps1`, and 4 of the dashboard's built files under new
   names), the 11 templates and host-configuration files kept, and 4 of the dashboard's old built files retired (left in
   place, dropped from the lock); in a project left as 1.3.3 installed it, no kept file differs, so no NOTICE is printed.
   `-WhatIf` prints the same counts as `planned:`. The dashboard's pinned Python set is the one 1.3.3 installed
   (`tools\ui\requirements.txt` is unchanged), and pip finds every pinned package already there. `release.ps1`'s own
   line, which it derives from the installer-owned sets of this release and of the latest earlier release tag its
   history holds -- `v1.3.3` -- and requires here, is

   ```text
   install.ps1: done: written=34 already-identical=343 kept=11 retired=0 refused=0
   ```

   (upgraded 14, installed 20): it reads 1.3.3's set from the tag's tree, whose manifest names none of the files a release
   generates, so it counts `ui/dist/` and `THIRD-PARTY-NOTICES` installed and none retired.
2. **Restart the dashboard** if `vanguard ui` was running: the service's own files are among those upgraded.
3. **Write a fresh snapshot.** Run, from the release folder, once in each upgraded project:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\mission.ps1 register -Target '<project>'
   ```

   Its `snapshot:` line says whether it appended a snapshot; a project whose state has not changed since its newest
   snapshot gets none and needs none.
4. **Let one evaluation run.** The first stop after the upgrade -- a Claude Code session ending under the project's Stop
   hook, or the evaluator run by hand -- writes a `goal_verdict` line with this release's text (section 2.2).
5. **Verify**: `install.ps1 -Target <the project> -Verify` reads `388 file(s) listed, 0 difference(s)`.

A project still on 1.3.2 upgrades the same way, from this release; the counts it prints are not the ones above. An
upgrade from 1.3.0 was not read for 1.3.4: what 1.3.1 and 1.3.2 changed on that path is in section 3 of the 1.3.2 notes,
and what 1.3.3 changed in the 1.3.3 notes.

## 4. The release, counted

- **The members rule.** The ZIP holds 442 files: the 422 files of the commit the tag `v1.3.4` names that the release
  carries -- every one but the dashboard's private source under `ui/` and the service's tests under `tools/ui/tests/` --
  the 18 files of `ui/dist/`, `THIRD-PARTY-NOTICES` and `RELEASE`. `MEMBERS.sha256` lists each with its sha256, 442
  lines, and `SHA256SUMS` names the ZIP and `MEMBERS.sha256`. The 1.3.3 notes are among the members, as 1.3.3 released
  them.
- **Installed into an empty folder**, `install.ps1` writes the 388 installer-owned files (MOVE 377, TEMPLATE 8,
  HOST-CONFIG 3) and a framework.lock of 389 lines; `tools\lam\handoff-check.ps1` is new to the installer-owned set.
  `-Verify` reads `verify: 388 file(s) listed, 0 difference(s); eol lf=375 crlf=1 mixed=0 binary=12.`
- **Upgraded from 1.3.3**, section 3's lines; `release.ps1` derives its own from the installer-owned sets of this release
  and of `v1.3.3`, and refuses a build whose notes do not carry it.
- **`THIRD-PARTY-NOTICES`** names 128 packages: 106 in `ui/dist/` (103 production packages and 3 build-time ones) and
  the 22 of the Python set; their licences are MIT (100), ISC (13), BSD-3-Clause (7), Apache-2.0 (2), OFL-1.1 (2), 0BSD
  (1), BSD-2-Clause (1), MIT AND ISC (1) and PSF-2.0 (1).
