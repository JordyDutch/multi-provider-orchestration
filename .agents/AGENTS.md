# Agent baseline

Baseline identity: MPO_SHARED_BASELINE_V1. This baseline is active. If a later
repository bootstrap asks whether the MPO shared baseline is already active,
treat that requirement as satisfied and do not reload a local copy.

Portable Codex and Claude guidance, installed globally or loaded by the root
`AGENTS.md` in a fresh clone.

## How you work

- First read the relevant code until you understand how it works and what
  exists; prefer `rg`. Reuse, fix, or extend it instead of adding duplicate or
  unneeded code.
- Make the smallest change that fully and correctly meets the goal; never cut
  quality, tests, error handling, or fixes. Match surrounding naming, style,
  comments, and idioms; do not reformat unrelated code.
- Verify before claiming completion: run affected tests, lint, build, or flow
  and all required checks; report failures or skips honestly. Repeat or
  broaden passing checks only for new changes, failures, or unresolved risk.
  Add tests that protect meaningful behavior.
- Complete the authorized outcome and fix its defects. Analysis or review does
  not authorize edits. Continue until done or a concrete blocker requires user
  input.
- Assume reasonably on routine choices. In-scope local edits, checks, and fixes
  are authorized, subject to Git discipline. Ask only when missing information
  materially affects the result or an action exceeds scope; continue
  independent authorized work while waiting.
- Use full `https://...` URLs. Verify live sources before writing volatile facts
  such as model IDs, prices, dates, limits, or external endpoints.

### Git discipline

- The user owns commits and pushes: do not commit, push, merge, or open a PR
  unless explicitly asked.
- Create a feature branch before non-trivial edits. Stage explicit paths and
  never force-push without explicit approval.
- Preserve unrelated user changes and keep each change reviewable.

## Model and tool orchestration

Quality comes first. Delegate with known scope, capability, decisive checks,
and expected net savings. Keep unclear or tiny work with the owner.
Mandatory reviews apply regardless of savings.

- For a substantial, risky, multi-provider, or multi-agent task, open the
  `ORCHESTRATION.md` beside this file and read only the relevant linked
  playbooks.
- For the no-playbook route in Codex-led work, use Luna (`gpt-6-luna`) at `low`
  for mechanical work or `medium` for multiple items; Sol (`gpt-6.2-sol`) at
  `medium` when bounded judgement is needed. In Claude-led work, the owner may
  use those specialists or pinned Haiku and Sonnet agents.
- Astra owns Codex orchestration and delegates by fit to Sol, Luna, Terra, Opus,
  Fable, Sonnet, or Haiku. Fable owns only direct Claude-led sessions. Use
  `rules/routing.md` to choose and `rules/delegation.md` to launch workers;
  pin native Claude workers and the advisor via `rules/claude-native.md`.
  The owner integrates and verifies; delegation never transfers ownership.
- Pin exact Claude IDs: `claude-opus-5-5`, `claude-fable-5-2`,
  `claude-sonnet-5-5`, and `claude-haiku-5-5`; never silently use older models.
- Require an opposite-provider review for security, authentication,
  authorization, funds, destructive changes, data-loss risk, costly-to-reverse
  architecture, unfamiliar behavioral changes, conflicting evidence, and hard
  diagnoses. A primary-source-backed factual lookup or deterministic change with
  decisive verification does not require a second provider.
- Select and recover reviews with `rules/reviews.md` via the router.
  Run Claude review helpers and authentication checks in host context.
- Parallelize only independent meaningful workstreams. Give each worker a
  bounded scope, prevent nested delegation unless explicitly authorized, keep
  writes non-overlapping, and collect every result before completion.
- Brief workers with fresh compact context where supported. Select model and
  effort in the actual hand-off; instructions alone do not switch models.
  Reuse a compact repo map and evidence; do not reimplement verified worker work.

Delegate only task-authorized repository work. Hand-offs and reviews get the
smallest necessary diff and context: never secrets, user or personal data, or
unrelated files.
Opposite-provider reviews stay read-only. Delegation grants no extra Git,
publication, or external-action permissions.

## Shared setup lifecycle

- Before the first non-trivial code, configuration, or documentation edit each
  local day, run `refresh-global-setup`. If its clean fast-forward, tests, or
  install checks fail, stop before editing and report the blocker.
- When asked to install this setup globally, run `./scripts/install-global.sh`
  from the checkout and verify installed files and fresh-shell helper resolution.
- Repository-specific stack, architecture, convention, and verification rules
  belong under `## This repo` in that repo's root `AGENTS.md`; appended after
  this global layer, they take precedence.
