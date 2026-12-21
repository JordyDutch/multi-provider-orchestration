# Claude-native routing

Read this guide in Claude-led sessions before spawning native subagents or
workflow agents.

## Why workers stay on the main model

Claude Code runs a native worker on the session's main model unless a model is
chosen for it, and forks always reuse that model. Without explicit routing, an
Opus- or Fable-led session runs every worker on its own model, including
`general-purpose` and untyped Agent calls; do not use those for delegated work.

For a non-fork worker, the first match wins: the `model` passed at spawn, the
`model` in its agent definition (`inherit` is the main model),
`CLAUDE_CODE_SUBAGENT_MODEL`, then the main model. Leave
`CLAUDE_CODE_SUBAGENT_MODEL_FORCE` and `CLAUDE_CODE_WORKFLOW_SUBAGENT_MODEL`
unset; either one can override a worker's own model. `CLAUDE_CODE_EFFORT_LEVEL`
overrides every effort pin. See
[subagent models](https://code.claude.com/docs/en/sub-agents#choose-a-model)
and [model aliases](https://code.claude.com/docs/en/model-config#model-aliases).

## Pinned agent types

The installer copies these definitions from `.claude/agents/` to
`~/.claude/agents/`, or to `$CLAUDE_CONFIG_DIR/agents/` when that variable is
set. Claude Code reloads changed definitions within seconds;
restart a session that started before that directory existed.

| Agent type | Model and effort | Use |
| --- | --- | --- |
| `haiku-scout` | `claude-haiku-5-5`, low | Read-only search, inventory, extraction, classification |
| `sonnet-worker` | `claude-sonnet-5-6`, medium | Mechanical edits and batches with a decisive check |
| `opus-worker` | `claude-opus-5-6`, high | Scoped behavioral code, tests, frontend/UX |
| `fable-specialist` | `claude-fable-5-2`, high | Architecture input, hard diagnosis, complex work |

Spawn them by `subagent_type` and omit the Agent tool's `model`; a passed model
overrides the pin. That parameter accepts only aliases, so use it only after
confirming the alias target. The Agent tool's `effort` overrides the pinned
effort for one call, such as `sonnet-worker` at low for a single pass. In
workflow scripts, give every `agent()` call an exact model ID such as
`claude-haiku-5-5` plus `effort`, or a pinned `agentType`. Choose a worker with
[routing.md](routing.md) and brief it with [delegation.md](delegation.md).
Haiku miscounted lines in a probe; route counts and totals to a command.

## Decision points

Opus 5.6 owns Claude-led sessions under [routing.md](routing.md). Consult
`fable-specialist`, or `fable-task` from a shell, when a decision needs a
stronger model:

- before fixing an approach that is costly to reverse;
- when an error recurs or evidence conflicts;
- before reporting a long or high-risk task complete.

A specialist sees only its brief, not the conversation. Give it the question,
the options already ruled out, the evidence, and the paths to read; ask for a
recommendation and what would change it. Skip it on short or routine tasks. The
owner decides, and advice never replaces a review required by
[reviews.md](reviews.md). For work the user assigns to Fable as owner, start a
fresh `/model claude-fable-5-2` session; see [fable.md](fable.md).

This replaces the Claude Code advisor, which Anthropic
[deprecated](https://code.claude.com/docs/en/advisor): it turns off on
January 5, 2027 for subscriptions and Console accounts. The installer no longer
sets `advisorModel` and removes the exact Fable pin that earlier installs wrote.
Another value, such as the alias `fable`, stays the user's choice; keeping the
advisor after that date also needs `CLAUDE_CODE_ENABLE_DEPRECATED_ADVISOR=1`.
The task helpers reject `--advisor`.

## Verify

Confirm the runtime model on the first meaningful task: the `modelUsage` keys
of a `claude -p --output-format json` result, or the worker's report of the
model ID in its own system prompt. A requested model is not proof of use.
