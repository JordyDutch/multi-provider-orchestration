# Installation and setup

Read this guide for global installation, daily refresh, portable repository use,
or setup troubleshooting.

## Global installation

From the cloned checkout, run:

```sh
./scripts/install-global.sh
```

The installer copies the canonical baseline and router from `.agents/` into
`~/.codex`, copies `.agents/rules/` into `~/.codex/rules/`, copies the pinned
Claude agent types from `.claude/agents/` into `~/.claude/agents/`, installs
the review, task, and refresh helpers under `~/.local/bin`, adds exactly one
`@~/.codex/AGENTS.md` import to `~/.claude/CLAUDE.md`, and updates model pins
in an existing `~/.claude/settings.json`. It preserves existing Claude-only
instructions, unrelated agents, and other settings, backs up differing
installed files (helper backups go off `PATH` to
`~/.local/share/multi-provider-orchestration/`), and verifies all copies
byte-for-byte. It requires `jq`. Claude Code reloads changed agent types;
restart a session that started before `~/.claude/agents/` existed.
When `CLAUDE_CONFIG_DIR` is set, the Claude files go under that absolute path
instead of `~/.claude`; a relative path stops the installer before any write.

Fresh-shell verification must resolve every helper to its installed path.
Missing or shadowed helpers and shell failures return status 5 after files are
copied. Fix `SHELL` or its `PATH` and rerun; refresh preserves its previous
success stamp until all checks pass. An unexported `SHELL` falls back to the
login shell from `getent passwd`.

Older `~/.codex/playbooks/` files are preserved for existing references. The new
router selects `~/.codex/rules/`; unrelated installed files remain untouched.
These `*.md` instruction modules are distinct from Codex's native `*.rules`
command policies in the same directory. Existing command policies, including
`default.rules`, are preserved; installation does not change command permissions.

The root `AGENTS.md` remains a small repository bootstrap. A fresh clone that has
not been installed reads `.agents/AGENTS.md`; an installed session already
contains its marker and does not reread it. This preserves clone portability
without loading the full baseline twice.

## Daily refresh

Before the first non-trivial code, configuration, or documentation edit each
local day, run:

```sh
refresh-global-setup
```

The helper accepts only the canonical GitHub origin, a clean fast-forward to
`origin/main`, passing tests, and a verified reinstall before writing its daily
success stamp. Dirty, divergent, missing, or failing checkouts are safe blockers;
never overwrite them automatically.

## Portable repository copy

To vendor this setup without requiring a prior global install, copy the root
bootstrap files, the complete `.agents/` directory, and optional local helpers:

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

Add repository-specific rules under `## This repo` in the destination root
`AGENTS.md`. Never replace unrelated user instructions during installation.

## Defaults

Claude-led work is the default: start Claude Code 2.1.354 or newer on
Opus 5.6 at high effort, hand hard decisions to `fable-specialist`, and use
`sol-review` or `astra-review` for reviews:

```sh
claude --model claude-opus-5-6 --effort high
```

For Codex-led orchestration, use Astra as the entry owner after verifying access:

```toml
model = "gpt-6.3-astra"
model_reasoning_effort = "high"
```

Use `high` normally and `xhigh` for a decisive hard stage. Sol handles Codex-led
execution, Luna mechanical work, and Terra writing, visuals, and bounded app
tasks through [terra.md](terra.md). Either owner may assign the Claude routes.
Launch routes live in [delegation.md](delegation.md).

The installer adds `opus-task`, `fable-task`, `sonnet-task`, and `haiku-task`
for scoped Claude assignments, alongside the independent review helpers. It
does not change `config.toml`, existing tasks, or other machines. The model
picker or explicit CLI model selects the entry session. For a worker, select its live-verified
model and effort in the actual spawn; instructions alone cannot switch models.
There is no automatic dispatch or cost guarantee. Smaller models may use more
tokens if context or repeated work grows; keep hand-offs compact. The task helpers
require a Claude CLI with restricted mode and the supported permission flags,
plus `jq`. They use the existing subscription login and fail closed when a
required capability is missing. Their default is read-only; `--edit` enables
file edits in the assigned working directory, with tests and Git left to the
entry owner.

In an existing `~/.claude/settings.json` the installer replaces a bare `model`
alias (`opus`, `sonnet`, `haiku`, or `fable`) or a superseded
`claude-opus-5-5`, `claude-sonnet-5-5`, or `claude-fable-5-1` with its exact
current ID. It removes the `advisorModel` earlier installs pinned; see
[claude-native.md](claude-native.md). It keeps other keys, the file mode, and a
symlinked file, and backs up a file it changes. Before any write, settings that
are not one JSON object return 65, missing `jq` returns 69, and an unpinned
read-only file or directory returns 73.
