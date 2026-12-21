# Model routing

Select the owner, models, and effort here.

## Availability

Verify Codex availability before the first hand-off, review, or retry.

```sh
codex debug models | jq -r '
  .models[]
  | select(
      .slug == "gpt-6.3-astra"
      or .slug == "gpt-6.2-sol"
      or .slug == "gpt-6-luna"
      or .slug == "gpt-6.1-terra"
    )
  | [
      .slug,
      ("default=" + .default_reasoning_level),
      ("efforts=" + ([.supported_reasoning_levels[].effort] | join(",")))
    ]
  | @tsv
'
```

Catalog presence and login do not prove access; confirm the first meaningful
routed task. If Astra cannot own it, report that and fall back once to Sol high/xhigh only when adequate; otherwise stop
the affected scope. Never silently substitute models. Use supported effort only.

## Current roles

Claude first: Claude owns; workers of either provider execute by strength and
to save Claude tokens; Codex models review Claude work.

| Role | Model | Starting effort | Use |
| --- | --- | --- | --- |
| Claude owner | Opus 5.6 (`claude-opus-5-6`) | `high` | Default Claude-led owner: planning, implementation, frontend/UX, integration; hard decisions to `fable-specialist` |
| Claude hard-problem specialist | Fable 5.2 (`claude-fable-5-2`) | `high` | On request, hard diagnosis, architecture, complex scopes, cross-cutting reviews of Codex work; [fable.md](fable.md) |
| Claude efficient | Sonnet 5.6 (`claude-sonnet-5-6`) | `low` | Mechanical edits via `sonnet-task` or the medium-pinned `sonnet-worker`; medium for batches |
| Claude fast | Haiku 5.5 (`claude-haiku-5-5`) | `low` | Read-only search and extraction via `haiku-scout` or `haiku-task`; no tallies |
| Codex owner | GPT-6.3 Astra (`gpt-6.3-astra`) | `high` | Codex-led planning and integration; critical reviews of Claude work |
| Codex implementation specialist | GPT-6.2 Sol (`gpt-6.2-sol`) | `high` | Reviews Claude work via `sol-review`; scoped implementation |
| Codex efficient | GPT-6 Luna (`gpt-6-luna`) | `low` | Mechanical and extraction work |
| Codex writing/visual/app specialist | GPT-6.1 Terra (`gpt-6.1-terra`) | `low` | Writing, visual QA, bounded app work; [terra.md](terra.md) |

Use the lowest sufficient effort and never bare or `latest` Claude aliases.
Pin workers with [claude-native.md](claude-native.md).

## Choose by consequence

| Work | Owner or worker | Review |
| --- | --- | --- |
| Deterministic inventory, extraction, formatting, transformation, or mechanical edit | Haiku low for read-only search; Sonnet low/medium or Luna low/medium for edits and batches; Sol medium for bounded judgement. Either entry owner may choose by fit and savings | None when checks are decisive |
| Normal scoped behavior change | Opus high or Sol high by fit and token savings; current entry owner integrates | Review provider follows the implementation author when behavior, unfamiliarity, or uncertainty warrants it; use `reviews.md` |
| Substantial multi-file work | Opus owns Claude-led work; Astra owns Codex-led work; workers of either provider execute named scopes | Apply the risk triggers in `reviews.md`; size alone does not require review |
| Hardest cross-system work, hard diagnosis, or conflicting evidence | Fable high (xhigh for the unresolved question) or Astra high in Codex-led work | Independent second opinion |
| Security, auth, permissions, funds, destructive change, data loss, migration, costly architecture | Fable or Astra xhigh; max only for the hardest remaining judgement | Mandatory strongest suitable opposite-provider review |
| Large task with truly independent workstreams | Entry owner; bounded workers, or ultra only when supported | Owner synthesis plus risk-appropriate review |

For counts, groups, or totals, run code or CLI tools and return command and
output (Luna medium when Codex-led). Never tally mentally; the owner checks.

`Bounded` means named scope, decisive checks, and resolved architecture and
integration. Promote difficult diagnosis to Fable high (Sol xhigh when
Codex-led); the owner decides architecture and integrates.

Delegate with known scope, sufficient capability, decisive checks, and expected
net savings; otherwise keep the owner. Mandatory reviews still apply. Either owner
may assign any listed worker by strength; delegation is offered, never forced
per step. Review follows the author's provider. A hand-off never transfers
ownership. Keep tiny work with the owner.

Launch workers using [delegation.md](delegation.md) with live-verified model
and effort and fresh compact context where supported. Instructions do not
switch models. If routing is unavailable, report it and retain the scope.
Never silently substitute or inherit owner effort.

## Effort

- `low`: single-pass support by Luna, Haiku, Sonnet, or Terra writing/inspection.
- `medium`: Sol bounded judgement, Luna/Sonnet batches, Terra multi-source/step work.
- `high`: Opus/Sol implementation, multi-file tradeoffs, or orchestration.
- `xhigh`: difficult diagnosis, security, or ambiguous design; use on the small
  decisive stage.
- `max`: hardest remaining single-agent judgement, never a default.
- `ultra`: top-level multi-agent work only; never nest it.

Review routes in `reviews.md` choose effort separately by authorship and risk.

For Luna planning or judgement,
use Sol medium for bounded analysis or Sol high for implementation.
Sol returns out-of-scope architecture and
integration decisions to the calling owner.

## Live sources

- OpenAI model guidance: `https://developers.openai.com/api/docs/guides/latest-model`
- GPT-6.2 Sol: `https://developers.openai.com/api/docs/models/gpt-6.2-sol`
- Codex models: `https://learn.chatgpt.com/docs/models`
- Codex CLI commands: `https://learn.chatgpt.com/docs/developer-commands?surface=cli`
- Codex subagents: `https://learn.chatgpt.com/docs/agent-configuration/subagents`
- Claude models: `https://platform.claude.com/docs/en/models/overview`
