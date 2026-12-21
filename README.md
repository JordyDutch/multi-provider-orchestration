# Multi-provider orchestration

A portable setup for combining Claude Code and OpenAI Codex with risk-based
model routing, focused opposite-provider review, bounded parallelism, and
verified global installation. It is Claude first: a Claude owner plans and
integrates, delegates by strength to save Claude tokens, and OpenAI models
review Claude work. Codex-led sessions remain supported.

The layout avoids loading the full baseline twice while remaining self-contained
for people who clone the repository before installing it.

## Layout

| Path | Purpose |
| --- | --- |
| `AGENTS.md` | Small clone bootstrap; tells an uninstalled agent where to find the portable baseline. |
| `CLAUDE.md` | Thin Claude entry point that imports the bootstrap. |
| `ORCHESTRATION.md` | Compatibility pointer for older links and copies. |
| `.agents/AGENTS.md` | Canonical portable baseline installed globally. |
| `.agents/ORCHESTRATION.md` | Short task router that selects only relevant playbooks. |
| `.agents/rules/` | On-demand routing, review, execution, setup, and Claude-native guidance. |
| `.claude/agents/` | Pinned Claude subagent types (`haiku-scout`, `sonnet-worker`, `opus-worker`, `fable-specialist`), installed to `~/.claude/agents/`. |
| `scripts/install-global.sh` | Idempotent installer for Codex, Claude, and the review and task helpers. |
| `scripts/refresh-global-setup.sh` | Safe once-per-day fast-forward, test, and reinstall refresh. |
| `scripts/claude-review.sh` | Focused read-only Opus 5.6 or Fable 5.2 review hand-off. |
| `scripts/claude-task.sh` | Scoped Claude execution, installed as `opus-task`, `fable-task`, `sonnet-task`, and `haiku-task`. |
| `scripts/sol-review.sh` | Shared read-only Codex helper, installed as `sol-review` and `astra-review`. |
| `scripts/test.sh` | Isolated portability, installer, and dispatch regression tests. |

### Discovery and provider-specific folders

`.agents/` is the canonical source directory. The root `AGENTS.md` remains the
entry point because Codex discovers instructions at the repository root and
along the path to the working directory, not automatically inside `.agents/`.
See [Codex instruction discovery](https://learn.chatgpt.com/docs/agent-configuration/agents-md#how-codex-discovers-guidance).

The files in `.agents/rules/` are explicitly selected by `ORCHESTRATION.md`.
This is a repository convention for on-demand guidance, not a universal native
rules loader. Installing them in `.claude/rules/` would load unscoped rules at
startup and defeat that selective loading.
See [Claude rules](https://code.claude.com/docs/en/memory#organize-rules-with-clauderules).

Add other extension directories only when they contain a real extension:

| Extension | Native location and format |
| --- | --- |
| Codex skills | `.agents/skills/<name>/SKILL.md`, with `name` and `description` frontmatter; user skills belong in `~/.agents/skills/`. |
| Claude skills and prompt commands | `.claude/skills/<name>/SKILL.md`; `.claude/commands/*.md` remains supported for existing commands. |
| Claude subagents | `.claude/agents/*.md`, with Claude-specific frontmatter. |
| Claude rules | `.claude/rules/*.md` for instructions intended for Claude's native rule loading. |

See [Codex skills](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills),
[Claude skills](https://code.claude.com/docs/en/skills), and
[Claude subagents](https://code.claude.com/docs/en/sub-agents).
This repository currently ships instruction modules and executable shell
helpers, plus pinned Claude subagent definitions in `.claude/agents/`; it has no
skills. Helpers stay in `scripts/`;
renaming a shell script into `commands/` does not register a prompt command.

## Install globally

The installer pins Opus 5.6 and Sonnet 5.6, which require Claude Code 2.1.354 or
newer. It does not check the CLI version, so run `claude update` first if yours
is older:

```sh
git clone https://github.com/JordyDutch/multi-provider-orchestration
cd multi-provider-orchestration
./scripts/install-global.sh
```

The installer:

- copies `.agents/AGENTS.md` to `~/.codex/AGENTS.md`;
- copies the router to `~/.codex/ORCHESTRATION.md` and rules to `~/.codex/rules/`;
- copies the pinned Claude agent types from `.claude/agents/` to
  `~/.claude/agents/`, preserving unrelated agents;
- installs `claude-review`, `fable-review`, `sol-review`, `astra-review`,
  `opus-task`, `fable-task`, `sonnet-task`, `haiku-task`, and
  `refresh-global-setup` under `~/.local/bin`;
- preserves existing `~/.claude/CLAUDE.md` content and adds exactly one
  `@~/.codex/AGENTS.md` import;
- pins `"advisorModel": "claude-fable-5-2"` in `~/.claude/settings.json` and
  replaces a bare `model` alias (`opus`, `sonnet`, `haiku`, or `fable`) or the
  superseded `claude-opus-5-5`, `claude-sonnet-5-5`, or `claude-fable-5-1` with
  its exact current ID, keeping every other setting, the file mode, and a symlinked
  file; before any write, settings that are not one JSON object return 65,
  missing `jq` returns 69, and an unpinned read-only file or directory returns 73;
- writes the Claude files under `CLAUDE_CONFIG_DIR` instead of `~/.claude`
  when that variable is set, and stops before any write if it is not an
  absolute path;
- backs up differing installed files (helper backups go to
  `~/.local/share/multi-provider-orchestration/helper-backups/`, off `PATH`)
  and verifies every copy byte-for-byte.

After installation, Codex loads the compact global baseline and then only the
repository-specific root instructions. Claude loads the same global baseline
through its import. The root bootstrap detects the marker already present in the
instruction chain and does not ask either engine to read `.agents/AGENTS.md`
again.

If the repository has just been cloned and is not installed yet, root
`AGENTS.md` and `CLAUDE.md` direct both engines to the local shared baseline.
That keeps the GitHub repository usable without a prior machine-level setup.

Installation succeeds only when a fresh login shell resolves every helper to
its installed path. If `~/.local/bin` is missing from `PATH`, another executable
shadows a helper, or the shell check fails, the installer exits with status 5.
Files have already been copied at that point. Fix `SHELL` or the shell's `PATH`
and rerun the installer; daily refresh records success only after this passes.
When `SHELL` is not exported, as in many agent and service shells, the check
uses the account's login shell from `getent passwd`.

Upgrades install the new router and `.agents/rules/` content together. An older
`~/.codex/playbooks/` directory is left intact for existing references; the new
router uses `~/.codex/rules/`. Differing baseline, router, and rule files are
backed up before replacement, and unrelated files are preserved.

The installed `rules/*.md` files are instruction modules selected by our router.
Codex also uses that directory for native command policies such as
`default.rules`, which use the separate Starlark `.rules` format. The installer
only copies the Markdown modules and preserves existing `.rules` files; it does
not change command permissions. See [Codex command rules](https://learn.chatgpt.com/docs/agent-configuration/rules).

## Daily refresh

Before the first non-trivial coding, configuration, or documentation change each
day, the installed agent runs:

```sh
refresh-global-setup
```

The helper accepts only the canonical GitHub HTTPS origin (with or without the
`.git` suffix), a clean fast-forward to `origin/main`, passing tests, and a verified reinstall. Dirty, divergent,
missing, or failing checkouts stop safely without overwriting user work.

## Model and reasoning routes

Opus 5.6 (`claude-opus-5-6`) at `high` owns Claude-led sessions with the Fable
advisor. Fable 5.2 (`claude-fable-5-2`) handles requested work, hard
diagnosis, architecture, and complex scopes. The owner delegates by strength to
save Claude tokens: Haiku search, Sonnet or Luna mechanical work, Sol bounded
implementation, Terra writing and visual QA. Sol and Astra review Claude work.
In Codex-led sessions, Astra owns orchestration and assigns work to Sol, Luna,
Terra, Haiku, Sonnet, Opus, and Fable, keeping the plan, integration, and final
judgement. The
canonical [model routing guide](.agents/rules/routing.md) contains model IDs, roles,
effort levels, escalation, access checks, and live sources. The baseline keeps
only the defaults needed for small tasks that do not load a playbook.

Codex routing uses GPT-6.3 Astra (`gpt-6.3-astra`), GPT-6.2 Sol (`gpt-6.2-sol`),
Luna, and Terra. Sol handles everyday and complex implementation at `high` and
difficult diagnosis at `xhigh`. Luna uses `low` for one mechanical pass or `medium` for batches. Table
counts, groups, and totals use Luna `medium` with a code or CLI calculation
whose command and output are returned for the owner to check.

GPT-6.1 Terra (`gpt-6.1-terra`) handles writing from supplied sources, image and
chart interpretation, visual QA, and bounded already-authorized browser,
desktop, or app tasks. Use `low` for simple writing or image inspection and
`medium` for multiple sources/screens or multi-step work. The
[Terra guide](.agents/rules/terra.md) covers launch examples and tool checks:
verify actual worker capabilities and permissions, prefer supported connectors,
and observe the requested final state. File sandboxes do not constrain app
connectors. The CLI route covers writing and static images; live app tasks use
an equipped native worker or owner. Screenshot-only QA does not replace code
or security review. The CLI route requires Codex CLI 0.159.0 or newer; see
[Codex models](https://learn.chatgpt.com/docs/models). Availability does not prove
browser/app access or comparative performance or cost savings.

Use Fable early for architecture input, difficult diagnosis, or complex
execution when its capability fits, without first requiring a failed Opus or
Sol attempt.

Choose a specialist after a cheap scope check only with a known scope,
sufficient capability, decisive checks, and expected net savings. Keep unclear
work with the strong owner; use the owner or shell for tiny deterministic work.
Set both the live-verified model and effort in the actual worker spawn, with
fresh compact context where supported. Naming Sol, Luna, or Terra
in instructions does not change the runtime model. Consider Opus for
frontend/UX before authoring and return unexpected behavioral or security
questions to the owner. The owner integrates the result and final checks.

The [review guide](.agents/rules/reviews.md) determines whether a review is
needed and selects its provider and effort by authorship and risk. A change
spanning many files does not require review solely because of its size.

The installer adds instructions and helpers without changing `config.toml`,
existing tasks, or remote hosts. Routing is instruction-guided; there is no
automatic dispatcher or guaranteed cost saving. A smaller model can still use
more tokens if it receives excess context or causes repeated work.

### Assign specialist work

The [delegation guide](.agents/rules/delegation.md) describes the brief, launch,
and return contract. Astra launches native Codex workers with explicit model
and effort: Sol `high` for implementation (`xhigh` for difficult diagnosis), or
Luna `low` for mechanical work (`medium` for batches), or Terra `low`/`medium`
for the writing, visual, and supported app scopes above. Use a fresh compact brief
where supported. Unconfigured workers can inherit the parent's model. A Claude-led owner
can assign the same Codex specialists through installed `codex exec`, with explicit model, effort, working directory, and sandbox. The
delegation guide gives the exact CLI route and compact catalog preflight. Start
read-only; use `workspace-write` only for already-authorized local edits in
isolated or non-overlapping paths. Capture the first run's exit status, result,
and runtime model/effort. A model name in the brief alone does not route it.

For Claude assignments, the task helpers pin Opus 5.6 or Fable 5.2 at `high`
effort, Sonnet 5.6 (`claude-sonnet-5-6`) at `low` for mechanical work
(`medium` for batches), or Haiku 5.5 (`claude-haiku-5-5`) at `low` for
read-only search and extraction, and use the existing Claude subscription login.
Add `--advisor` to let the worker consult the pinned Fable 5.2 advisor. The
helper first confirms locally, under the same restricted and managed settings,
that Fable 5.2 is available, and stops before inference otherwise:

```sh
opus-task /path/to/worktree /path/to/brief.md
fable-task --effort high /path/to/worktree /path/to/brief.md
sonnet-task --effort medium /path/to/worktree /path/to/brief.md
haiku-task /path/to/worktree /path/to/brief.md
haiku-task --advisor /path/to/worktree /path/to/brief.md
opus-task --edit /path/to/worktree /path/to/brief.md
```

Put the goal, exact read/write paths, acceptance checks, and constraints in the
brief. Each helper starts a fresh session, defaults to read-only, and enables
file edits only with `--edit` for work the user already authorized. Give writers
isolated worktrees or non-overlapping paths. Choose a narrow working directory
containing only the relevant repository material; paths in the brief are
instructions, not a per-file access boundary.
Claude's built-in and user-level startup context can still load; the helpers
do not copy the owner's conversation history. The brief names the calling
owner, and the helper tells the worker to return decisions to that owner.

Example brief for a bounded code task; adapt the paths and command to the repository:

```markdown
Owner: Astra. Worker: Opus via `opus-task --edit`. No nested delegation.
Goal: Return 400 instead of 500 when `/api/orders` receives an invalid date.
Read: src/api/orders.ts, src/lib/dates.ts, tests/api/orders.test.ts
Write: src/api/orders.ts, tests/api/orders.test.ts
Acceptance (Astra runs): npm test -- tests/api/orders.test.ts
Constraints: preserve unrelated files and the existing response shape.
Return: changed files, checks actually performed, blockers, decisions for Astra.
```

Opus 5.6 and Sonnet 5.6 require Claude Code 2.1.354 or newer, Haiku 5.5 requires
2.1.293 or newer, and Fable 5.2 (task helper, subagent, and advisor) requires 2.1.321
or newer; see the
[Claude model configuration](https://code.claude.com/docs/en/model-config).
Run `claude update` if your CLI is older. Haiku handles read-only search and
extraction, never counts or totals; Sonnet handles bounded mechanical support;
Sol or Opus handles behavioral judgement and the entry owner retains
architecture and integration decisions.

Requires `jq` and a Claude CLI supporting restricted mode and the necessary
permission flags. Helpers expose file tools only, with no shell, MCP, or nested
agents. The entry owner runs tests and authorized Git operations. They check the returned runtime
model and fail on missing capabilities, authentication errors, permission
denials, or mismatched results without substituting another model. A failed
run retains a private result file for diagnosis; an editing task can leave
partial changes to inspect. Independent review remains
separate and follows the implementation author and risk.

### Claude-native workers and advisor

Claude Code runs native subagents and workflow agents on the session's main
model unless a model is chosen for each one, and forks always reuse it. An
Opus-led session therefore stays on Opus unless routing is explicit. The
installer adds four pinned agent types to `~/.claude/agents/`:

| Agent type | Pinned model and effort | Use |
| --- | --- | --- |
| `haiku-scout` | `claude-haiku-5-5`, low | Read-only search, inventory, extraction |
| `sonnet-worker` | `claude-sonnet-5-6`, medium | Mechanical edits and batches |
| `opus-worker` | `claude-opus-5-6`, high | Scoped behavioral code, tests, frontend/UX |
| `fable-specialist` | `claude-fable-5-2`, high | Architecture input, hard diagnosis, long complex scopes |

Claude Code reloads changed definitions, but a session that started before
`~/.claude/agents/` existed needs a restart. Spawn them by agent type without a
`model` override; the Agent tool's `model` parameter accepts only aliases. In
workflow scripts, pass an exact model ID and effort to every `agent()` call.
For work the routing guide or the user assigns to Fable, hand off to
`fable-specialist` or `fable-task`, or start a fresh Fable 5.2 session. The [Fable guide](.agents/rules/fable.md)
covers its effort levels, brief style, orchestration behavior, and limits.

The [advisor](https://code.claude.com/docs/en/advisor) lets the working model
consult a stronger model at decision points. The installer pins Fable 5.2 in
`~/.claude/settings.json` and restores it whenever the installer runs again:

```json
{ "advisorModel": "claude-fable-5-2" }
```

Fable 5.2 can advise every Claude main model, and subagents inherit it. An Opus
5.6 or Sonnet 5.6 entry session plus the Fable advisor keeps routine turns on
the cheaper model. Each advisor call reads the caller's full context at Fable
rates. The [Claude-native guide](.agents/rules/claude-native.md) covers
resolution order, pairing limits, variables that disable the advisor, and
runtime verification.

## Task completion

The shared baseline calls for completing the authorized outcome, including
verification and fixing defects caused by the change. Routine local steps use
existing authorization. Missing information that materially affects the result
or work outside the authorized scope still calls for user input; Git permissions
and the daily refresh gate remain explicit boundaries.

Required checks still run. After they pass, additional checks need a reason:
new changes, failures, or unresolved risk. This keeps verification proportionate
while preserving the separate review requirements.

This layout follows the contextual guidance and completion principles in
[OpenAI's skills and prompts article](https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra).

## Vendor into one repository

Copy the bootstrap plus the entire `.agents` directory so the destination remains
self-contained:

```sh
cp AGENTS.md CLAUDE.md ORCHESTRATION.md /path/to/repo/
mkdir -p /path/to/repo/.agents
cp -R .agents/. /path/to/repo/.agents/
mkdir -p /path/to/repo/scripts
cp scripts/claude-review.sh scripts/sol-review.sh /path/to/repo/scripts/
cp scripts/sol-review.sh /path/to/repo/scripts/astra-review
cp scripts/claude-task.sh /path/to/repo/scripts/opus-task
cp scripts/claude-task.sh /path/to/repo/scripts/fable-task
cp scripts/claude-task.sh /path/to/repo/scripts/sonnet-task
cp scripts/claude-task.sh /path/to/repo/scripts/haiku-task
chmod +x /path/to/repo/scripts/claude-review.sh \
  /path/to/repo/scripts/sol-review.sh /path/to/repo/scripts/astra-review \
  /path/to/repo/scripts/opus-task /path/to/repo/scripts/fable-task \
  /path/to/repo/scripts/sonnet-task /path/to/repo/scripts/haiku-task
mkdir -p /path/to/repo/.claude/agents
cp .claude/agents/*.md /path/to/repo/.claude/agents/
```

Add stack, architecture, conventions, and exact verification commands under
`## This repo` in the copied root `AGENTS.md`.

Older repositories that contain a complete historical baseline in their root
`AGENTS.md` continue to work, but will still load that copy after the global
baseline. Migrate them to the small bootstrap layout when convenient; the global
installer never rewrites arbitrary repositories.

## Focused reviews

`claude-review` pins `claude-opus-5-6` at `high` effort. Older Opus IDs and
unpinned aliases are rejected. `fable-review` keeps `claude-fable-5-2` at `xhigh`.
The exact Opus ID follows [Anthropic's migration guide](https://platform.claude.com/docs/en/models/opus-5-6/migration-guide).
Opus 5.6 requires Claude Code 2.1.354 or newer and Fable 5.2 requires 2.1.321
or newer. Run `claude update` before using
the helper if your CLI is older. Opus 5.6 also needs 30-day data retention, which
Opus 5.5 did not.

A normal review fails closed only when its selected scope has no tracked or
untracked changes:

```sh
claude-review "Review the changed behavior and missing tests."
fable-review "Review this cross-cutting change."
SOL_REVIEW_EFFORT=high sol-review "Review this bounded Claude-authored change."
sol-review "Review this complex change and its missing tests."
ASTRA_REVIEW_EFFORT=xhigh astra-review "Review this critical Claude-authored change."
```

For an intentional clean-tree audit, opt in explicitly:

```sh
CLAUDE_REVIEW_MODE=audit claude-review "Audit only the named files."
SOL_REVIEW_MODE=audit sol-review "Audit only the named files."
ASTRA_REVIEW_MODE=audit astra-review "Audit only the named files."
```

Limit evidence to one relative file or directory when unrelated work exists:

```sh
CLAUDE_REVIEW_DIFF_PATH=src/auth claude-review "Review this path only."
SOL_REVIEW_DIFF_PATH=src/auth sol-review "Review this path only."
ASTRA_REVIEW_DIFF_PATH=src/auth astra-review "Review this path only."
```

The Claude wrapper sends one combined `git diff HEAD` (or both the staged diff
and current working-copy delta before the first commit) and explicitly lists
untracked paths, even when Git is configured to hide them. It requires restricted
mode, exposes only `Read`, `Grep`, and `Glob`, and disables MCP, slash commands,
and session persistence. Requires `jq`; missing safety flags fail before
inference. Dynamic prompt-cache separation remains an optional optimization.
The wrapper prints only a successful JSON result with no permission denials and
the exact requested runtime model. Failures preserve the exit status and retain
a private result file for diagnosis, without printing raw authentication data.
Both wrappers reject absolute paths and parent traversal, and
fail before a model call when diff-plus-status evidence exceeds 200,000 bytes.
Prefer a path scope; raise
`CLAUDE_REVIEW_MAX_DIFF_BYTES`, `SOL_REVIEW_MAX_DIFF_BYTES`, or
`ASTRA_REVIEW_MAX_DIFF_BYTES` only explicitly. `astra-review` pins `gpt-6.3-astra`
at high and reads only `ASTRA_REVIEW_*` settings; it never automatically falls
back to Sol. Use `ASTRA_REVIEW_EFFORT=xhigh` for critical Claude-authored work,
or `max` only for the hardest unresolved judgement. `sol-review` pins
`gpt-6.2-sol` at xhigh by default for complex Claude-code reviews; set
`SOL_REVIEW_EFFORT=high` for normal bounded changes. It reads only
`SOL_REVIEW_*`; `SOL_REVIEW_MODEL` must be `gpt-6.2-sol` when set. To request
Astra, call `astra-review` explicitly; a Sol model override can no longer select
another model. Both helpers retain the calling orchestrator as owner.
Both Codex routes reject unknown executable names. All review helpers reject
efforts outside low/medium/high/xhigh/max; `ultra` is not allowed in review hand-offs.

Run Claude helpers outside the Codex filesystem/process sandbox. They preflight
authentication themselves, so a separate `claude auth status` immediately before
the review is unnecessary. A sandbox-only `loggedIn: false` must be rechecked in
host context before asking the user to sign in. Claude's final text is buffered;
silence while its process lives is not a hang and must not trigger a duplicate.

Use the [review guide](.agents/rules/reviews.md) to decide when these helpers
are needed and which route fits the change. Helper availability alone does not
require a review.

## Verify changes

```sh
./scripts/test.sh
git diff --check
```

Model names, access, and effort levels are volatile. Recheck the official sources
and compact live CLI catalogs before changing pinned routes.

## Practical calibration

Use the [small calibration record](docs/model-calibration.md) for representative
tasks as they arise. Start with one real edit and a decisive owner-run check;
compare at most two routes when a routing decision needs evidence. Record
correctness, scope, rework, elapsed time, and observed runtime settings. The
initial isolated edit check is recorded there; it supports the handoff flow,
without ranking the models from one sample.
