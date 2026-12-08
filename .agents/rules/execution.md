# Execution and parallelism

Read this guide for substantial implementation, multi-agent work, or final
integration.

## Quality-first efficiency

1. Protect decisive planning, implementation, diagnosis, and final judgement.
2. Delegate bounded execution with explicit success criteria to the model
   best suited to it when that saves owner tokens or time; delegation is
   offered, not forced per step. The entry owner retains planning,
   integration, and judgement.
3. Prefer tests, a concrete diff, and primary sources over extra model sampling.
4. When delegating, give the worker a compact map before a full repository
   survey; do not solve its scope first or repeat its lookups.
5. Send a fresh compact task brief instead of conversation history where the
   API supports it. Return findings or patches with files, checks, blockers,
   and decisions, not transcripts.
6. Finish the requested outcome once verification and any required review are
   decisive; a first implementation or a passing test alone may leave work open.

## Parallel work safety

- Identify dependencies before fan-out. Parallelize only two or more meaningful
  independent scopes when concurrency shortens the critical path.
- Use the smallest useful fan-out. Startup context and integration work are real
  costs, so keep short or sequential tasks with one driver.
- Workers receive explicit ownership and a bounded return format. They do not
  spawn more workers unless the owner explicitly authorizes a bounded second
  level. Automatic `ultra` delegation is top-level only and never nested.
- Return unexpected behavior, architecture, or security uncertainty to the
  owner immediately; do not stretch a mechanical worker into judgement.
- Read-only workers may share a worktree only when their commands cannot mutate
  the index, caches, generated files, ports, or databases.
- Parallel writers use isolated worktrees or explicitly non-overlapping file
  ownership. Never let two workers edit the same file concurrently.
- Start verification concurrently only when commands do not contend for shared
  mutable state. Collect every exit status and report failures or live processes
  before completion.
- The entrypoint owner integrates overlapping ideas, resolves disagreements,
  inspects the final diff, and runs final verification without repeating a
  successful worker's implementation.

## Workflow shapes

### Deterministic

1. Inspect the exact scope.
2. Make the narrow change with the provider-appropriate tier selected by the
   active baseline or `routing.md`.
3. Run the focused deterministic check.
4. Keep tiny work with the owner or shell. Delegate worthwhile mechanical
   batches; skip review when checks are decisive.

### Normal behavioral work

1. One owner scopes the behavior and verification using `routing.md`.
2. Delegate suitable bounded execution through `delegation.md` when the
   quality and savings gates hold. Tiny or unclear scopes stay with the owner.
3. Run focused tests and inspect the integrated diff.
4. Use one opposite-provider review when the risk triggers in `reviews.md` apply.
5. Validate findings, fix confirmed defects, and rerun affected checks.

### Critical or hard work

1. Select the owner and specialists using `routing.md`.
2. Assign bounded execution and support scopes when that pays off. Workers
   return decisions to the owner.
3. Verify the affected behavior and risk boundary, including broader checks
   where the impact warrants them.
4. Use `reviews.md` to select the opposite-provider review for that risk.
5. The original owner reconciles findings and makes the evidence-based final
   judgement and completes the remaining authorized work.
