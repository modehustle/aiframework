# DECISIONS — aiframework  (append-only)

> Newest on top. One entry per decision. Never rewrite history — supersede with a new
> entry, or relocate stale entries to `ai/archive/decisions_log.md` via `/prune`.

## 2026-12-19 — install.sh keeps the working version when this machine's shell cannot read the new one

Context: an update reached a Mac with one `case` arm that bash 3.2, the `sh` of macOS, cannot parse
inside `$( … )`. Every command died on loading the library, `fraim update` included, so no fix could
arrive by the normal way.

Decision: after fetching, `install.sh` runs `sh -n` over the CLI, its libraries and catalogs with
the machine's own shell; if any file does not parse, it returns the source to the previous commit
and says which file. The suite refuses unpaired `case` arms inside multi-line substitutions.

Alternatives: test only on our side rejected — the shells in the field are not all known; checking
by running `fraim version` rejected — it writes and reads state, while parsing is what breaks the
whole CLI at once.

Consequences: this catches syntax only, not behaviour. A machine already broken has to run the
install command once by hand.

## 2026-12-19 — branches: the foundation merges by entry through a git merge driver; fraim recognises branches and does not own them

Context: every new decision goes to the top of one file and every lesson to the bottom of one
section, so two branches that each wrote one always conflicted. The owner works with branches
through Orca, others will use a terminal, a harness or another program, and it has to work the same
everywhere. `fraim` also saved conflict markers without a word, called «the host is simply ahead» a
fork, and could not undo a merge made by a button.

Decision: (1) The foundation keeps its format, and git learns to read it: a merge driver merges
DECISIONS.md, the lessons and the decisions archive entry by entry. One line in the global git
config covers every project, clone and worktree on the machine; `.gitattributes` names the driver in
the project. The driver command carries its own fallback to git's text merge, because a driver that
is not found leaves one side in the file without markers. What it cannot decide (an entry removed on
one side and edited on the other, a heading twice) it leaves to the text merge. (2) fraim keeps no
list of branches and creates none. `fraim branches`, `sync`, `land` and `review` are optional verbs
the agent runs on the human's word, through the procedure /land; they merge, never rebase, send
nothing and delete nothing. `land` goes one branch at a time, checks the merged result aside and
moves the trunk only to a commit that passed. (3) A clean merge can still bring two decisions that
contradict each other, so `sync` and `land` print both sides' decisions, and the watchman reports
merges made outside fraim until `fraim review --done`. (4) `fraim commit` refuses conflict markers
and a half-resolved merge; the foundation verbs refuse a file with markers; `fraim status` names the
branch, how far it is behind, an unfinished merge, saved markers and work outside a branch. (5)
`fraim undo` takes back any merge named by its hash, its counter-commit can itself be undone, and it
warns that git remembers the merge; `land` refuses such a branch and `sync` brings the undone work
back. (6) `publish` fetches to tell a host that is ahead from a fork. (7) The four new verbs speak
English, not the operator's language: the agent runs and reads them.

Alternatives: one file per decision and per lesson rejected by the owner — hundreds of small files,
two places for the history, and a format change in every project for one inconvenience of git;
`merge=union` rejected — in tests it brought a superseded decision back and lost part of an entry; a
smart `fraim merge` as the only way in rejected — nobody who merges from another program would call
it; rebasing in `sync` rejected — it rewrites history others may have.

Consequences: the button on GitHub does not run the driver, so a pull request stays clean only while
its branch holds the latest trunk; automation for that is in the backlog. Squash merges leave no
merge commit and cannot be reported by the watchman. Existing projects get `.gitattributes` from
`fraim upgrade`.

## 2026-12-19 — the write verbs leave what is around the text intact, and a save point is exactly its paths

Context: an audit in a sandbox found verbs that reported success and left a wrong file. `fraim arch`
took a `#` line of a code block for a heading and kept the tail of the old section; a table row
copied from `fraim brief`, which wraps it for reading, was written back broken (over a hundred extra
lines across the maps of four live projects); `fraim commit` took along whatever else was staged and
skipped a mistyped or deleted path in silence; writers at the same moment failed on one temp file; a
quote the wrapper broke over two lines was refused as not English.

Decision: (1) Headings are looked for outside code blocks in every reader and writer of the
foundation. (2) `arch` accepts `###` subsections and names those the new body dropped; `#` and `##`
are refused, in `decide` too; a code block left open is refused. (3) Every write joins table rows
wrapped by `brief`; the wrapper never starts a line with a word that reads as markup. (4) Foundation
writes and `fraim commit` take turns through a lock in the git directory; a lock of a dead process
is taken over. (5) `fraim commit` settles every path first — relative to the caller, then to the
project root — and refuses a missing or ignored one; it commits those paths only, deletions
included, and says when nothing changed. While a merge or a cherry-pick is being finished the whole
index is committed, because git allows nothing else. (6) The language check measures a quote across
line breaks, and in a diff accepts half of one. (7) The «unfilled» marker goes with the last
template placeholder. (8) `decide` refuses an unknown flag; in `pitfall` an indented line continues
the lesson above.

Alternatives: not wrapping table rows in `brief` rejected — readers cut long lines, which is why it
wraps them; never breaking inside a quote rejected — long quotes make long lines, and hand-wrapped
text would still be refused; refusing to drop a `###` subsection rejected — a section is rewritten
whole, and the old text is in git.

Consequences: a script that relied on `fraim commit` ignoring missing paths now gets exit 2.

## 2026-10-31 — a build is one round planned from the board: no waves, the card feeds the brief, directories as paths, a contract section, the round's cards closed in the acceptance merge
> Supersedes: 2026-09-09 — the fleet gets order: waves, a per-wave barrier, and a collect stage

Context: the board already holds the breakdown (projects, tasks, `after:`), so the fleet plan wrote
the order a second time. A harness's own worktrees branch from the current branch, so a second wave
inside one build could not see the first. The second live build failed for a missing contract
between its pieces, and exact-file paths turned a worker's new file in its own module into a
refusal.
Decision: (1) A build is one round: subtasks that run at once. Order lives on the board — the
dependent piece goes into the next round, after this one is accepted — and `**After**` is refused.
(2) `## Subtask: <id>` names a board card whose «What and why» and «Done when» go into the worker's
brief; a plain subtask carries `**Summary**:` and `**Done when**:`; a project card is refused. (3)
`**Files**:` takes directories — a path ending with `/` covers everything under it; two subtasks
over one path, a file or a file inside the other's directory, are refused. (4) A `## Contract`
section is copied into every brief; several subtasks without one get a warning. (5) Briefs live next
to the plan, `ai/builds/<id>/<subtask>.md`; `ai/parallel/` is gone. (6) `dispatch accept` closes the
round's cards (never a project card) by a commit on the build branch, so the one trunk merge carries
them and `fraim undo <merge>` reopens them with the code; the checkouts fraim made, and their
branches, are removed once their work is in the build branch.
Alternatives: keeping waves for work off the board rejected — rounds cover it, and waves cannot work
with a harness's own worktrees; closing the cards after the merge with `task-seal` rejected — an
undo would bring the code back and leave the cards closed.
Consequences: collect works per round; the collected record lost its wave column and gained where
each result came from.

## 2026-10-31 — the role table is gone: a worker runs on the agent's own model unless the human names another
> Supersedes: 2026-09-08 — role picker models come from per-agent live discovery, not a catalogue

Context: the role table (procedure → tier → agent:model:effort; `fraim roles`, the `tier_` and
`role_` keys) existed because a build plan travels between machines and must not name models. Under
the new fleet a plan lives minutes on one machine, and the workers are the harness's own subagents
on its own models — the table answered a question nobody asks any more.
Decision: (1) `roles.sh`, `fraim roles` (it answers where it went), the `tier_` and `role_` keys,
the models section of the settings screen and the per-agent model discovery behind the picker are
removed; the open key families of `config.sh` are gone with them. (2) A worker runs on the agent's
own model unless the human names another one in words; the conductor passes it when it raises the
subagent. Which piece deserves an expensive model stays the human's call, as before. (3) The
`**Role**` line of a build plan is ignored. This also retires «role picker agent list comes from the
harness table, not Orca».
Alternatives: keeping the table as an optional default rejected — a second source of the model next
to the human's words, and a setting nobody has to fill in.
Consequences: procedures keep their `tier:` frontmatter as documentation of the model class they
need (the skills and the manifest show it); `parallel:` is gone from it, nothing reads it. Item (7)
of «harnesses: 27 rows…» (model discovery for Kilo, Crush, Grok and Cursor) no longer holds.

## 2026-10-31 — the fleet runs on the harness's own subagents; fraim checks the split before and accepts the round after
> Supersedes: 2026-09-08 — fleet launch waits for confirmed tui-idle and applies the model via a per-agent launch command

Context: the fleet audit (AUDIT-FLEET.md) found the launcher — Orca driving agents through a
terminal — the slowest and most expensive part of both live builds: about 40% of the conductor's
context in the second one went to help texts, bookkeeping and polling. The harness survey
(AUDIT-FLEET-HARNESSES.md) found that by October 2026 most of the 28 harnesses run subagents
themselves. The owner's own run of three projects through Orca was slower and costlier than Claude's
own subagents. The owner decided: Orca is not needed; fraim supports and controls whatever harness
runs the work; other harnesses as workers stay out of this update.
Decision: (1) Orca, the execution-environment layer and every launch setting are removed:
`fleet.sh`, `ade.sh`, `dispatch run` and `dispatch watch` (both answer where they went),
`fleet_ready_timeout`, the `launchcmd_`, `readypattern_` and `modelcmd_` keys, the watchman's
environment check and the environment section of `fraim fleet`. (2) Workers are the harness's own
subagents in its own worktrees; a harness without isolation gets checkouts from `fraim dispatch
prepare` (`.fraim/worktrees/<build>-<subtask>`, under a self-ignoring `.fraim/`). (3) `dispatch
collect` takes each result from the branch the harness produced (`SUBTASK=BRANCH`) or from the
prepared checkout, verifies the worker's own commits against its paths, and warns when the project's
main checkout changed inside the build's paths; a «changed nothing» record is looked at again by the
next collect. (4) Parallel writing — two or more subagents changing code at once, on the human's
word or the harness's own decision — goes through `/conductor`; subagents that only read do not; one
task is never handed out. This replaces the 2026-09-15 rule that the conductor runs only on the
human's request. (5) Build ids stay unique within one second: rounds follow each other quickly, and
a second build under the first one's id overwrote its plan and journal.
Alternatives: headless runs of other harnesses, ACP through `acpx` and generated subagent
definitions per harness — set aside by the owner for this update: every conductor-and-worker pair of
harnesses brings its own authentication, permissions, flags and output, and the agent choosing
between them is a fragile path. Keeping Orca frozen as a fallback rejected — nobody will use it, and
its adapter was a fifth of the CLI.
Consequences: AUDIT-FLEET-HARNESSES.md keeps the harness map for a later look at other harnesses as
workers. A project that set `launchcmd_*` or `fleet_ready_timeout` keeps inert lines. Item (3) of
«OpenCode is a supported harness» (its built-in fleet launch command) no longer holds.

## 2026-10-31 — fraim on a terminal is a full-screen program

Context: the owner likes how OpenCode looks — a program of its own in the terminal — and chose
variant B of the proposal: a full-screen interface written in POSIX shell, over a line menu tidied
up (A) or a separate binary (C).
Decision: (1) A bare `fraim` (or `fraim menu`) on a terminal takes the alternate screen and gives it
back on exit, with the terminal's modes restored on every way out. (2) Sections on the left —
project (the watchman's verdict, board, backlog, recent decisions), board, backlog, decisions,
projects, settings, maintenance — the section's content on the right, key hints at the bottom; a
command palette (ctrl+p or /) finds any section, action or setting by a few letters,
case-insensitive in the operator's own locale; list dialogs with the same filter choose the language
and enum values; `?` shows the keys. (3) Settings are edited in place: Enter toggles on/off, opens a
choice or asks for a value on the bottom line; `d` returns a key to its default; each row says where
the value is written. General settings and models are written to the machine, the rest to the
project when there is one. (4) On the first start, when no language was chosen, the screen asks
once. (5) Long actions (scan, cleanup, publish, update, upgrade, doctor, the roles picker) leave the
screen, run the ordinary command with the whole terminal, guarded against its exit code, and come
back. (6) One awk process composes a frame and fits every line by display width (CJK two columns,
escapes none, too long → «…»); section bodies are cached and rebuilt only after an action. (7) A
`theme` setting: `fraim` (256 colours with a fallback to eight) or `mono`; `NO_COLOR` gives mono.
(8) Under a pipe nothing changes: the usage is printed, no key is awaited.
Alternatives: a separate binary (Go and Bubble Tea, or TypeScript and OpenTUI) rejected for the
first release — a second language, cross-compiled binaries and a download in the installer; it stays
possible later over the same `--json` data when the screen starts launching and watching the fleet;
mouse support rejected for now — parsing SGR mouse reports in shell for little gain; live text input
in the palette done byte by byte, typed values through the terminal's own line editing.
Consequences: the old menu's nine items are gone; its actions live under Maintenance and in the
palette. A frame costs a few processes; on a slow machine a held arrow key lags.

## 2026-10-31 — The operator's messages live in a catalog; the language is the operator's choice

Context: the owner, preparing the first release, approved localization with the eight most common
languages of developers (en, ru, es, pt-BR, de, fr, zh-CN, ja) and a language picker. Several
hundred Russian operator strings were hardcoded across the CLI (the 2026-10-27 decision left them
for this step), so no second language was possible.
Decision: (1) `installer/locale/en/<module>.sh` is the source catalog,
`installer/locale/<lang>/<module>.sh` a translation, plain shell `M_<key>='text'`;
`installer/locale/languages` lists what the picker offers (code, native name, status source /
reviewed / beta) and the tests hold it in step with the directories. (2) `core.sh` loads English,
then the chosen language over it, once at start; `t KEY name=value` fills `{name}` placeholders
without a fork (named, because dash's printf has no `%1$s` and word order differs between
languages); `tp N KEY` picks a plural form by a per-language rule (ru, uk, pl: one/few/many; fr,
pt-BR: 0 and 1 are one; zh-CN, ja, ko, tr: one form; the rest one/other). A missing translation
shows English, a missing key shows the key. (3) The language: `FRAIM_LANG`, then `lang` in
`~/.fraim/config` (a machine setting — a project travels to other people; `config set` writes
general settings to the machine whatever the flag), then `LC_ALL` / `LC_MESSAGES` / `LANG`, then
English; `auto` means «follow the system»; an explicit language we do not ship gives English, not
the system's. (4) `str_width` counts CJK as two columns. (5) Every module's operator messages moved
into the catalog; Russian left in the code is only data the CLI reads (old card headings, the old
journal line, a two-language search example), and a test refuses anything else. Yes/no prompts
accept the catalog's own answer words (`i18n_yes`). (6) Moving the strings found Russian that was
going to the agent or into a project; it is English now: the build journal's acceptance notes and
its project-check line (`build_master_check` returns `none`/`cannot`), the Orca run objective, the
publish briefs' finding descriptions (`PUB_STOP` holds a finding kind, the operator sees the
catalog's words), the `.gitignore` comment written by scaffold. (7) The test suite runs with
`FRAIM_LANG=ru`, so the existing assertions keep reading the Russian catalog byte for byte; rails
check that every catalog parses, that translations carry no extra keys and keep the English
placeholders, and that every literal key the code asks for exists in English.
Alternatives: gettext rejected — not installed everywhere (macOS), a build step for catalogs, and a
dependency for a POSIX-shell product; a TSV catalog read per message rejected — a fork per message,
felt on every redraw of the screen; positional printf arguments rejected — not in dash; rewriting
the tests' assertions in English rejected — hundreds of edits with no gain, the Russian catalog is
as good a fixture; a per-project language rejected — the operator's language is a person's, not a
repository's.
Consequences: a new operator message is a catalog key in every shipped language. Keys chosen at run
time are not seen by the key rail. Machine translations ship marked beta until a native speaker
reads them.

## 2026-10-31 — Settings: one key per question, sections, retired names still read

Context: the owner, preparing the first release, found the settings confusing. `fraim config` was a
flat list of twenty keys: eleven `check_*` switches in the watchman's vocabulary, three keys about
updates (`check_update`, `update_check`, `update_check_days`) where two differed only by word order,
thresholds that came with their own on/off switch, a timeout in milliseconds, role keys refused by
`config set` and shown only by `fraim roles`, and expert keys (`launchcmd_*`, `readypattern_*`,
`modelcmd_*`) listed nowhere. Old projects kept comments for keys removed months ago in
`ai/fraim.conf`.
Decision: (1) `config_table` carries a section (general, watchman, saving, fleet, expert) and a type
(on/off, int, enum, text); `fraim config` shows the settings by section, and `config set` validates
the value against the type. (2) One key per question: `updates = notify | off` replaces
`check_update` and `update_check`; a threshold of 0 means «do not check» and replaces
`check_foundation`, `check_lessons`, `check_remote`; `check_parallel` replaces `check_worktrees` and
`check_ade`; `fleet_ready_timeout` is in seconds. (3) `check_git` and `check_language` are always
on; `check_dirty`, `check_investigations`, `check_shape` move to the expert section. (4) Open
families (`tier_`, `role_`, `launchcmd_`, `readypattern_`, `modelcmd_`) are listed in `fraim config`
and accepted by `config set`, role values checked as agent:model:effort. (5) `fraim config unset
[--machine] KEY` removes a line. (6) Retired names are still read (`config_legacy`): an old
`check_foundation = off` keeps the check off, and `fraim config` names «старый ключ» as the source;
`config set` on a retired name refuses and names the replacement. (7) `fraim upgrade` rewrites the
commented list in `ai/fraim.conf` from the table, keeps the lines the project set, drops comments
for removed keys, and makes it a save point.
Alternatives: rewriting retired keys in place on upgrade rejected — a machine file is not in any
project, and translating `check_ade = off` into `check_parallel = off` would also switch off the
checkout check the human never touched; keeping the switch next to each threshold rejected — two
keys for one question is the confusion being removed; dropping `check_shape` as a setting rejected —
the test fixtures rely on switching it off machine-wide.
Consequences: the settings screen of the new interface reads sections and types from `config_table`,
not from a list of its own. Descriptions are still Russian strings in the table until the message
catalog lands.

## 2026-10-31 — harness rows checked live: Junie writes no block, Junie and Droid share ~/.agents/skills

Context: the owner asked why the harnesses were not simply installed and tried. Nineteen of them
ship
through npm or PyPI, which this environment reaches: each was installed into its own prefix, `fraim
init` was run in a clean home, and the agent itself was asked — its own listing command, or the
system prompt it sent to a local stand-in model server, with control runs removing one directory at
a time.
Decision: (1) Seventeen rows are confirmed as they are. (2) Junie gets no context block: a block in
`~/.junie/AGENTS.md` never reached a request, while the project's `.junie/AGENTS.md` did. (3) Junie
and Factory Droid read the shared `~/.agents/skills` (both checked live), so by the
one-copy rule they get their skills there and nowhere else. (4) The harness table states which rows
were checked live and which rest on documentation (Cursor, Zed, Warp, Kiro, Devin, Antigravity,
ZCode, Goose, Grok Build — their download sites are closed here).
Alternatives: keeping documentation as the only evidence rejected — it was wrong for four rows
already.
Consequences: found on the way, not acted on: Hermes cuts a skill's description to 57 characters
in what the model sees; OpenClaw with a profile does not read the shared directory; Gemini CLI
writes `~/.gemini/settings.json` only after sign-in, so before that only its binary identifies it.

## 2026-10-31 — ZCode is a supported harness; the pi and Devin finding confirmed and narrowed

Context: the owner pointed out that pi and Devin did read our skills, and asked for Z.ai's GLM
agent.
On the owner's machine pi did not find `/skill:orient`, which confirms pi never read `~/.pi/skills`
(its user skills are `~/.pi/agent/skills` and `~/.agents/skills`; it stopped reading
`~/.claude/skills` and `~/.codex/skills` in 0.50, January 2026). Devin CLI did see our skills, but
only through Claude Code's copy: it reads `~/.claude/skills` and `~/.claude/CLAUDE.md` by default,
never `~/.devin/skills`.
Decision: (1) A row for ZCode, Z.ai's desktop agent for GLM: skills in its own `~/.zcode/skills`,
the block in `~/.zcode/AGENTS.md` (read every session), recognised by `~/.zcode` or the macOS app
bundle — it ships no CLI binary we could name. Its own directory, not the shared one: only one
secondary source says it reads `~/.agents/skills`. (2) The documents say precisely what was wrong
for Devin: the directory, not the visibility.
Alternatives: leaving GLM to the harnesses that already run its models (Claude Code, OpenCode,
Kilo Code, Cline through the GLM Coding Plan) rejected — the owner asked for the native app too.
Consequences: the ZCode row rests on a quoted summary of its docs (zcode.z.ai is unreachable from
here) and is to be confirmed on a machine with ZCode installed.

## 2026-10-31 — harnesses: 27 rows, one shared ~/.agents/skills copy, paths checked against sources

Context: the owner asked to widen the list of supported harnesses beyond terminal agents. Checking
every row against the harnesses' own source code and docs (October 2026) found that four existing
rows wrote where the harness never reads: pi and omp keep their agent home in `~/.pi/agent` and
`~/.omp/agent`, Devin for Terminal in `~/.config/devin`, Hermes loads no global AGENTS.md; the
Antigravity CLI reads `~/.gemini/antigravity-cli/skills`, and Codex marks `~/.codex/skills`
deprecated in favour of `~/.agents/skills`. Most harnesses now also read the open standard's shared
`~/.agents/skills`, and several of them warn on a second copy of the same skill (Gemini CLI on
screen, pi, omp, Hermes).
Decision: (1) A harness that reads `~/.agents/skills` gets its skills there and nowhere else; only
a harness that does not read it (Claude Code, Hermes, Antigravity, Factory Droid, Grok Build, Kiro,
Junie, Continue) gets its own directory. (2) Nineteen rows are added: Gemini CLI, Qwen Code, Kimi
Code, Mistral Vibe, Goose, Crush, Factory Droid, Grok Build, OpenClaw, GitHub Copilot, Cursor,
Cline, Kilo Code, Zed, Warp, Augment, Kiro, Junie, Continue; pi, omp, Devin, Codex, OpenCode and
Antigravity are corrected. (3) The probe cell takes a comma-separated list of binaries and `$HOME`
paths; once a row names a path, the parent of its skills directory no longer counts (`~/.agents`
says nothing about which product is installed, `~/.gemini` is shared by Gemini CLI and
Antigravity — Gemini CLI is recognised by `gemini` or `~/.gemini/settings.json`). (4) The skills
cell may name several directories; Antigravity gets both of its own. (5) The instructions cell is
`-` where rules live only in a settings screen (Cursor) or the only always-loaded file is one the
harness seeds itself and owns (Hermes `SOUL.md`, OpenClaw's workspace `AGENTS.md`); where a harness
reads a rules directory (Kiro, Augment, Continue), the cell names our own `fraim.md` in it; Cline,
Warp, Goose and Kimi Code share `~/.agents/AGENTS.md`. (6) `harness_retired_table` lists the old
wrong locations; `fraim init` removes from them only skills marked `source: fraim` and the block
between our markers (`context_uninstall`; a file that held only the block is deleted), and never a
path some row still uses. (7) The roles picker lists models for Kilo (`kilo models`), Crush (`crush
models`), Grok (`grok models`) and Cursor; no new built-in fleet launch command — none was run
live. This replaces item (1) of «OpenCode is a supported harness» as to the skills directory.
Alternatives: installing into every directory a harness reads rejected — the duplicate warnings;
installing only into `~/.agents/skills` for all rejected — Claude Code, Hermes, Antigravity and
others do not read it; writing into Hermes `SOUL.md` or OpenClaw's workspace file rejected for now
— creating them first would stop the harness seeding its own; Roo Code (shut down 2026-05-15),
Windsurf (became Devin Desktop, which shares Devin's directory), Amp and Trae (no primary source
readable) left out.
Consequences: on a machine with Claude Code, harnesses that also read `~/.claude/skills` or
`~/.claude/CLAUDE.md` still see our text twice — the same text. Cursor, Devin, Kiro, Junie and
Augment rows rest on search excerpts of their official pages, not on pages read whole; they are to
be confirmed on a machine with each installed.

## 2026-10-28 — fraim upgrade is a machine command over the registry

Context: the owner noticed the asymmetry: `fraim update` brings a new release to the machine once,
while `fraim upgrade` had to be run inside every project, one by one, and nobody remembers which
projects exist.
Decision: `fraim upgrade` with no path upgrades every project in the registry
(`~/.fraim/projects`), plus the project in the current directory when it is under the system and
not registered yet (it is registered on the way, so the watchman's «→ fraim upgrade» still works
from inside an unregistered project). A missing directory or a folder not under the system is
skipped with a line, each project runs in its own subshell so a refusal in one does not end the
sweep, and a summary closes it; the exit is 1 when any project failed, 2 on an empty registry
outside a project. `fraim upgrade PATH` keeps the old behaviour for one project. `fraim init`
(and so `fraim update`) names the number of registered projects and points to `fraim upgrade`.
Alternatives: running the sweep inside `fraim update` rejected — upgrade commits into each project,
and an update runs from a schedule or an image (`--quiet`) where nobody is looking at those
repositories; a separate `fraim upgrade --all` rejected — the common case would need the flag.
Consequences: a bare `fraim upgrade` inside a project now also touches the other registered
projects; tests call `fraim upgrade .` where they mean one project.

## 2026-10-28 — OpenCode is a supported harness

Context: the owner asked for OpenCode to be supported like the other agents. It reads the open
Agent Skills format and a global AGENTS.md, lists its models itself and takes a model in argv, so
it fits every table we keep without new mechanics.
Decision: (1) A harness row: probe `opencode`, skills in `~/.config/opencode/skills` (plural),
the context block in `~/.config/opencode/AGENTS.md`; presence is that directory, never the bare
`~/.config`. (2) The roles picker discovers models with `opencode models`, one `provider/model`
per line; the parser keeps nested slashes and colons and drops anything with a space. (3) A
built-in fleet launch command `opencode --model %s` (bare `opencode` without a model), so a fleet
worker on OpenCode takes the custom launch path with the model in argv; no readiness banner,
`tui-idle` alone decides, and `launchcmd_opencode` / `readypattern_opencode` still override.
Alternatives: relying on OpenCode's fallback to `~/.claude/skills` rejected — it exists only when
Claude Code is installed and can be switched off by an environment variable; writing the block
into `~/.claude/CLAUDE.md` for it rejected — that file belongs to another harness.
Consequences: with Claude Code installed too, OpenCode sees our skills twice under the same names,
with the same text. The AGENTS.md our block creates ends OpenCode's fallback to
`~/.claude/CLAUDE.md`, so a human's own global rules for OpenCode belong in its AGENTS.md. The
facts come from OpenCode's documentation, not a live run: the launch command and the
`opencode models` format are to be confirmed on a machine with OpenCode.

## 2026-10-28 — a task's kind is required; a project is laid down with its subtasks; after orders the queue

Context: a live test in Devin CLI on a cheap model. The human asked for a project; the model went
through fraim, put down one ordinary card and wrote the project's breakdown into a folder of the
project of its own choosing. Three things allowed it: `task-new` defaulted to `kind: task`, so
missing the word `--master` cost nothing; the rules forbade making a master on one's own but said
nothing about the opposite mistake; and a project was laid down empty — its breakdown waited for
`/run-task`, so a model that had already split the work had no sanctioned place to put the split.
The board also had no queue: children were listed alphabetically with nothing saying what comes
first.
Decision: (1) `task-new` refuses without `--task`, `--master` or `--parent` (a child is always a
task); the refusal says how to choose and to ask the human one question when unsure. (2) A master
may bring its children in the same call: a `## Subtasks` section, one `### <slug> — <title>` block
per child with `What and why:`, `Done when:` and an optional `After:`. Every child is checked
(slug, both fields, no placeholder, not already on the board) before any card is written; the
section is removed from the master, since the cards are the breakdown; the project and its
children are one save point. /make-task proposes the breakdown for the human to approve and puts it
down in that call; /run-task still breaks down a master that came alone. (3) A child may carry
`after:` — siblings it waits for. In a `## Subtasks` block `After` may name only blocks above it,
and `--after` (with `--parent`) only existing children of that project, so a cycle cannot be
written through the verbs. A child waits while any card in its `after` is still open; `fraim tasks`
lists a project's children by dependency depth, marks a waiting one with what it waits for, and
names on the master line the ones nobody waits on; `task-seal` names them after closing a child,
and warns when a dropped card was waited on. `fraim tasks --json` carries `after`, `waiting_on`
and the master's `ready`.
Alternatives: a position number per child rejected — it needs a reorder verb and says nothing a
dependency does not; independent children are equal and the human picks. Inferring the kind from
the size of the request rejected — it is the agent deciding what N3 reserves for the human. Keeping
the breakdown as a list on the master rejected — a second copy of the board that goes stale with
the first closed child. A watchman finding for plan-like files outside `ai/` rejected for now —
heuristic, and the sanctioned place removes the reason to write them.
Consequences: every caller of `task-new` names the kind; existing cards are untouched (no `after`
means no wait). A cycle written by hand cannot hang the board: the depth passes are bounded.

## 2026-10-28 — fraim commit checks what it adds; the watchman checks the foundation's language

Context: the verbs check only the text they are handed. A foundation file edited by hand bypasses
them, and code comments are written by no verb at all — both still drifted into the operator's
language.
Decision: (1) `fraim commit` measures the lines the save point adds (changes against HEAD, new files
whole): the foundation files and `ai/**/*.md` as text, code files by their comments only — `#`,
`//`, `/* */`, `--`, `<!-- -->` by extension, found outside string literals. Strings are not
checked: the operator's messages live there in the operator's language. Other files (README, docs,
data) are not checked. A refusal names each file with its first offending line and commits nothing.
Old text is not re-checked, so a project with a non-English past can still commit. (2) The watchman
gets `check_language` (on by default): it measures the foundation, the open cards and the backlog
as they are now and reports every unit that is not English, by file, pointing to /prune — this
catches what was saved with plain git or not saved at all. The archive is history and is not read.
(3) /prune translates such text, meaning unchanged. (4) `lang_measure all` reports every failing
unit, not the first.
Alternatives: a git pre-commit hook rejected — it lives in one clone and the product is
harness- and machine-agnostic; checking whole files at commit time rejected — a project's old text
would block every save point; baselining old foundation text in the watchman rejected — it is what
the next session reads, so it is drift whatever its age; checking string literals rejected — they
hold the operator's locale by design.
Consequences: projects whose foundation is still partly in another language get an attention
finding until it is translated (this repository: the Russian entries of DECISIONS.md). Python
docstrings are string literals and are not seen.

## 2026-10-28 — the write verbs refuse text that is not English

Context: the rule «the project is English inside» (2026-10-27) lived only in instructions. Live
sessions showed that models talking to the human in Russian drift into Russian in the foundation
they write a minute later — decisions, pitfalls, cards — and nothing stopped them. The operator's
locale may be any language, so the rule cannot rely on one model's discipline.
Decision: (1) A new library `lang.sh` measures text deterministically, on bytes, with no locale:
a unit (paragraph, list item, table row, heading) is refused when more than a fifth of its letters
belong to a non-Latin script (Cyrillic, Greek, Hebrew, Arabic, Indic, CJK, Hangul…), or when it
carries three or more everyday function words of a Latin-script language (es, de, fr, it, pt, nl,
pl) or words with diacritics, and more of them than English function words. Quoted spans —
`code`, fenced blocks, «…», “…”, "…" — are not measured: that is where a name or the human's own
words in another language go. (2) Every verb that writes text into a project runs it before
writing: `decide` (title and body), `pitfall`, `arch` (body; the name with `--new`), `task-new`,
`task-seal` (result), `backlog-new`, `backlog-drop` (reason), `fraim commit` (message),
`investigate-seal` (findings.md). A refusal exits 2 and writes nothing. (3) The refusal is
addressed to the agent and is in English: what was refused, why, the offending line, and how to
fix it — a refusal in the operator's language would push the agent further into it. (4) The rule
is also stated up front: in the project AGENTS.md block, the machine context block and the opening
of `fraim brief`.
Alternatives: a config switch to turn the check off rejected — the owner's rule holds in every
project, and quoting is the way out of a false alarm; requiring a share of English function words
rejected — terse English (a template paragraph, a list of names) has none and was refused in
testing; checking whole texts rather than units rejected — a Russian paragraph inside the long
English findings template stayed under the threshold; language detection by a model or a library
rejected — non-deterministic and not POSIX shell.
Consequences: test fixtures that fed Russian text to the verbs were rewritten in English. Existing
Russian entries in old projects are untouched: only new text is checked, and `--supersedes` takes a
heading as a reference, unchecked. Mixed Latin-script languages beyond the seven listed pass the
word test; non-Latin scripts are caught whatever the language.

## 2026-10-27 — the product is English inside; Russian is only the operator's locale

Context: the owner's model — fraim is an English product, because agents work better in English; the
human talks to the agent in any language and uses fraim in the locale they set. An audit found
Russian far beyond the operator's messages: card headings checked by the verbs, text the CLI writes
into projects (migration card, backlog link, abandoned-investigation note, build journal, accepted
marker, worker brief, publish briefs, fraim.conf header), commit messages, ~565 lines of procedures
and ~300 lines of code comments. CONVENTIONS.md even required procedure text and commit messages in
Russian.
Decision: (1) Everything inside the product is English: code, comments, procedures, data formats,
everything written into a project or into git history, everything addressed to the agent. (2) Card
headings become `## What and why`, `## Done when`, `## Links`; backlog: `## Question`, `## Why it
matters`; `fraim upgrade` renames the old Russian headings in place (heading lines only). (3) Build
journals are written in English; `build_base_sha` still reads the old «- База:» line. (4) Russian
stays only as the operator's locale — messages, refusals, the watchman's verdict, `fraim help` — for
now hardcoded; it moves to a message catalog (`locale/ru`) together with the review of the
deterministic layer. (5) Project docs may stay Russian until a public release. This supersedes the
CONVENTIONS rule «procedure text, commit messages and user-facing CLI output in Russian». Procedures
and code comments are translated in the following commits.
Alternatives: translating the operator's messages now rejected — they move into a catalog first,
otherwise they are rewritten twice; keeping Russian card headings rejected — a data format in one
human language is part of the product, not a locale.

## 2026-10-27 — справочник глаголов — по ситуациям и по-английски для агента

Decision: таблица `vt_table` упорядочена по моменту сессии — начало, по ходу работы, в конце куска,
когда этого хочет человек, редкое — и у каждого глагола первой стоит ситуация («finished a coherent
piece → fraim commit»), а не команда. Агентские колонки и рамка `fraim brief` (заголовки, метка
конца) и таблица мастер-скилла — по-английски, как все инструкции агенту; краткая колонка для `fraim
help` и всё, что CLI говорит человеку, — по-русски.
Alternatives: словарь «команда → когда звать» отвергнут — агент в работе ищет от ситуации и
пролистывал весь список; русский текст для агента отвергнут — инструкции агенту везде на английском,
и мастер-скилл смешивал языки.

## 2026-10-27 — намерения вместо фраз; пустой открытый вход — отказ, а не зависание

Context: владелец заметил два изъяна вчерашней записи «агент узнаёт продукт…». Таблица «слова
человека» была списком русских реплик-образцов: она ломается на первой другой формулировке и на
любом другом языке. И глаголы, читающие текст со входа, вечно ждали конца потока, если вход открыт,
но пуст.
Decision: (1) `vt_phrases` заменена на `vt_intents` — таблицу намерений по-английски (отложить на
потом, завести проект, узнать, что запланировано, заняться задачей с доски, сохранить открытый
вопрос, отдать дешёвым моделям, вернуться после паузы, разобраться в непонятном, свести документы с
кодом) и правило: суди по намерению на любом языке; непонятно «сейчас» или «потом» — делай сейчас
или спроси. Процедуры /make-task, /run-task и /conductor переписаны так же. Пункт (2) записи «агент
узнаёт продукт…» в части фраз этим заменён, остальное в ней действует. (2) `verb_read_body` ждёт
только первый байт, до 3 с (FRAIM_BODY_WAIT, в десятых долях); пришедший текст дочитывается целиком;
нет текста — предупреждение и отказ с правильной формой вызова. Чтение идёт в фоне с явно переданным
дескриптором: асинхронная команда неинтерактивного shell иначе читает /dev/null.
Alternatives: оставить фразы и добавить английские отвергнуто — тот же хрупкий список, только
длиннее; флаг `--file` вместо входа отвергнут — не лечит зависание у того, кто всё равно зовёт без
флага.

## 2026-10-27 — агент узнаёт продукт из одной таблицы глаголов и из блока AGENTS.md

Context: владелец работает только словами — из CLI он набирал разве что `fraim upgrade`. Значит,
продукт должен знать агент. Мастер-скилл срабатывал только на вопросы «где проект стоит», и в
обычной сессии не загружался; список глаголов был написан руками дважды (`fraim help` и
мастер-скилл) и уже разошёлся — поэтому существующие `decide` и `pitfall` агенты забывали.
Decision: (1) единая таблица `vt_table` в `installer/lib/verbtable.sh` (группа, команда, кратко,
когда звать); из неё собираются список глаголов в начале `fraim brief`, агентская половина `fraim
help` и таблица глаголов мастер-скилла; рельс-тест требует, чтобы каждая команда таблицы была в
диспетчере. (2) `vt_phrases` — слова человека → процедура или глагол («запиши задачу», «заведи
проект», «возьми задачу X», «что в бэклоге», «отдай дешёвому»…); общая для блока AGENTS.md проекта и
мастер-скилла. (3) Блок AGENTS.md проекта (всегда загружен харнессом) говорит: начни с `fraim
brief`, ищи через `fraim find`, пиши фундамент глаголами, задачи и бэклог пополняет только человек,
в конце — открытые вопросы на его «да». (4) Мастер-скилл переписан: описание срабатывает на проект
под fraim, задачи, доску, бэклог, решения; внутри — слова человека, процедуры и сгенерированная
таблица глаголов. `fraim upgrade` обновляет блок в существующих проектах.
Alternatives: подсказка про дешёвого исполнителя в выводе `fraim tasks` отложена владельцем; хранить
таблицу фраз отдельно в каждом блоке отвергнуто — это та же двойная запись, что развела help и
скилл.

## 2026-10-27 — upgrade делит миграцию на механику и задачу миграции на доске

Decision: `fraim upgrade` (и шаг upgrade в `fraim clean`) сам делает всё вычислимое — заводит
`ai/backlog/`, переводит задачи старого формата в карточки, обновляет блок AGENTS.md — а то, что
требует суждения, ставит пунктами в одну карточку `fraim-migration` на доске: задачи без нужных
разделов и ARCHITECTURE.md без разделов «## » (без них `fraim arch` не работает). Пункты не
дублируются при повторном запуске. Как их доделать — раздел «Миграция формата» в /prune.
Alternatives: предупреждение в выводе upgrade отвергнуто — оно уезжает вверх экрана и забывается;
отдельная процедура миграции отвергнута — карточка на доске уже и есть способ, которым следующая
сессия узнаёт о работе.

## 2026-10-27 — фундамент читается целиком и пишется глаголами: brief, find, arch, перенос строк, автоперенос заменённых решений, бэклог

Context: обратная связь владельца. Агенты, даже сильные, читают фундамент первыми ~200 строками и
работают с третью карты, не зная об этом; grep возвращает строку без заголовка, а в DECISIONS абзацы
записаны строками по 900 знаков, которые инструменты чтения режут. Запись в фундамент велась руками
— запись не наверх, потерянный заголовок, решение без следа. Отдельно: открытые вопросы, которые
агент называет в конце сессии, пропадали вместе с чатом.
Decision: (1) `fraim brief` печатает весь фундамент одним выводом: сначала список глаголов (из
единой таблицы `verbtable.sh`), затем ARCHITECTURE, CONVENTIONS, решения в сжатом виде (заголовок,
Supersedes, абзац Decision), STACK, доску; строки переносятся на 100 знаков; в конце метка «показано
всё». (2) `fraim find КЛЮЧ…` ищет по фундаменту, архиву решений, задачам, бэклогу и расследованиям;
ключи через ИЛИ, без учёта регистра (в UTF-8 локали), по подстроке; морфологию не угадывает —
варианты на двух языках и основы слова подставляет агент; возвращает запись целиком с заголовком.
(3) `fraim arch "РАЗДЕЛ" [--new] [--in CONVENTIONS.md|STACK.md]` заменяет тело ровно одного раздела,
отказывает на неизвестное имя со списком существующих, на заголовки в теле и на DECISIONS.md;
работает с любыми `## `-разделами файла, поэтому миграции не требует. (4) Глаголы записи (decide,
pitfall, arch, task-new, backlog-new) переносят прозу на 100 знаков; таблицы, код и заголовки на
диске не трогаются; существующие файлы массово не переписываются — переносит вывод brief/find. (5)
`decide --supersedes`, совпавший ровно с одним заголовком, переносит ту запись целиком в
`ai/archive/decisions_log.md`; несколько совпадений — отказ до записи; ни одного — остаётся ссылкой.
(6) Бэклог `ai/backlog/<слаг>.md` — открытые вопросы, не задачи: `backlog-new`, `backlog-drop`,
`task-new --from`; пополняет только человек, агент в конце задачи перечисляет вопросы и спрашивает.
(7) Глаголы находят корень проекта вверх по каталогам. (8) Текст глаголов идёт через ENVIRON, а не
awk -v.
Alternatives: бюджет размера файлов фундамента отвергнут владельцем — универсально его не задать;
стемминг в CLI отвергнут — недетерминированно и зависит от языка; массовый перенос строк в
существующих файлах отвергнут — риск сломать таблицы и списки при нулевой пользе, раз агент читает
через brief; фиксированный список разделов для arch отвергнут — проекты после /onboard пишут карту
по-своему.
Consequences: процедуры читают фундамент через `fraim brief` и ищут через `fraim find`; /prune
больше не переносит заменённые решения руками, если замена записана через decide. Список глаголов в
`fraim help` и мастер-скилле пока пишется отдельно — сведение к `verbtable.sh` идёт следующим шагом.

## 2026-10-27 — задача — карточка с намерением, а не план; доска с мастер-задачами; revise/reconcile удалены
> Supersedes: 2026-09-09 «two modes» в части задачной церемонии (/make-task → /run-task → task-seal как передача плана)

Context: обратная связь владельца после месяцев живой работы. Работа идёт реактивно: агенту пишут задачу, он делает её в той же сессии и сохраняется глаголами. Задачная церемония несла фундаментальный изъян — в задачу закладывался контекст кода (пути, паттерны, reference scan, штамп провенанса), снимок начинал протухать в момент записи, и половина системы была машинерией вокруг протухания: stale-plan, plan-version, plan-retelling, blockers, /revise-task, /reconcile-task, plan-seal, гейты task-seal/reconcile-seal на result.md.
Decision: (1) задача — карточка `ai/tasks/<slug>.md`: frontmatter `kind` (task | master), `created`, необязательный `parent`; тело — заголовок, «Что и зачем», «Готово, когда», «Ссылки». Никакого контекста кода. (2) Статус — место файла: на доске открыта, в `ai/archive/tasks/` закрыта (глагол дописывает closed, outcome done|dropped, result, commit). (3) Мастер-задача — проект: тип задаётся явно словом человека (`--master`, `fraim task-master`), подзадачи ссылаются `parent`, вложенность в один уровень, «в работе» вычисляется по закрытым подзадачам, закрывает проект только человек. (4) Задачи ставит только человек; агент не предлагает превращать работу в задачу. (5) /run-task — обычная сессия на способной модели, контекст собирается свежим; дешёвый исполнитель — только воркер флота по брифу, который дирижёр пишет прямо перед раздачей (раздел «Воркер флота» в /run-task). (6) Удалены /revise-task, /reconcile-task, глаголы task-block, task-result, task-revise, plan-seal, reconcile-seal (отвечают одной фразой, куда делись), находки blocker, stale-plan, plan-version, plan-retelling, unsealed и их ключи конфига. (7) Новые глаголы: `fraim tasks [--json]`, `task-new СЛАГ [--master | --parent М]` с телом на stdin, `task-master`, `task-seal СЛАГ "ИТОГ" [--dropped]`. (8) `fraim upgrade` и чистка механически переводят задачи старого формата в карточки (Summary → заголовок, Goal+Why → «Что и зачем», Acceptance Criteria → «Готово, когда»; план — в `ai/archive/legacy-plans/`); что не разобралось — карточка `fraim-migration` для /prune.
Alternatives: статусы канбана (inbox / в работе / готово) отвергнуты — у обычной задачи «в работе» не бывает, она либо лежит, либо сделана; вычислять тип мастер-задачи по наличию детей отвергнуто — большая задача без детей выглядела бы обычной, а агент мог бы сам решить, что она «слишком большая»; вложенные папки вместо `parent` отвергнуты — ссылку можно перецепить, дерево остаётся плоским; подсказка про дешёвого исполнителя в выводе `fraim tasks` отложена владельцем.
Consequences: план «под пол» больше нигде не пишется, кроме брифа воркера. В проектах со старыми задачами сторож даёт находку shape (ai/tasks:старый-формат), и `fraim upgrade` / `fraim clean` переводят их. Инвариант 0.4 держит сторож по коммитам кода, а не гейт на result.md.

## 2026-09-15 — the fleet mode is retired: reactive work always, the conductor only on the human's request (supersedes 2026-09-09 «two modes»)

Context: feedback from real use. The project switch `mode = fleet` made every session in the project a conductor, and the conductor dispatched work that was cheaper to do in place — raising a worker for one task is pointless. At the same time the routing table («a feature was agreed → /make-task, then /run-task») kept pushing the agent into the task ceremony on its own. The owner named the two real reasons to conduct: (1) economy — a conductor on a strong model spends tokens on management while workers on a cheap model write the code, and it may still edit itself when that is cheaper than dispatching; (2) work that clearly splits into different directions. Both are the human's call.
Decision: (1) no project mode: the `mode` and `check_parallel_drift` config keys are removed, and with them the conductor section of AGENTS.md, the SessionStart hook, the watchman's «work going around the build» finding and the menu item. (2) `/conductor` and `/make-task` run only when the human asks; the agent neither starts nor suggests them. The machine routing table, the `fraim` skill, `/investigate`, `/orient`, `/onboard`, `/bootstrap` and the templates stop routing structural work to `/make-task`. (3) `fraim mode` stays only to remove the old mode's leftovers (the `mode` line, the conductor section, our hook — nothing else), and `fraim mode --hook` is a silent exit 0 so a leftover hook never breaks a session. (4) Waves, collect and the conductor's acceptance stay; the lower size floors (≥3 per wave, ≥2 paths) are removed — a single-subtask build on one cheap worker is legitimate. The ceilings (≤6 subtasks, ≤5 per wave, ≤3 waves, ≤10 paths) stay as warnings.
Alternatives: the agent suggesting a fleet in one line when it sees a fit rejected by the owner (initiative is the human's); letting the agent start economy delegation by itself rejected likewise; removing waves along with the mode rejected (already built and tested, and harmless when the human starts every build); dropping `fraim mode` outright rejected (every project switched before carries a hook that calls it at session start).
Consequences: MODES.md §2 becomes one mode plus two procedures; the conductor procedure is rewritten for the two cases and allows the conductor its own edits when they cost less than a dispatch, never inside paths already handed out. Existing projects keep working; running `fraim mode` in a formerly-fleet project cleans it up.

## 2026-09-09 — the whole acceptance is the conductor's, trunk write included (supersedes the entry below)

Context: the entry below split «приёмка» into the conductor's checking and the human's ratification, but left the human two things the owner did not want them to have — a command to type (`git merge --no-ff fraim/<build>`, plus `dispatch return`) and a `report.md` artefact to open. The owner's correction was direct: the human types no commands at all, the report belongs in the terminal output rather than a file, and the trunk write is the conductor's too — because a build nobody merged has not been checked against the tree it has to live in.
Decision: (1) `fraim dispatch accept СБОРКА` now also writes the trunk: one `--no-ff` merge of the build branch into the branch the project root is on, carrying the `fraim:` trailer. (2) The report is printed to stdout; `report.md` is gone. (3) `fraim dispatch return` is gone with it — the human's negative answer is words in the chat, and the conductor records it in the build journal's «Уроки дирижёра». (4) The trunk write is skipped, loudly and with exit 1, whenever the machine already knows something is wrong: a non-zero `build_check`, a build that changed nothing, unsaved work in the project's tree, a conflict, a detached HEAD or the root standing on the build branch itself. These are facts, not judgements, so no human is called for them. (5) `verb_undo` learns `-m 1` for merge commits, which is what makes `fraim undo <merge>` a working one-command rollback of a trunk write — and the conductor types that too. (6) MODES.md §4 flips from вариант A to вариант B for the fleet, and B5 gains the two mechanical conditions under which a judgement stop may stand AFTER an action: the undo costs one command typed by the agent, and the machine refuses to act on what it knows is wrong.
Alternatives: keeping the gate before the trunk write (вариант A) rejected — the argument for A was that a refusal costs unwinding N interleaved results, and `collect` had already made that false: the build enters the trunk as ONE merge commit; pushing after the merge rejected (a local merge is not publication — the copy off the machine stays a separate decision, BACKLOG §3); asking the human to confirm before the merge rejected (that is the command the owner explicitly does not want to type, and B4 — the harness already gates what it gates); keeping `report.md` as a machine-readable trail rejected (the journal already carries the trail, and the file was tokens spent on something read once).
Consequences: `build_list` has two states again (`не принята` / `принята, в стволе`). `dispatch accept` returns 0 in the trunk, 1 checked-but-not-merged, 2 refused. A fleet project should set `build_check`, because without it the acceptance merges having run nothing — the output says so, in as many words. The conductor must be on the trunk with a clean tree when it accepts, which is now part of the procedure.

## 2026-09-09 — приёмка дирижёра: acceptance is work and is delegated, ratification is judgement and is not

Context: one word, «приёмка», carried two different things, and the CLI stamped only the second — `build_accept` wrote a time and a HEAD, while everything that should have preceded it (verify every subtask against the tree, look at the build as a whole, run the project's own checks, tidy up the checkouts and workers the fleet created) was a list of commands somebody had to remember to run one at a time in a chat. What reached the human was N diffs plus the word «принято», which is the opposite of what MODES.md §5 promises. The owner's framing settled it: the conductor is the one who has seen what was handed out and what came back, so the checking is his; the human reads his report, and saying "this part is wrong" IS the human's acceptance.
Decision: (1) `fraim dispatch accept СБОРКА` becomes the CONDUCTOR's stage and does four things — refuses while any subtask is uncollected; verifies the assembled branch against the union of the plan's declared paths (naming files no subtask declared: the build's own foundation, or a leak); runs the project's own check via the new `build_check` config key in a throwaway checkout of the build branch; cleans up. (2) It writes `ai/builds/<id>/report.md` — the single artefact the human reads — with a machine-filled «Чем заняться» and a «Словами дирижёра» section the conductor fills before handing it over. Findings do not suppress the report (a red check is a result, not a reason to stay silent); they make the command exit non-zero. (3) Чистка removes only what the build itself created and only when provably redundant: a worker checkout goes when its commit is already an ancestor of the build branch, uncommitted work is a refusal rather than a `--force`, and the build's own workers are released through the environment's own per-worker verb. (4) `fraim dispatch return СБОРКА "причина"` records the human's negative answer in the build journal and clears the acceptance, so the conductor checks and reports again. (5) B5 is restated rather than weakened: acceptance is work and is delegated; ratification — «годится?» plus the trunk write — is judgement and stays with the human, and the gate still stands before the trunk write, which no verb performs.
Alternatives: leaving acceptance with the human as before rejected (it made the human do the conductor's checking, which is the cost the mode exists to remove); giving the conductor the trunk write too rejected (that is MODES.md §4 вариант B — the refusal then costs an unwind of N interleaved results, handed to the person least able to do it); a separate `review` verb next to a human `accept` rejected (two verbs for one stage, and the old `accept` would have stayed a stamp with nothing behind it); raising the six-subtask ceiling now that a conductor does the reading rejected and written down as a trap in MODES.md §5 — a report over interleaved results is a retelling (A5), and the ceiling is set by verifiability, not by who reads; a project check baked into the procedure text rejected (the test command is project configuration, C1 — hence `build_check`).
Consequences: `build_list` has three states (`не принята` / `принята дирижёром — отчёт ждёт человека` / `возвращена человеком`), and «принята» no longer means «готово». `dispatch accept` now exits 1 when the report has findings and 2 when it refuses, so callers must distinguish. A build with no `build_check` configured says so in the report instead of implying a green check. Worker branches are deliberately left alone: their commits are already in the build branch, and deleting a branch we did not create is exactly the "what not to touch" question B6 forbids passing to the user.

## 2026-09-09 — two modes, not three: reactive is the default, fleet is the switch

Context: `MODES.md` described three modes (reactive, task, parallel), but the task mode was never one: by the five-row test in MODES.md §1 it differs from reactive in nothing, and the `mode` config key never switched it on — `task` was literally "not parallel". The name promised authority the code did not implement, and the agent read it as licence to write a task for itself and then execute it in the same session.
Decision: `mode` takes `reactive` (default) and `fleet`. The task ceremony (`/make-task` → `/run-task` → `task-seal`) stays as a PROCEDURE inside the reactive mode — the way to hand work to someone who is not in this conversation — and writing a task for yourself to execute in the same session is now stated as forbidden in the AGENTS.md project block. The legacy values `task` and `parallel` are read as `reactive`/`fleet` (mode_canon in config.sh) but never written; `fraim mode task|parallel` still works and warns. Every "is the fleet on here" test goes through `mode_get`, so a legacy value cannot silently fall back to the default.
Alternatives: renaming without legacy aliases rejected (every installed project carries `mode = parallel` in ai/fraim.conf and would silently lose the mode); keeping `parallel` as the name rejected (the human switches on a fleet, not a property of the work, and `fraim fleet` already exists); dropping `/make-task` along with the mode rejected (the fleet worker IS a `/run-task`, and handing work to another session is a real need).
Consequences: MODES.md §2 is now two modes and keeps the old anchor `#2-три-режима` so existing links do not break; the conductor procedure says `fraim mode fleet`. The refusal class "chunks overlap, cannot split" is untouched by this and is the next piece of work (sequential waves + a collect verb).

## 2026-09-08 — onboarded: foundation derived from existing code

Foundation (ARCHITECTURE.md, CONVENTIONS.md) derived from the existing code: POSIX-shell CLI in installer/, 13 procedures in procedures/, plugin packaging, session traces in reports/. Ratified by the human; root docs (README, MODES, PRINCIPLES, DESIGN, AUDIT*, BACKLOG) treated as design input that may drift.
