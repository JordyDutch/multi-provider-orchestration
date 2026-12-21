#!/bin/sh

set -eu

export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_NOSYSTEM=1
# Test installs must stay inside their temporary HOME.
unset CLAUDE_CONFIG_DIR
# A forced or redirected refresh must not change the refresh cases below.
unset SETUP_REFRESH_FORCE SETUP_REFRESH_DATE CODEX_SETUP_REPO CODEX_SETUP_STATE_DIR

script_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
repo_dir="$(dirname "$script_dir")"
test_home="$(mktemp -d)"
fake_bin="$test_home/fake-bin"

cleanup() {
  rm -r "$test_home"
}

trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

sh -n "$repo_dir/scripts/install-global.sh"
sh -n "$repo_dir/scripts/claude-review.sh"
sh -n "$repo_dir/scripts/claude-task.sh"
sh -n "$repo_dir/scripts/test-claude-task.sh"
sh -n "$repo_dir/scripts/sol-review.sh"
sh -n "$repo_dir/scripts/refresh-global-setup.sh"
sh -n "$repo_dir/scripts/test-refresh-global-setup.sh"
git -C "$repo_dir" diff --check
test "$(wc -l <"$repo_dir/AGENTS.md")" -le 30
test "$(wc -c <"$repo_dir/AGENTS.md")" -le 1500
test ! "$repo_dir/AGENTS.md" -ef "$repo_dir/.agents/AGENTS.md"
if cmp -s "$repo_dir/AGENTS.md" "$repo_dir/.agents/AGENTS.md"; then
  printf '%s\n' "Root bootstrap must differ from the shared baseline." >&2
  exit 1
fi
if grep -qF "MPO_SHARED_BASELINE_V1" "$repo_dir/AGENTS.md"; then
  printf '%s\n' "Root bootstrap must not contain the joined baseline marker." >&2
  exit 1
fi
grep -qF 'earlier higher-level instruction explicitly states' \
  "$repo_dir/AGENTS.md"
grep -qF 'read `.agents/AGENTS.md`' "$repo_dir/AGENTS.md"
grep -qF "MPO_SHARED_BASELINE_V1" "$repo_dir/.agents/AGENTS.md"
grep -qF 'Pin exact Claude IDs: `claude-opus-5-6`' "$repo_dir/.agents/AGENTS.md"
grep -qF '`claude-fable-5-2`' "$repo_dir/.agents/AGENTS.md"
grep -qF '`claude-haiku-5-5`' "$repo_dir/.agents/AGENTS.md"
grep -qF 'rules/claude-native.md' "$repo_dir/.agents/AGENTS.md"
grep -qF 'Claude first: Opus 5.6 (`claude-opus-5-6`, high) owns Claude-led sessions' \
  "$repo_dir/.agents/AGENTS.md"
grep -qF '(`claude-opus-5-6`, high) owns Claude-led sessions' \
  "$repo_dir/.agents/AGENTS.md"
grep -qF 'To save Claude tokens, delegate by strength' \
  "$repo_dir/.agents/AGENTS.md"
grep -qF 'Luna (`gpt-6-luna`) at `low`' \
  "$repo_dir/.agents/AGENTS.md"
grep -qF 'Sol (`gpt-6.2-sol`) at `medium` for bounded judgement' \
  "$repo_dir/.agents/AGENTS.md"
grep -qF 'rules/routing.md' \
  "$repo_dir/.agents/AGENTS.md"
grep -qF "does not require a second provider" \
  "$repo_dir/.agents/AGENTS.md"
grep -qF "Helpers preflight authentication; do not duplicate checks." \
  "$repo_dir/.agents/rules/reviews.md"
grep -qF "Claude output is buffered; poll the same live process" \
  "$repo_dir/.agents/rules/reviews.md"
grep -qF "prevent nested delegation" "$repo_dir/.agents/AGENTS.md"
grep -qF "Reuse, fix, or extend it instead of adding duplicate" \
  "$repo_dir/.agents/AGENTS.md"
grep -qF "smallest change that fully and correctly meets the goal" \
  "$repo_dir/.agents/AGENTS.md"
grep -qF "refresh-global-setup" "$repo_dir/.agents/AGENTS.md"
test "$(wc -c <"$repo_dir/.agents/AGENTS.md")" -le 5000
test "$(wc -c <"$repo_dir/.agents/ORCHESTRATION.md")" -le 2500

for source_rule in "$repo_dir"/.agents/rules/*.md; do
  test -f "$source_rule"
  rule="$(basename "$source_rule")"
  test "$(wc -c <"$source_rule")" -le 6000
  grep -qF "rules/$rule" "$repo_dir/.agents/ORCHESTRATION.md"
done

router_links="$(awk '
  {
    while (match($0, /\]\(rules\/[^)]*\.md\)/)) {
      print substr($0, RSTART + 2, RLENGTH - 3)
      $0 = substr($0, RSTART + RLENGTH)
    }
  }
' "$repo_dir/.agents/ORCHESTRATION.md")"
test -n "$router_links"
for router_link in $router_links; do
  test -f "$repo_dir/.agents/$router_link"
done

grep -qF "read every playbook by default" \
  "$repo_dir/.agents/ORCHESTRATION.md"
grep -qF "focused verification; no automatic review" \
  "$repo_dir/.agents/ORCHESTRATION.md"
grep -qF '`rules/routing.md` is the canonical model and effort ladder' \
  "$repo_dir/.agents/ORCHESTRATION.md"
grep -qF '| Codex owner | GPT-6.3 Astra (`gpt-6.3-astra`) | `high` |' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF '.slug == "gpt-6.3-astra"' "$repo_dir/.agents/rules/routing.md"
grep -qxF 'model = "gpt-6.3-astra"' "$repo_dir/.agents/rules/setup.md"
grep -qF '`astra-review` pins `gpt-6.3-astra`' "$repo_dir/.agents/rules/reviews.md"
grep -qF '| Codex implementation specialist | GPT-6.2 Sol (`gpt-6.2-sol`) | `high` |' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF '| Claude owner | Opus 5.6 (`claude-opus-5-6`) | `high` |' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF '| Claude hard-problem specialist | Fable 5.2 (`claude-fable-5-2`) | `high` |' \
  "$repo_dir/.agents/rules/routing.md"
for fable_link_source in routing delegation reviews claude-native; do
  grep -qF '[fable.md](fable.md)' "$repo_dir/.agents/rules/$fable_link_source.md"
done
grep -qF 'Fable 5.2 (`claude-fable-5-2`)' "$repo_dir/.agents/rules/fable.md"
grep -qF '(.agents/rules/fable.md)' "$repo_dir/README.md"
grep -qF '| Codex efficient | GPT-6 Luna (`gpt-6-luna`) | `low` |' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF '| Codex writing/visual/app specialist | GPT-6.1 Terra (`gpt-6.1-terra`) | `low` |' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF 'or .slug == "gpt-6.1-terra"' "$repo_dir/.agents/rules/routing.md"
for terra_link_source in routing delegation setup; do
  grep -qF '[terra.md](terra.md)' "$repo_dir/.agents/rules/$terra_link_source.md"
done
grep -qF 'codex exec --model gpt-6.1-terra' "$repo_dir/.agents/rules/terra.md"
# Parse the native launch example so all routing fields are valid and explicit.
awk '/^```json$/ { in_json = 1; next } /^```$/ { in_json = 0 } in_json' \
  "$repo_dir/.agents/rules/terra.md" >"$test_home/terra-launch.json"
jq -e '.model == "gpt-6.1-terra" and .reasoning_effort == "medium" and
  .fork_turns == "none"' "$test_home/terra-launch.json" >/dev/null
awk '/^```sh$/ { in_shell = 1; next } /^```$/ { in_shell = 0 } in_shell' \
  "$repo_dir/.agents/rules/terra.md" >"$test_home/terra-launch.sh"
sh -n "$test_home/terra-launch.sh"
grep -qF '(.agents/rules/terra.md)' "$repo_dir/README.md"
grep -qF '| Claude efficient | Sonnet 5.6 (`claude-sonnet-5-6`) | `low` |' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF '| Claude fast | Haiku 5.5 (`claude-haiku-5-5`) | `low` |' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF '[claude-native.md](claude-native.md)' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF 'omit the Agent tool'"'"'s `model`' \
  "$repo_dir/.agents/rules/claude-native.md"
grep -qF 'The task helpers reject `--advisor`.' \
  "$repo_dir/.agents/rules/claude-native.md"
grep -qF 'When `CLAUDE_CONFIG_DIR` is set, the Claude files go under that absolute path' \
  "$repo_dir/.agents/rules/setup.md"
grep -qF 'installer replaces a bare' "$repo_dir/.agents/rules/setup.md"
grep -qF 'The installer no longer' "$repo_dir/.agents/rules/claude-native.md"
if grep -rnE -- '(-task|\[)--advisor|-task --advisor|"advisorModel": "claude-' \
  "$repo_dir/README.md" "$repo_dir/.agents"; then
  printf '%s\n' "Docs must not offer the retired advisor route." >&2
  exit 1
fi

# Each Claude agent type pins one exact model and effort; aliases such as
# `haiku` or `inherit` would silently follow the session or a newer release.
set -- "$repo_dir"/.claude/agents/*.md
test "$#" -eq 4
worker_tools='Read, Grep, Glob, Edit, Write, Bash'
for claude_agent in "$@"; do
  agent_name="$(basename "$claude_agent" .md)"
  case "$agent_name" in
    haiku-scout) agent_model=claude-haiku-5-5 agent_effort=low agent_tools='Read, Grep, Glob' ;;
    sonnet-worker) agent_model=claude-sonnet-5-6 agent_effort=medium agent_tools="$worker_tools" ;;
    opus-worker) agent_model=claude-opus-5-6 agent_effort=high agent_tools="$worker_tools" ;;
    fable-specialist) agent_model=claude-fable-5-2 agent_effort=high agent_tools="$worker_tools" ;;
    *) printf 'Unexpected Claude agent definition: %s\n' "$claude_agent" >&2; exit 1 ;;
  esac
  # Check pins inside the frontmatter only, never in the prompt body.
  test "$(sed -n 1p "$claude_agent")" = '---'
  test "$(grep -c '^---$' "$claude_agent")" -eq 2
  agent_frontmatter="$(awk 'NR > 1 && $0 == "---" { exit } NR > 1' "$claude_agent")"
  for agent_key in name description tools model effort; do
    test "$(printf '%s\n' "$agent_frontmatter" | grep -c "^$agent_key:")" -eq 1
  done
  printf '%s\n' "$agent_frontmatter" | grep -qxF "name: $agent_name"
  printf '%s\n' "$agent_frontmatter" | grep -qx 'description: .*[^ ]'
  printf '%s\n' "$agent_frontmatter" | grep -qxF "tools: $agent_tools"
  printf '%s\n' "$agent_frontmatter" | grep -qxF "model: $agent_model"
  printf '%s\n' "$agent_frontmatter" | grep -qxF "effort: $agent_effort"
  grep -qF "at $agent_effort effort" "$claude_agent"
  grep -qF 'calling owner keeps the plan' "$claude_agent"
  grep -qF 'refresh global setup, or' "$claude_agent" ||
    grep -qF 'Do not edit files or' "$claude_agent"
  grep -qF "\`$agent_name\` | \`$agent_model\`, $agent_effort |" \
    "$repo_dir/.agents/rules/claude-native.md"
  grep -qF "\`$agent_name\` | \`$agent_model\`, $agent_effort |" "$repo_dir/README.md"
done
grep -qF 'medium-pinned `sonnet-worker`' "$repo_dir/.agents/rules/routing.md"
grep -qF "Either entry owner may choose by fit and savings" \
  "$repo_dir/.agents/rules/routing.md"
grep -qF "may assign any listed worker by strength; delegation is offered" \
  "$repo_dir/.agents/rules/routing.md"
grep -qF "current entry owner integrates" \
  "$repo_dir/.agents/rules/routing.md"
grep -qF "Review provider follows the implementation author" \
  "$repo_dir/.agents/rules/routing.md"
grep -qF 'use Sol medium for bounded analysis or Sol high for implementation' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF "They save Claude tokens on suitable scopes." "$repo_dir/.agents/rules/delegation.md"
grep -qF 'claude-mythos-5-2' "$repo_dir/.agents/rules/fable.md"
grep -qF 'codex exec --model gpt-6.2-sol' \
  "$repo_dir/.agents/rules/delegation.md"
grep -qF 'codex exec --model gpt-6-luna' \
  "$repo_dir/.agents/rules/delegation.md"
grep -qF "integration decisions to the calling owner" \
  "$repo_dir/.agents/rules/routing.md"
grep -qF 'Review routes in `reviews.md` choose effort separately' \
  "$repo_dir/.agents/rules/routing.md"
grep -qF "One owner scopes the behavior and verification" \
  "$repo_dir/.agents/rules/execution.md"
grep -qF "Never let two workers edit the same file concurrently" \
  "$repo_dir/.agents/rules/execution.md"
grep -qF "risk-based routes" "$repo_dir/.agents/rules/reviews.md"
grep -qF '| Normal bounded Claude-authored behavior | Sol at high (`SOL_REVIEW_EFFORT=high`) |' \
  "$repo_dir/.agents/rules/reviews.md"
grep -qF '| Complex or cross-cutting Claude-authored work | Sol at xhigh |' \
  "$repo_dir/.agents/rules/reviews.md"
grep -qF 'follow the implementation author, not the orchestrator' \
  "$repo_dir/.agents/rules/reviews.md"
grep -qF ".agents/AGENTS.md" "$repo_dir/.agents/rules/setup.md"
grep -qF '(.agents/rules/routing.md)' "$repo_dir/README.md"
grep -qF '(.agents/rules/reviews.md)' "$repo_dir/README.md"
grep -qF "delegates by strength to save Claude tokens, and OpenAI models" \
  "$repo_dir/README.md"
grep -qF ".agents/ORCHESTRATION.md" "$repo_dir/ORCHESTRATION.md"

mkdir -p "$test_home/.claude" "$test_home/.codex/playbooks" \
  "$test_home/.codex/rules"
printf '%s\n' "Keep this Claude-only instruction." >"$test_home/.claude/CLAUDE.md"
mkdir -p "$test_home/.claude/agents"
printf '%s\n' 'Previous scout.' >"$test_home/.claude/agents/haiku-scout.md"
printf '%s\n' 'Keep local agent.' >"$test_home/.claude/agents/local-agent.md"
# Exercise an upgrade as well as the second, idempotent install.
printf '%s\n' 'Legacy baseline.' >"$test_home/.codex/AGENTS.md"
printf '%s\n' 'Legacy router.' >"$test_home/.codex/ORCHESTRATION.md"
printf '%s\n' 'Legacy routing.' >"$test_home/.codex/playbooks/routing.md"
printf '%s\n' 'Previous routing.' >"$test_home/.codex/rules/routing.md"
printf '%s\n' 'Keep local guidance.' >"$test_home/.codex/rules/local.md"
printf '%s\n' 'prefix_rule(pattern=["example-command"], decision="prompt")' \
  >"$test_home/original-default.rules"
cp "$test_home/original-default.rules" "$test_home/.codex/rules/default.rules"
printf '%s\n' '{"model":"opus","advisorModel":"fable","permissions":{"allow":["Bash(ls)"]}}' \
  >"$test_home/.claude/settings.json"
chmod 600 "$test_home/.claude/settings.json"
test_shell="$test_home/test-shell"
cat >"$test_shell" <<'EOF'
#!/bin/sh
test "$#" -eq 2 && test "$1" = -lic || exit 64
PATH="$HOME/.local/bin:/usr/bin:/bin" exec /bin/sh -c "$2"
EOF
chmod +x "$test_shell"
mkdir -p "$test_home/.local/bin"
printf '%s\n' 'Previous sol-review.' >"$test_home/.local/bin/sol-review"
printf '%s\n' 'Legacy opus-task backup.' \
  >"$test_home/.local/bin/opus-task.backup.20200101000000.1"
printf '%s\n' 'Unrelated backup.' >"$test_home/.local/bin/other.backup.1"
printf '%s\n' 'User notes.' >"$test_home/.local/bin/sol-review.backup.notes"
helper_archive="$test_home/.local/share/multi-provider-orchestration/helper-backups"
mkdir -p "$helper_archive"
printf '%s\n' 'Archived opus-task backup.' \
  >"$helper_archive/opus-task.backup.20200101000000.1"
HOME="$test_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" >/dev/null
HOME="$test_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" >/dev/null

# Helper backups stay off PATH.
set -- "$test_home/.local/share/multi-provider-orchestration/helper-backups/sol-review.backup."*
test "$#" -eq 1
grep -qxF 'Previous sol-review.' "$1"
grep -qxF 'Archived opus-task backup.' \
  "$helper_archive/opus-task.backup.20200101000000.1"
set -- "$helper_archive/opus-task.backup.20200101000000.1".*
test "$#" -eq 1
grep -qxF 'Legacy opus-task backup.' "$1"
test "$(find "$test_home/.local/bin" -name '*.backup.*' -print | sort)" = \
  "$(printf '%s\n%s' "$test_home/.local/bin/other.backup.1" \
    "$test_home/.local/bin/sol-review.backup.notes")"

# One backup per differing target, even after the repeated installation.
set -- "$test_home/.codex/AGENTS.md.backup."*
test "$#" -eq 1
grep -qxF 'Legacy baseline.' "$1"
set -- "$test_home/.codex/ORCHESTRATION.md.backup."*
test "$#" -eq 1
grep -qxF 'Legacy router.' "$1"
set -- "$test_home/.codex/rules/routing.md.backup."*
test "$#" -eq 1
grep -qxF 'Previous routing.' "$1"
grep -qxF 'Legacy routing.' "$test_home/.codex/playbooks/routing.md"
grep -qxF 'Keep local guidance.' "$test_home/.codex/rules/local.md"
set -- "$test_home/.claude/agents/haiku-scout.md.backup."*
test "$#" -eq 1
grep -qxF 'Previous scout.' "$1"
grep -qxF 'Keep local agent.' "$test_home/.claude/agents/local-agent.md"
cmp -s "$test_home/original-default.rules" "$test_home/.codex/rules/default.rules"
for router_link in $router_links; do
  test -f "$test_home/.codex/$router_link"
done

cmp -s "$repo_dir/.agents/AGENTS.md" "$test_home/.codex/AGENTS.md"
cmp -s \
  "$repo_dir/.agents/ORCHESTRATION.md" \
  "$test_home/.codex/ORCHESTRATION.md"
for source_rule in "$repo_dir"/.agents/rules/*.md; do
  rule="$(basename "$source_rule")"
  cmp -s \
    "$source_rule" \
    "$test_home/.codex/rules/$rule"
done
for source_agent in "$repo_dir"/.claude/agents/*.md; do
  agent_file="$(basename "$source_agent")"
  cmp -s "$source_agent" "$test_home/.claude/agents/$agent_file"
  test "$(find "$test_home/.claude/agents/$agent_file" -perm 644 -print)" = \
    "$test_home/.claude/agents/$agent_file"
done
cmp -s \
  "$repo_dir/scripts/claude-review.sh" \
  "$test_home/.local/bin/claude-review"
cmp -s \
  "$repo_dir/scripts/claude-review.sh" \
  "$test_home/.local/bin/fable-review"
for task_helper in opus-task fable-task sonnet-task haiku-task; do
  cmp -s \
    "$repo_dir/scripts/claude-task.sh" \
    "$test_home/.local/bin/$task_helper"
  test -x "$test_home/.local/bin/$task_helper"
done
cmp -s \
  "$repo_dir/scripts/sol-review.sh" \
  "$test_home/.local/bin/sol-review"
cmp -s \
  "$repo_dir/scripts/sol-review.sh" \
  "$test_home/.local/bin/astra-review"
test -x "$test_home/.local/bin/astra-review"
cmp -s \
  "$repo_dir/scripts/refresh-global-setup.sh" \
  "$test_home/.local/bin/refresh-global-setup"
test "$(grep -c -xF '@~/.codex/AGENTS.md' \
  "$test_home/.claude/CLAUDE.md")" -eq 1
grep -qF "Keep this Claude-only instruction." \
  "$test_home/.claude/CLAUDE.md"
# Settings keep unrelated keys and their mode; bare aliases become exact IDs.
set -- "$test_home/.claude/settings.json.backup."*
test "$#" -eq 1
jq -e '.advisorModel == "fable" and .model == "opus"' "$1" >/dev/null
jq -e '. == {
  model: "claude-opus-5-6",
  advisorModel: "fable",
  permissions: {allow: ["Bash(ls)"]}
}' "$test_home/.claude/settings.json" >/dev/null
test "$(find "$test_home/.claude/settings.json" -perm 600 -print)" = \
  "$test_home/.claude/settings.json"
set -- "$test_home/.claude/.settings.json."*
test ! -e "$1"

# A clean machine needs the same complete instruction tree as an upgrade.
fresh_home="$test_home/fresh-home"
HOME="$fresh_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" >/dev/null
# Exercise the login-shell fallback with an explicitly empty SHELL. On macOS
# /bin/sh can populate an unset SHELL from the real account before the test runs.
getent_bin="$test_home/getent-bin"
mkdir -p "$getent_bin"
printf '#!/bin/sh\nprintf "%%s\\n" "user:x:1000:1000::/home/user:%s"\n' \
  "$test_shell" >"$getent_bin/getent"
chmod +x "$getent_bin/getent"
env SHELL= HOME="$fresh_home" PATH="$getent_bin:$PATH" \
  "$repo_dir/scripts/install-global.sh" >/dev/null
cmp -s "$repo_dir/.agents/AGENTS.md" "$fresh_home/.codex/AGENTS.md"
cmp -s "$repo_dir/.agents/ORCHESTRATION.md" \
  "$fresh_home/.codex/ORCHESTRATION.md"
for task_helper in opus-task fable-task sonnet-task haiku-task; do
  cmp -s \
    "$repo_dir/scripts/claude-task.sh" \
    "$fresh_home/.local/bin/$task_helper"
done
for router_link in $router_links; do
  cmp -s "$repo_dir/.agents/$router_link" "$fresh_home/.codex/$router_link"
done
for source_agent in "$repo_dir"/.claude/agents/*.md; do
  agent_file="$(basename "$source_agent")"
  cmp -s "$source_agent" "$fresh_home/.claude/agents/$agent_file"
done
test ! -e "$fresh_home/.codex/playbooks"
test ! -e "$fresh_home/.claude/settings.json"

# Pinned settings stay byte-identical; other model values are the user's choice.
pinned_home="$test_home/pinned-home"
mkdir -p "$pinned_home/.claude"
printf '%s\n' '{"advisorModel":"opus","model":"opusplan"}' \
  >"$pinned_home/.claude/settings.json"
cp "$pinned_home/.claude/settings.json" "$test_home/pinned-settings.json"
HOME="$pinned_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" >/dev/null
cmp -s "$test_home/pinned-settings.json" "$pinned_home/.claude/settings.json"
set -- "$pinned_home/.claude/settings.json.backup."*
test ! -e "$1"

# A symlinked settings file is updated through the link, not replaced.
linked_home="$test_home/linked-home"
mkdir -p "$linked_home/.claude" "$linked_home/dotfiles"
printf '%s\n' '{"theme":"dark","model":"sonnet"}' >"$linked_home/dotfiles/settings.json"
ln -s ../dotfiles/settings.json "$linked_home/.claude/settings.json"
HOME="$linked_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" >/dev/null
test -L "$linked_home/.claude/settings.json"
test "$(readlink "$linked_home/.claude/settings.json")" = ../dotfiles/settings.json
jq -e '. == {theme: "dark", model: "claude-sonnet-5-6"}' \
  "$linked_home/dotfiles/settings.json" >/dev/null
set -- "$linked_home/dotfiles/.settings.json."*
test ! -e "$1"

# Each bare alias maps to its exact ID; superseded exact pins move forward.
for model_pin in opus:claude-opus-5-6 haiku:claude-haiku-5-5 \
  fable:claude-fable-5-2 claude-opus-5-5:claude-opus-5-6 \
  claude-sonnet-5-5:claude-sonnet-5-6 claude-fable-5-1:claude-fable-5-2; do
  alias_home="$test_home/alias-home-${model_pin%%:*}"
  mkdir -p "$alias_home/.claude"
  printf '{"model":"%s"}\n' "${model_pin%%:*}" \
    >"$alias_home/.claude/settings.json"
  HOME="$alias_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" >/dev/null
  jq -e --arg model "${model_pin#*:}" \
    '. == {model: $model}' \
    "$alias_home/.claude/settings.json" >/dev/null
done

# An advisor pin written by an earlier install is removed after a backup.
for stale_advisor in claude-fable-5-1 claude-fable-5-2; do
  stale_home="$test_home/stale-$stale_advisor-home"
  mkdir -p "$stale_home/.claude"
  printf '{"advisorModel":"%s","model":"opusplan"}\n' "$stale_advisor" \
    >"$stale_home/.claude/settings.json"
  HOME="$stale_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" \
    >"$test_home/stale-advisor.stdout"
  grep -qF "Removed the retired advisorModel pin from $stale_home/.claude/settings.json" \
    "$test_home/stale-advisor.stdout"
  jq -e '. == {model: "opusplan"}' "$stale_home/.claude/settings.json" >/dev/null
  set -- "$stale_home/.claude/settings.json.backup."*
  test "$#" -eq 1
  jq -e --arg advisor "$stale_advisor" '.advisorModel == $advisor' "$1" >/dev/null
done

# A failed settings transformation keeps the original file and removes the
# temporary copy.
failing_jq_bin="$test_home/failing-jq-bin"
mkdir -p "$failing_jq_bin"
real_jq="$(command -v jq)"
{
  printf '%s\n' '#!/bin/sh' 'if [ "$1" = --argjson ]; then' \
    "  printf '{\"partial\":'" '  exit 5' 'fi'
  printf 'exec %s "$@"\n' "$real_jq"
} >"$failing_jq_bin/jq"
chmod +x "$failing_jq_bin/jq"
failing_home="$test_home/failing-settings-home"
mkdir -p "$failing_home/.claude"
printf '%s\n' '{"model":"opus"}' >"$failing_home/.claude/settings.json"
failing_status=0
PATH="$failing_jq_bin:$PATH" HOME="$failing_home" SHELL="$test_shell" \
  "$repo_dir/scripts/install-global.sh" >/dev/null 2>&1 || failing_status=$?
test "$failing_status" -eq 5
test "$(cat "$failing_home/.claude/settings.json")" = '{"model":"opus"}'
set -- "$failing_home/.claude/.settings.json."*
test ! -e "$1"

# Settings that vanish during the install fail the final verification.
vanishing_bin="$test_home/vanishing-bin"
vanishing_home="$test_home/vanishing-home"
mkdir -p "$vanishing_bin" "$vanishing_home/.claude"
printf '%s\n' '{"model":"claude-opus-5-6"}' >"$vanishing_home/.claude/settings.json"
printf '#!/bin/sh\nrm -f "$HOME/.claude/settings.json"\nexec %s "$@"\n' \
  "$(command -v install)" >"$vanishing_bin/install"
chmod +x "$vanishing_bin/install"
vanishing_status=0
PATH="$vanishing_bin:$PATH" HOME="$vanishing_home" SHELL="$test_shell" \
  "$repo_dir/scripts/install-global.sh" >/dev/null 2>"$test_home/vanishing.stderr" ||
  vanishing_status=$?
test "$vanishing_status" -eq 4
grep -qF 'is missing or still has a superseded pin' "$test_home/vanishing.stderr"

# Without jq the installer stops before any write.
no_jq_bin="$test_home/no-jq-bin"
mkdir -p "$no_jq_bin"
for utility in sh dirname basename cat cmp cp date grep install mkdir mktemp mv readlink rm touch; do
  ln -s "$(PATH=/usr/bin:/bin command -v "$utility")" "$no_jq_bin/$utility"
done
no_jq_home="$test_home/no-jq-home"
no_jq_status=0
PATH="$no_jq_bin" HOME="$no_jq_home" SHELL="$test_shell" \
  /bin/sh "$repo_dir/scripts/install-global.sh" \
  >/dev/null 2>"$test_home/no-jq.stderr" || no_jq_status=$?
test "$no_jq_status" -eq 69
grep -qF 'Install jq to pin the Claude settings; no files were changed.' \
  "$test_home/no-jq.stderr"
test ! -e "$no_jq_home"

# Read-only settings stop the install before any write unless already pinned.
if [ "$(id -u)" -ne 0 ]; then
  readonly_home="$test_home/readonly-home"
  mkdir -p "$readonly_home/.claude"
  printf '%s\n' '{"model":"opus"}' >"$readonly_home/.claude/settings.json"
  chmod 400 "$readonly_home/.claude/settings.json"
  readonly_status=0
  HOME="$readonly_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" \
    >/dev/null 2>"$test_home/readonly.stderr" || readonly_status=$?
  test "$readonly_status" -eq 73
  grep -qF 'or its directory is read-only; make it writable or set "model": "claude-opus-5-6" there. No files were changed.' \
    "$test_home/readonly.stderr"
  test "$(cat "$readonly_home/.claude/settings.json")" = '{"model":"opus"}'
  test ! -e "$readonly_home/.codex"
  chmod 600 "$readonly_home/.claude/settings.json"
  printf '%s\n' '{"model":"claude-opus-5-6"}' >"$readonly_home/.claude/settings.json"
  chmod 400 "$readonly_home/.claude/settings.json"
  HOME="$readonly_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" >/dev/null
  chmod 600 "$readonly_home/.claude/settings.json"
  # The message names each key that needs a change.
  printf '%s\n' '{"advisorModel":"claude-fable-5-2","model":"claude-fable-5-1"}' \
    >"$readonly_home/.claude/settings.json"
  chmod 400 "$readonly_home/.claude/settings.json"
  readonly_status=0
  HOME="$readonly_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" \
    >/dev/null 2>"$test_home/readonly-model.stderr" || readonly_status=$?
  test "$readonly_status" -eq 73
  grep -qF 'set "model": "claude-fable-5-2" and remove "advisorModel" there. No files were changed.' \
    "$test_home/readonly-model.stderr"
  chmod 600 "$readonly_home/.claude/settings.json"

  # A missing file in a read-only settings directory also stops before writes.
  readonly_dir_home="$test_home/readonly-dir-home"
  mkdir -p "$readonly_dir_home/.claude/agents"
  chmod 500 "$readonly_dir_home/.claude"
  readonly_dir_status=0
  HOME="$readonly_dir_home" SHELL="$test_shell" \
    "$repo_dir/scripts/install-global.sh" \
    >/dev/null 2>&1 || readonly_dir_status=$?
  chmod 700 "$readonly_dir_home/.claude"
  test "$readonly_dir_status" -eq 73
  test ! -e "$readonly_dir_home/.codex"
  test ! -e "$readonly_dir_home/.claude/settings.json"
fi

# A dangling settings symlink stops the install before any write.
dangling_home="$test_home/dangling-home"
mkdir -p "$dangling_home/.claude"
ln -s ../missing/settings.json "$dangling_home/.claude/settings.json"
dangling_status=0
HOME="$dangling_home" SHELL="$test_shell" "$repo_dir/scripts/install-global.sh" \
  >/dev/null 2>&1 || dangling_status=$?
test "$dangling_status" -eq 65
test ! -e "$dangling_home/.codex"

# Settings that are not a JSON object stop the install before any write.
for invalid_settings in '{"advisorModel":' '["claude-fable-5-2"]' \
  '[] {"keep":true}' '{"a":1} {"b":2}' ''; do
  invalid_home="$test_home/invalid-settings-home"
  rm -rf "$invalid_home"
  mkdir -p "$invalid_home/.claude"
  printf '%s\n' "$invalid_settings" >"$invalid_home/.claude/settings.json"
  invalid_status=0
  HOME="$invalid_home" SHELL="$test_shell" \
    "$repo_dir/scripts/install-global.sh" \
    >"$test_home/invalid-settings.stdout" \
    2>"$test_home/invalid-settings.stderr" || invalid_status=$?
  test "$invalid_status" -eq 65
  grep -qF 'is not a JSON object; fix it and rerun. No files were changed.' \
    "$test_home/invalid-settings.stderr"
  test "$(cat "$invalid_home/.claude/settings.json")" = "$invalid_settings"
  test ! -e "$invalid_home/.codex"
  test ! -e "$invalid_home/.claude/agents"
done

# CLAUDE_CONFIG_DIR relocates every Claude file the installer writes.
config_home="$test_home/config-home"
config_dir="$config_home/claude-work"
mkdir -p "$config_dir"
printf '%s\n' '{"model":"opus"}' >"$config_dir/settings.json"
HOME="$config_home" CLAUDE_CONFIG_DIR="$config_dir" SHELL="$test_shell" \
  "$repo_dir/scripts/install-global.sh" >/dev/null
for source_agent in "$repo_dir"/.claude/agents/*.md; do
  agent_file="$(basename "$source_agent")"
  cmp -s "$source_agent" "$config_dir/agents/$agent_file"
done
test "$(grep -c -xF '@~/.codex/AGENTS.md' "$config_dir/CLAUDE.md")" -eq 1
jq -e '. == {model: "claude-opus-5-6"}' "$config_dir/settings.json" >/dev/null
test ! -e "$config_home/.claude"
cmp -s "$repo_dir/.agents/AGENTS.md" "$config_home/.codex/AGENTS.md"

# A relative CLAUDE_CONFIG_DIR is rejected before any file is written.
relative_home="$test_home/relative-home"
relative_status=0
HOME="$relative_home" CLAUDE_CONFIG_DIR=relative-claude SHELL="$test_shell" \
  "$repo_dir/scripts/install-global.sh" \
  >"$test_home/relative.stdout" 2>"$test_home/relative.stderr" || relative_status=$?
test "$relative_status" -eq 64
grep -qF 'CLAUDE_CONFIG_DIR must be an absolute path' "$test_home/relative.stderr"
test ! -e "$relative_home"
test ! -e relative-claude

# An incomplete checkout without agent definitions must fail the install.
no_agents_repo="$test_home/no-agents-repo"
no_agents_home="$test_home/no-agents-home"
mkdir -p "$no_agents_repo"
cp -R "$repo_dir/scripts" "$repo_dir/.agents" "$no_agents_repo/"
no_agents_status=0
HOME="$no_agents_home" SHELL="$test_shell" \
  "$no_agents_repo/scripts/install-global.sh" \
  >"$test_home/no-agents.stdout" 2>"$test_home/no-agents.stderr" || no_agents_status=$?
test "$no_agents_status" -eq 3
grep -qF "No Claude agent definitions found under $no_agents_repo/.claude/agents" \
  "$test_home/no-agents.stderr"

# Vendor the hidden directory using the documented copy layout. Repeating the
# copy must not nest another .agents directory inside the destination.
vendor_repo="$test_home/vendor-repo"
mkdir -p "$vendor_repo/.agents"
cp "$repo_dir/AGENTS.md" "$repo_dir/CLAUDE.md" \
  "$repo_dir/ORCHESTRATION.md" "$vendor_repo/"
cp -R "$repo_dir/.agents/." "$vendor_repo/.agents/"
cp -R "$repo_dir/.agents/." "$vendor_repo/.agents/"
cmp -s "$repo_dir/.agents/AGENTS.md" "$vendor_repo/.agents/AGENTS.md"
cmp -s "$repo_dir/.agents/ORCHESTRATION.md" \
  "$vendor_repo/.agents/ORCHESTRATION.md"
for router_link in $router_links; do
  cmp -s "$repo_dir/.agents/$router_link" "$vendor_repo/.agents/$router_link"
done
test ! -e "$vendor_repo/.agents/.agents"
mkdir -p "$vendor_repo/.claude/agents"
cp "$repo_dir"/.claude/agents/*.md "$vendor_repo/.claude/agents/"
for source_agent in "$repo_dir"/.claude/agents/*.md; do
  agent_file="$(basename "$source_agent")"
  cmp -s "$source_agent" "$vendor_repo/.claude/agents/$agent_file"
done

mkdir -p "$test_home/refresh-state"
printf '%s\n' '2099-01-01' >"$test_home/refresh-state/multi-provider-orchestration-refresh-date"
CODEX_SETUP_REPO="$test_home/missing-setup" \
  CODEX_SETUP_STATE_DIR="$test_home/refresh-state" \
  SETUP_REFRESH_DATE=2099-01-01 \
  "$repo_dir/scripts/refresh-global-setup.sh" >/dev/null

mkdir -p "$test_home/dirty-setup"
git -c init.templateDir= -C "$test_home/dirty-setup" init -q
git -C "$test_home/dirty-setup" config status.showUntrackedFiles no
touch "$test_home/dirty-setup/uncommitted"
if CODEX_SETUP_REPO="$test_home/dirty-setup" \
  CODEX_SETUP_STATE_DIR="$test_home/refresh-state" \
  SETUP_REFRESH_DATE=2099-01-02 \
  "$repo_dir/scripts/refresh-global-setup.sh" \
  >"$test_home/dirty-refresh.stdout" 2>"$test_home/dirty-refresh.stderr"; then
  printf '%s\n' "Expected a dirty canonical setup checkout to block refresh." >&2
  exit 1
fi
grep -qF "has uncommitted changes" "$test_home/dirty-refresh.stderr"

mkdir -p "$fake_bin"

# Keep using the working Git selected by the caller inside isolated PATHs.
# On macOS /usr/bin/git can be an unusable Xcode license-gated shim.
git_bin="$(command -v git)"
ln -s "$git_bin" "$fake_bin/git"

jq_bin="$(command -v jq 2>/dev/null || true)"
if [ -z "$jq_bin" ]; then
  printf '%s\n' "Install jq to run the Codex catalog checks." >&2
  exit 1
fi
ln -s "$jq_bin" "$fake_bin/jq"
FAKE_CODEX_CATALOG="$test_home/models.json"
export FAKE_CODEX_CATALOG
jq -n '{models: ["gpt-6.2-sol", "gpt-6.3-astra"] | map({
  slug: ., supported_reasoning_levels:
    ["low", "medium", "high", "xhigh", "max"] | map({effort: .})
})}' >"$FAKE_CODEX_CATALOG"

cat >"$fake_bin/claude" <<'EOF'
#!/bin/sh
if [ "$1" = "--help" ]; then
  if [ "${FAKE_CLAUDE_HELP:-full}" = none ]; then
    printf '%s\n' 'Usage: claude'
  else
    for flag in --print --model --effort --restricted --tools --permission-mode --permission-prompts --strict-mcp-config --disable-slash-commands --no-session-persistence --output-format --exclude-dynamic-system-prompt-sections; do
      [ "$flag" != "${FAKE_CLAUDE_HELP#missing:}" ] || continue
      if [ "${FAKE_CLAUDE_HELP:-full}" = no-cache ] && [ "$flag" = --exclude-dynamic-system-prompt-sections ]; then continue; fi
      printf '%s\n' "$flag"
    done
  fi
  exit 0
fi
if [ "$1" = auth ] && [ "$2" = status ]; then
  if [ "${FAKE_CLAUDE_AUTH:-yes}" = yes ]; then
    printf '%s\n' '{"loggedIn":true}'
  else
    printf '%s\n' '{"loggedIn":false,"private":"must never print"}'
  fi
  exit 0
fi
printf '%s\n' "$@" >"$CAPTURE_ARGS"
model=''
while [ "$#" -gt 0 ]; do
  if [ "$1" = --model ]; then model="$2"; fi
  shift
done
if [ "${FAKE_CLAUDE_SLEEP:-no}" = yes ]; then
  printf '%s\n' "$$" >"$CAPTURE_PID"
  exec sleep 30
fi
cat >"$CAPTURE_STDIN"
if [ -n "${FAKE_CLAUDE_RESULT:-}" ]; then
  cat "$FAKE_CLAUDE_RESULT"
else
  jq -n --arg model "$model" '{type:"result",subtype:"success",is_error:false,permission_denials:[],modelUsage:{($model):{}},result:"Review completed."}'
fi
exit "${FAKE_CLAUDE_STATUS:-0}"
EOF

printf '%s\n' \
  '#!/bin/sh' \
  'if [ "$1" = "login" ] && [ "$2" = "status" ]; then' \
  '  exit 0' \
  'fi' \
  'if [ "$1" = "debug" ] && [ "$2" = "models" ]; then' \
  '  test "$#" -eq 2 || exit 64' \
  '  cat "$FAKE_CODEX_CATALOG"' \
  '  exit "${FAKE_CODEX_CATALOG_STATUS:-0}"' \
  'fi' \
  'printf "%s\n" "$@" >"$CAPTURE_ARGS"' \
  'cat >"$CAPTURE_STDIN"' \
  'if [ -n "${CAPTURE_CALLS:-}" ]; then printf "%s\n" call >>"$CAPTURE_CALLS"; fi' \
  'exit "${FAKE_CODEX_STATUS:-0}"' >"$fake_bin/codex"

chmod +x "$fake_bin/claude" "$fake_bin/codex"
cp "$repo_dir/scripts/claude-review.sh" "$fake_bin/claude-review"
cp "$repo_dir/scripts/claude-review.sh" "$fake_bin/fable-review"
chmod +x "$fake_bin/claude-review" "$fake_bin/fable-review"

review_repo="$test_home/review-repo"
mkdir -p "$review_repo"
git -c init.templateDir= -C "$review_repo" init -q
printf '%s\n' "before" >"$review_repo/tracked.txt"
git -C "$review_repo" add tracked.txt
git -C "$review_repo" \
  -c commit.gpgsign=false \
  -c user.name="Orchestration Tests" \
  -c user.email="tests@example.invalid" \
  commit -qm "Add review fixture"
printf '%s\n' "after" >"$review_repo/tracked.txt"
cd "$review_repo"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/fable.args" \
  CAPTURE_STDIN="$test_home/fable.stdin" \
  "$fake_bin/fable-review" "Review only." >/dev/null

grep -qxF "claude-fable-5-2" "$test_home/fable.args"
grep -qxF "xhigh" "$test_home/fable.args"
grep -qxF -- "--tools" "$test_home/fable.args"
grep -qxF "Read,Grep,Glob" "$test_home/fable.args"
grep -qxF -- "--strict-mcp-config" "$test_home/fable.args"
grep -qxF -- "--disable-slash-commands" "$test_home/fable.args"
grep -qxF -- "--exclude-dynamic-system-prompt-sections" "$test_home/fable.args"
grep -qxF -- "--restricted" "$test_home/fable.args"
grep -qxF -- "--no-session-persistence" "$test_home/fable.args"
grep -qxF -- "--permission-prompts" "$test_home/fable.args"
grep -qxF 'none' "$test_home/fable.args"
grep -qxF 'json' "$test_home/fable.args"
grep -qF "The calling orchestrator retains final integration" "$test_home/fable.stdin"
grep -qF "=== git diff HEAD ===" "$test_home/fable.stdin"
grep -qF "diff --git a/tracked.txt b/tracked.txt" "$test_home/fable.stdin"
if grep -qF "=== unstaged diff ===" "$test_home/fable.stdin" || \
  grep -qF "=== staged diff ===" "$test_home/fable.stdin"; then
  printf '%s\n' "Expected one combined HEAD diff, not separate staged and unstaged diffs." >&2
  exit 1
fi

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_MAX_DIFF_BYTES=1 \
  CAPTURE_ARGS="$test_home/oversized.args" \
  CAPTURE_STDIN="$test_home/oversized.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/oversized.stdout" 2>"$test_home/oversized.stderr"; then
  printf '%s\n' "Expected an oversized Claude review diff to be rejected." >&2
  exit 1
fi

grep -qF "above CLAUDE_REVIEW_MAX_DIFF_BYTES=1" \
  "$test_home/oversized.stderr"
test ! -e "$test_home/oversized.args"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_MODEL=claude-fable-5-2 \
  CAPTURE_ARGS="$test_home/fable-env.args" \
  CAPTURE_STDIN="$test_home/fable-env.stdin" \
  "$fake_bin/claude-review" "Review only." >/dev/null

grep -qxF "claude-fable-5-2" "$test_home/fable-env.args"
grep -qxF "xhigh" "$test_home/fable-env.args"
grep -qF "The calling orchestrator retains final integration" "$test_home/fable-env.stdin"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/opus.args" \
  CAPTURE_STDIN="$test_home/opus.stdin" \
  "$fake_bin/claude-review" "Review only." >/dev/null

grep -qxF "claude-opus-5-6" "$test_home/opus.args"
grep -qxF "high" "$test_home/opus.args"
grep -qF "smallest additional repository context needed" \
  "$test_home/opus.stdin"

for missing_flag in --restricted --tools --permission-prompts --strict-mcp-config --disable-slash-commands --no-session-persistence --output-format; do
  if PATH="$fake_bin:/usr/bin:/bin" HOME="$test_home" \
    FAKE_CLAUDE_HELP="missing:$missing_flag" \
    CAPTURE_ARGS="$test_home/missing-flag.args" CAPTURE_STDIN="$test_home/missing-flag.stdin" \
    "$fake_bin/claude-review" 'Review only.' >"$test_home/missing-flag.stdout" 2>"$test_home/missing-flag.stderr"; then
    printf 'Expected missing safety flag to block review: %s\n' "$missing_flag" >&2
    exit 1
  fi
  grep -qF "installed CLI lacks $missing_flag" "$test_home/missing-flag.stderr"
  test ! -e "$test_home/missing-flag.args"
done

for invalid_effort in ultra extreme; do
  if PATH="$fake_bin:/usr/bin:/bin" HOME="$test_home" CLAUDE_REVIEW_EFFORT="$invalid_effort" \
    CAPTURE_ARGS="$test_home/invalid-effort.args" CAPTURE_STDIN="$test_home/invalid-effort.stdin" \
    "$fake_bin/claude-review" 'Review only.' >"$test_home/invalid-effort.stdout" 2>"$test_home/invalid-effort.stderr"; then
    printf 'Expected invalid review effort to fail: %s\n' "$invalid_effort" >&2
    exit 1
  fi
  test ! -e "$test_home/invalid-effort.args"
  grep -qF 'CLAUDE_REVIEW_EFFORT must be' "$test_home/invalid-effort.stderr"
done

if PATH="$fake_bin:/usr/bin:/bin" HOME="$test_home" FAKE_CLAUDE_AUTH=no \
  CAPTURE_ARGS="$test_home/auth-failure.args" CAPTURE_STDIN="$test_home/auth-failure.stdin" \
  "$fake_bin/claude-review" 'Review only.' >"$test_home/auth-failure.stdout" 2>"$test_home/auth-failure.stderr"; then
  printf '%s\n' 'Expected failed Claude authentication to block review.' >&2
  exit 1
fi
test ! -e "$test_home/auth-failure.args"
if grep -qF 'must never print' "$test_home/auth-failure.stderr"; then
  printf '%s\n' 'Raw authentication data leaked into review diagnostics.' >&2
  exit 1
fi

expect_bad_review_result() {
  failure_status=0
  PATH="$fake_bin:/usr/bin:/bin" HOME="$test_home" TMPDIR="$test_home" \
    CAPTURE_ARGS="$test_home/bad-result.args" CAPTURE_STDIN="$test_home/bad-result.stdin" \
    "$fake_bin/claude-review" 'Review only.' >"$test_home/bad-result.stdout" 2>"$test_home/bad-result.stderr" || failure_status=$?
  test "$failure_status" -eq "${1:-7}"
  test ! -s "$test_home/bad-result.stdout"
  if grep -qF UNVALIDATED_RESULT "$test_home/bad-result.stderr"; then
    printf '%s\n' 'Unvalidated provider text leaked into review diagnostics.' >&2
    exit 1
  fi
  retained_file="$(sed -n 's/^Retained Claude result: //p' "$test_home/bad-result.stderr")"
  test -f "$retained_file"
  retained_dir="$(dirname "$retained_file")"
  test "$(find "$retained_dir" -perm 700 -print)" = "$retained_dir"
  test "$(find "$retained_file" -perm 600 -print)" = "$retained_file"
  test ! -e "$retained_dir/prompt"
  test ! -e "$retained_dir/diff"
  rm -rf "$retained_dir"
}

jq -n '{type:"result",subtype:"success",is_error:false,permission_denials:[],modelUsage:{"claude-opus-5-6":{}},result:"UNVALIDATED_RESULT"}' >"$test_home/base-result.json"
for invalid_result in \
  '.subtype="error" | .is_error=true' \
  '.permission_denials=[{tool:"Write"}]' \
  '.modelUsage={"claude-opus-5":{}}' \
  '.modelUsage={"claude-opus-5-5":{}}' \
  '.modelUsage={"claude-fable-5-2":{}}' \
  '.modelUsage={"claude-opus-5-6":{},"claude-fable-5-2":{}}' \
  'del(.modelUsage)' \
  '.result=""'; do
  jq "$invalid_result" "$test_home/base-result.json" >"$test_home/bad-result.json"
  (FAKE_CLAUDE_RESULT="$test_home/bad-result.json" expect_bad_review_result)
done
printf '%s\n' 'UNVALIDATED_RESULT' >"$test_home/bad-result.json"
(FAKE_CLAUDE_RESULT="$test_home/bad-result.json" expect_bad_review_result)
cat "$test_home/base-result.json" "$test_home/base-result.json" >"$test_home/bad-result.json"
(FAKE_CLAUDE_RESULT="$test_home/bad-result.json" expect_bad_review_result)
(FAKE_CLAUDE_RESULT="$test_home/base-result.json" FAKE_CLAUDE_STATUS=23 expect_bad_review_result 23)
grep -qF 'provider exited 23' "$test_home/bad-result.stderr"

PATH="$fake_bin:/usr/bin:/bin" HOME="$test_home" TMPDIR="$test_home" \
  FAKE_CLAUDE_SLEEP=yes CAPTURE_PID="$test_home/claude-pid" \
  CAPTURE_ARGS="$test_home/signal.args" CAPTURE_STDIN="$test_home/signal.stdin" \
  "$fake_bin/claude-review" 'Review only.' >"$test_home/signal.stdout" 2>"$test_home/signal.stderr" &
wrapper_pid=$!
attempt=0
while [ ! -s "$test_home/claude-pid" ] && [ "$attempt" -lt 50 ]; do
  sleep 0.1
  attempt=$((attempt + 1))
done
test -s "$test_home/claude-pid"
provider_pid="$(cat "$test_home/claude-pid")"
kill -TERM "$wrapper_pid"
signal_status=0
wait "$wrapper_pid" || signal_status=$?
test "$signal_status" -eq 143
if kill -0 "$provider_pid" 2>/dev/null; then
  printf '%s\n' 'Interrupted review left its provider process running.' >&2
  exit 1
fi
grep -qF 'interrupted by signal' "$test_home/signal.stderr"
retained_file="$(sed -n 's/^Retained Claude result: //p' "$test_home/signal.stderr")"
test -f "$retained_file"
test ! -e "$(dirname "$retained_file")/prompt"
test ! -e "$(dirname "$retained_file")/diff"
rm -rf "$(dirname "$retained_file")"

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  FAKE_CLAUDE_HELP=none \
  CAPTURE_ARGS="$test_home/degraded-help.args" \
  CAPTURE_STDIN="$test_home/degraded-help.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/degraded-help.stdout" \
  2>"$test_home/degraded-help.stderr"; then
  printf '%s\n' 'Expected missing Claude safety capabilities to fail before inference.' >&2
  exit 1
fi
grep -qF 'installed CLI lacks --print' "$test_home/degraded-help.stderr"
test ! -e "$test_home/degraded-help.args"

PATH="$fake_bin:/usr/bin:/bin" HOME="$test_home" FAKE_CLAUDE_HELP=no-cache \
  CAPTURE_ARGS="$test_home/no-cache.args" CAPTURE_STDIN="$test_home/no-cache.stdin" \
  "$fake_bin/claude-review" 'Review only.' >"$test_home/no-cache.stdout" 2>"$test_home/no-cache.stderr"
grep -qF 'Review completed.' "$test_home/no-cache.stdout"
grep -qF 'installed CLI lacks --exclude-dynamic-system-prompt-sections' "$test_home/no-cache.stderr"
if grep -qxF -- '--exclude-dynamic-system-prompt-sections' "$test_home/no-cache.args"; then
  printf '%s\n' 'Unsupported cache optimization was passed to Claude.' >&2
  exit 1
fi

printf '%s\n' "unrelated" >"$review_repo/unrelated.txt"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_DIFF_PATH=tracked.txt \
  CAPTURE_ARGS="$test_home/scoped.args" \
  CAPTURE_STDIN="$test_home/scoped.stdin" \
  "$fake_bin/claude-review" "Review only." >/dev/null

grep -qF "=== git diff HEAD -- tracked.txt ===" "$test_home/scoped.stdin"
grep -qF "diff --git a/tracked.txt b/tracked.txt" "$test_home/scoped.stdin"
if grep -qF "unrelated.txt" "$test_home/scoped.stdin"; then
  printf '%s\n' "Scoped Claude review leaked an unrelated path." >&2
  exit 1
fi
rm -f "$review_repo/unrelated.txt"

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_DIFF_PATH=../tracked.txt \
  CAPTURE_ARGS="$test_home/parent-path.args" \
  CAPTURE_STDIN="$test_home/parent-path.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/parent-path.stdout" 2>"$test_home/parent-path.stderr"; then
  printf '%s\n' "Expected a parent-traversal review path to be rejected." >&2
  exit 1
fi

grep -qF "must be a relative path without parent traversal" \
  "$test_home/parent-path.stderr"
test ! -e "$test_home/parent-path.args"

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_DIFF_PATH=/tmp/tracked.txt \
  CAPTURE_ARGS="$test_home/absolute-path.args" \
  CAPTURE_STDIN="$test_home/absolute-path.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/absolute-path.stdout" 2>"$test_home/absolute-path.stderr"; then
  printf '%s\n' "Expected an absolute review path to be rejected." >&2
  exit 1
fi

grep -qF "must be a relative path without parent traversal" \
  "$test_home/absolute-path.stderr"
test ! -e "$test_home/absolute-path.args"

git checkout -- tracked.txt

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/empty-diff.args" \
  CAPTURE_STDIN="$test_home/empty-diff.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/empty-diff.stdout" 2>"$test_home/empty-diff.stderr"; then
  printf '%s\n' "Expected an empty default review diff to be rejected." >&2
  exit 1
fi

grep -qF "no tracked or untracked changes found" \
  "$test_home/empty-diff.stderr"
test ! -e "$test_home/empty-diff.args"

printf '%s\n' "new" >"$review_repo/untracked.txt"
git config status.showUntrackedFiles no

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/untracked.args" \
  CAPTURE_STDIN="$test_home/untracked.stdin" \
  "$fake_bin/claude-review" "Review only." >/dev/null

grep -qF "?? untracked.txt" "$test_home/untracked.stdin"

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_MAX_DIFF_BYTES=1 \
  CAPTURE_ARGS="$test_home/status-cap-claude.args" \
  CAPTURE_STDIN="$test_home/status-cap-claude.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/status-cap-claude.stdout" \
  2>"$test_home/status-cap-claude.stderr"; then
  printf '%s\n' "Expected Claude status evidence to count toward the cap." >&2
  exit 1
fi
grep -qF "above CLAUDE_REVIEW_MAX_DIFF_BYTES=1" \
  "$test_home/status-cap-claude.stderr"
test ! -e "$test_home/status-cap-claude.args"
rm -f "$review_repo/untracked.txt"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_MODE=audit \
  CAPTURE_ARGS="$test_home/audit.args" \
  CAPTURE_STDIN="$test_home/audit.stdin" \
  "$fake_bin/claude-review" "Review only." >/dev/null

grep -qF "=== git diff HEAD ===" "$test_home/audit.stdin"
if grep -qF "diff --git" "$test_home/audit.stdin"; then
  printf '%s\n' "Expected a clean-tree audit to send no Git diff." >&2
  exit 1
fi

for rejected_opus_model in claude-opus-4-8 claude-opus-5 claude-opus-5-5 opus \
  claude-opus-5-6-latest; do
  if PATH="$fake_bin:/usr/bin:/bin" \
    HOME="$test_home" \
    CLAUDE_REVIEW_MODEL="$rejected_opus_model" \
    CAPTURE_ARGS="$test_home/old-opus.args" \
    CAPTURE_STDIN="$test_home/old-opus.stdin" \
    "$fake_bin/claude-review" "Review only." \
    >"$test_home/old-opus.stdout" 2>"$test_home/old-opus.stderr"; then
    printf 'Expected Opus model ID or alias to be rejected: %s\n' \
      "$rejected_opus_model" >&2
    exit 1
  else
    test "$?" -eq 64
  fi

  grep -qF "model must be pinned to claude-opus-5-6 or claude-fable-5-2" \
    "$test_home/old-opus.stderr"
  test ! -e "$test_home/old-opus.args"
done

for rejected_fable_model in claude-fable-5 claude-fable-5-1; do
  rm -f "$test_home/old-fable.args" "$test_home/old-fable.stderr"
  if PATH="$fake_bin:/usr/bin:/bin" \
    HOME="$test_home" \
    CLAUDE_REVIEW_MODEL="$rejected_fable_model" \
    CAPTURE_ARGS="$test_home/old-fable.args" \
    CAPTURE_STDIN="$test_home/old-fable.stdin" \
    "$fake_bin/claude-review" "Review only." \
    >"$test_home/old-fable.stdout" 2>"$test_home/old-fable.stderr"; then
    printf 'Expected an older Fable model ID to be rejected: %s\n' \
      "$rejected_fable_model" >&2
    exit 1
  else
    test "$?" -eq 64
  fi

  grep -qF "model must be pinned to claude-opus-5-6 or claude-fable-5-2" \
    "$test_home/old-fable.stderr"
  test ! -e "$test_home/old-fable.args"
done

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_MODEL=fable \
  CAPTURE_ARGS="$test_home/fable-alias.args" \
  CAPTURE_STDIN="$test_home/fable-alias.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/fable-alias.stdout" \
  2>"$test_home/fable-alias.stderr"; then
  printf '%s\n' "Expected the bare Fable alias to be rejected." >&2
  exit 1
fi

grep -qF "model must be pinned to claude-opus-5-6 or claude-fable-5-2" \
  "$test_home/fable-alias.stderr"
test ! -e "$test_home/fable-alias.args"

printf '%s\n' "after-sol" >"$review_repo/tracked.txt"

PATH="$fake_bin:/usr/bin:/bin" \
  ASTRA_REVIEW_MODEL=unavailable ASTRA_REVIEW_EFFORT=max ASTRA_REVIEW_MODE=invalid \
  ASTRA_REVIEW_DIFF_PATH=../private ASTRA_REVIEW_MAX_DIFF_BYTES=1 \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/sol.args" \
  CAPTURE_STDIN="$test_home/sol.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." >/dev/null

grep -qxF "gpt-6.2-sol" "$test_home/sol.args"
grep -qxF 'model_reasoning_effort="xhigh"' "$test_home/sol.args"
grep -qxF "read-only" "$test_home/sol.args"
grep -qF "The calling orchestrator retains final integration" "$test_home/sol.stdin"
grep -qF "=== git diff HEAD ===" "$test_home/sol.stdin"
grep -qF "diff --git a/tracked.txt b/tracked.txt" "$test_home/sol.stdin"

# The installed Sol entry point keeps its exact model even with Astra settings.
PATH="$fake_bin:/usr/bin:/bin" \
  SOL_REVIEW_MODEL=gpt-6.2-sol ASTRA_REVIEW_MODEL=gpt-6.3-astra \
  CAPTURE_ARGS="$test_home/installed-sol.args" \
  CAPTURE_STDIN="$test_home/installed-sol.stdin" \
  "$test_home/.local/bin/sol-review" "Review only." >/dev/null
grep -qxF "gpt-6.2-sol" "$test_home/installed-sol.args"
grep -qxF 'model_reasoning_effort="xhigh"' "$test_home/installed-sol.args"
grep -qF "reviewer of Claude-authored code" "$test_home/installed-sol.stdin"
# Normal bounded Claude-authored reviews run Sol at high.
PATH="$fake_bin:/usr/bin:/bin" SOL_REVIEW_EFFORT=high \
  CAPTURE_ARGS="$test_home/installed-sol-high.args" \
  CAPTURE_STDIN="$test_home/installed-sol-high.stdin" \
  "$test_home/.local/bin/sol-review" "Review only." >/dev/null
grep -qxF 'model_reasoning_effort="high"' "$test_home/installed-sol-high.args"
grep -qF 'SOL_REVIEW_EFFORT=high sol-review' "$repo_dir/.agents/rules/reviews.md"
grep -qF 'Terra saves owner tokens' "$repo_dir/.agents/rules/terra.md"
grep -qF 'offered, not forced per step' "$repo_dir/.agents/rules/execution.md"

for invalid_model in gpt-6.1-sol gpt-6-sol gpt-5.6-sol gpt-6.2-astra gpt-6.3-astra gpt-6-luna gpt-5.6-terra gpt-6.1-terra sol unavailable; do
  if PATH="$fake_bin:/usr/bin:/bin" SOL_REVIEW_MODEL="$invalid_model" \
    CAPTURE_ARGS="$test_home/sol-invalid-model.args" \
    CAPTURE_STDIN="$test_home/sol-invalid-model.stdin" \
    "$test_home/.local/bin/sol-review" "Review only." \
    >"$test_home/sol-invalid-model.stdout" 2>"$test_home/sol-invalid-model.stderr"; then
    printf 'Expected Sol model override to fail closed: %s\n' "$invalid_model" >&2
    exit 1
  fi
  grep -qF "model must be pinned to gpt-6.2-sol" "$test_home/sol-invalid-model.stderr"
  test ! -e "$test_home/sol-invalid-model.args"
done

# Old, malformed, failed, or effort-incompatible catalogs must prevent inference.
printf '%s\n' '{"models":[{"slug":"gpt-5.6-sol"}]}' >"$test_home/old-models.json"
jq '.models[].slug |= (if . == "gpt-6.2-sol" then "gpt-6.1-sol" else "gpt-6.2-astra" end)' \
  "$FAKE_CODEX_CATALOG" >"$test_home/prior-models.json"
printf '%s\n' 'not-json' >"$test_home/invalid-models.json"
jq '.models[].supported_reasoning_levels = [{effort: "low"}]' \
  "$FAKE_CODEX_CATALOG" >"$test_home/low-only-models.json"
for helper in sol-review astra-review; do
  for catalog_case in prior old invalid low-only failed; do
    catalog_path="$test_home/$catalog_case-models.json"
    catalog_status=0
    if [ "$catalog_case" = failed ]; then
      catalog_path="$FAKE_CODEX_CATALOG"
      catalog_status=1
    fi
    review_status=0
    PATH="$fake_bin:/usr/bin:/bin" \
      FAKE_CODEX_CATALOG="$catalog_path" \
      FAKE_CODEX_CATALOG_STATUS="$catalog_status" \
      CAPTURE_ARGS="$test_home/catalog-$helper-$catalog_case.args" \
      CAPTURE_STDIN="$test_home/catalog-$helper-$catalog_case.stdin" \
      "$test_home/.local/bin/$helper" "Review only." \
      >"$test_home/catalog.stdout" 2>"$test_home/catalog.stderr" || review_status=$?
    test "$review_status" -eq 6
    grep -qF "review unavailable:" "$test_home/catalog.stderr"
    test ! -e "$test_home/catalog-$helper-$catalog_case.args"
  done
done

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  SOL_REVIEW_MAX_DIFF_BYTES=1 \
  CAPTURE_ARGS="$test_home/sol-oversized.args" \
  CAPTURE_STDIN="$test_home/sol-oversized.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." \
  >"$test_home/sol-oversized.stdout" \
  2>"$test_home/sol-oversized.stderr"; then
  printf '%s\n' "Expected an oversized Sol review diff to be rejected." >&2
  exit 1
fi

grep -qF "above SOL_REVIEW_MAX_DIFF_BYTES=1" \
  "$test_home/sol-oversized.stderr"
test ! -e "$test_home/sol-oversized.args"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  SOL_REVIEW_DIFF_PATH=tracked.txt \
  CAPTURE_ARGS="$test_home/sol-scoped.args" \
  CAPTURE_STDIN="$test_home/sol-scoped.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." >/dev/null

grep -qF "=== git diff HEAD -- tracked.txt ===" \
  "$test_home/sol-scoped.stdin"

printf '%s\n' "unrelated-sol" >"$review_repo/unrelated-sol.txt"
PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  SOL_REVIEW_DIFF_PATH=tracked.txt \
  CAPTURE_ARGS="$test_home/sol-private-scope.args" \
  CAPTURE_STDIN="$test_home/sol-private-scope.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." >/dev/null
if grep -qF "unrelated-sol.txt" "$test_home/sol-private-scope.stdin"; then
  printf '%s\n' "Scoped Sol review leaked an unrelated path." >&2
  exit 1
fi
rm -f "$review_repo/unrelated-sol.txt"

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  SOL_REVIEW_DIFF_PATH=../tracked.txt \
  CAPTURE_ARGS="$test_home/sol-parent.args" \
  CAPTURE_STDIN="$test_home/sol-parent.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." \
  >"$test_home/sol-parent.stdout" 2>"$test_home/sol-parent.stderr"; then
  printf '%s\n' "Expected a parent-traversal Sol review path to be rejected." >&2
  exit 1
fi

grep -qF "must be a relative path without parent traversal" \
  "$test_home/sol-parent.stderr"
test ! -e "$test_home/sol-parent.args"

git checkout -- tracked.txt

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/sol-empty.args" \
  CAPTURE_STDIN="$test_home/sol-empty.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." \
  >"$test_home/sol-empty.stdout" 2>"$test_home/sol-empty.stderr"; then
  printf '%s\n' "Expected an empty default Sol review diff to be rejected." >&2
  exit 1
fi

grep -qF "no tracked or untracked changes found" \
  "$test_home/sol-empty.stderr"
test ! -e "$test_home/sol-empty.args"

printf '%s\n' "status-only" >"$review_repo/sol-status-only.txt"
PATH="$fake_bin:/usr/bin:/bin" HOME="$test_home" \
  CAPTURE_ARGS="$test_home/sol-untracked.args" CAPTURE_STDIN="$test_home/sol-untracked.stdin" \
  "$repo_dir/scripts/sol-review.sh" 'Review only.' >/dev/null
grep -qF '?? sol-status-only.txt' "$test_home/sol-untracked.stdin"
if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  SOL_REVIEW_MAX_DIFF_BYTES=1 \
  CAPTURE_ARGS="$test_home/status-cap-sol.args" \
  CAPTURE_STDIN="$test_home/status-cap-sol.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." \
  >"$test_home/status-cap-sol.stdout" \
  2>"$test_home/status-cap-sol.stderr"; then
  printf '%s\n' "Expected Sol status evidence to count toward the cap." >&2
  exit 1
fi
grep -qF "above SOL_REVIEW_MAX_DIFF_BYTES=1" \
  "$test_home/status-cap-sol.stderr"
test ! -e "$test_home/status-cap-sol.args"
rm -f "$review_repo/sol-status-only.txt"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  SOL_REVIEW_MODE=audit \
  CAPTURE_ARGS="$test_home/sol-audit.args" \
  CAPTURE_STDIN="$test_home/sol-audit.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." >/dev/null

grep -qF "=== git diff HEAD ===" "$test_home/sol-audit.stdin"

unborn_repo="$test_home/unborn-repo"
mkdir -p "$unborn_repo"
git -c init.templateDir= -C "$unborn_repo" init -q
printf '%s\n' "first" >"$unborn_repo/first.txt"
git -C "$unborn_repo" add first.txt
printf '%s\n' "working-copy" >"$unborn_repo/first.txt"
cd "$unborn_repo"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/unborn-claude.args" \
  CAPTURE_STDIN="$test_home/unborn-claude.stdin" \
  "$fake_bin/claude-review" "Review only." >/dev/null

grep -qF "=== staged diff plus working-copy delta (unborn HEAD) ===" \
  "$test_home/unborn-claude.stdin"
grep -qF "diff --git a/first.txt b/first.txt" \
  "$test_home/unborn-claude.stdin"
grep -qF "+working-copy" "$test_home/unborn-claude.stdin"
grep -qxF "+first" "$test_home/unborn-claude.stdin"

PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CAPTURE_ARGS="$test_home/unborn-sol.args" \
  CAPTURE_STDIN="$test_home/unborn-sol.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." >/dev/null

grep -qF "=== staged diff plus working-copy delta (unborn HEAD) ===" \
  "$test_home/unborn-sol.stdin"
grep -qF "diff --git a/first.txt b/first.txt" \
  "$test_home/unborn-sol.stdin"
grep -qF "+working-copy" "$test_home/unborn-sol.stdin"
grep -qxF "+first" "$test_home/unborn-sol.stdin"

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  CLAUDE_REVIEW_DIFF_PATH=missing.txt \
  CAPTURE_ARGS="$test_home/unborn-missing-claude.args" \
  CAPTURE_STDIN="$test_home/unborn-missing-claude.stdin" \
  "$fake_bin/claude-review" "Review only." \
  >"$test_home/unborn-missing-claude.stdout" \
  2>"$test_home/unborn-missing-claude.stderr"; then
  printf '%s\n' "Expected missing unborn Claude scope to fail cleanly." >&2
  exit 1
fi
grep -qF "no tracked or untracked changes found" \
  "$test_home/unborn-missing-claude.stderr"
test ! -e "$test_home/unborn-missing-claude.args"

if PATH="$fake_bin:/usr/bin:/bin" \
  HOME="$test_home" \
  SOL_REVIEW_DIFF_PATH=missing.txt \
  CAPTURE_ARGS="$test_home/unborn-missing-sol.args" \
  CAPTURE_STDIN="$test_home/unborn-missing-sol.stdin" \
  "$repo_dir/scripts/sol-review.sh" "Review only." \
  >"$test_home/unborn-missing-sol.stdout" \
  2>"$test_home/unborn-missing-sol.stderr"; then
  printf '%s\n' "Expected missing unborn Sol scope to fail cleanly." >&2
  exit 1
fi
grep -qF "no tracked or untracked changes found" \
  "$test_home/unborn-missing-sol.stderr"
test ! -e "$test_home/unborn-missing-sol.args"

# Exercise the installed Astra entry point, including isolation from Sol settings.
cd "$review_repo"
printf '%s\n' "astra-change" >tracked.txt
astra_helper="$test_home/.local/bin/astra-review"
PATH="$fake_bin:/usr/bin:/bin" \
  SOL_REVIEW_MODEL=unavailable SOL_REVIEW_EFFORT=max SOL_REVIEW_MODE=invalid \
  SOL_REVIEW_DIFF_PATH=../private SOL_REVIEW_MAX_DIFF_BYTES=1 \
  CAPTURE_ARGS="$test_home/astra.args" \
  CAPTURE_STDIN="$test_home/astra.stdin" \
  "$astra_helper" "Review only." >/dev/null
grep -qxF "gpt-6.3-astra" "$test_home/astra.args"
grep -qxF 'model_reasoning_effort="high"' "$test_home/astra.args"
grep -qxF "read-only" "$test_home/astra.args"
grep -qxF -- "--ephemeral" "$test_home/astra.args"
grep -qF "The calling orchestrator retains final integration" "$test_home/astra.stdin"
grep -qF "+astra-change" "$test_home/astra.stdin"

printf '%s\n' "unrelated" >unrelated-astra.txt
PATH="$fake_bin:/usr/bin:/bin" \
  ASTRA_REVIEW_MODEL=gpt-6.3-astra ASTRA_REVIEW_DIFF_PATH=tracked.txt ASTRA_REVIEW_EFFORT=xhigh \
  CAPTURE_ARGS="$test_home/astra-scoped.args" \
  CAPTURE_STDIN="$test_home/astra-scoped.stdin" \
  "$astra_helper" "Review only." >/dev/null
grep -qxF 'model_reasoning_effort="xhigh"' "$test_home/astra-scoped.args"
grep -qF "=== git diff HEAD -- tracked.txt ===" "$test_home/astra-scoped.stdin"
if grep -qF "unrelated-astra.txt" "$test_home/astra-scoped.stdin"; then
  printf '%s\n' "Scoped Astra review leaked an unrelated path." >&2
  exit 1
fi
rm unrelated-astra.txt

for invalid_setting in \
  ASTRA_REVIEW_MODEL=gpt-6.2-astra \
  ASTRA_REVIEW_MODEL=gpt-6-astra \
  ASTRA_REVIEW_MODEL=gpt-6-sol \
  ASTRA_REVIEW_MODEL=gpt-6.2-sol \
  ASTRA_REVIEW_MODEL=gpt-6.1-terra \
  ASTRA_REVIEW_MODEL=astra \
  ASTRA_REVIEW_EFFORT=ultra \
  ASTRA_REVIEW_EFFORT=invalid \
  ASTRA_REVIEW_MODE=invalid \
  ASTRA_REVIEW_DIFF_PATH=../tracked.txt \
  ASTRA_REVIEW_DIFF_PATH=/tmp/tracked.txt \
  ASTRA_REVIEW_MAX_DIFF_BYTES=0 \
  ASTRA_REVIEW_MAX_DIFF_BYTES=1; do
  if env PATH="$fake_bin:/usr/bin:/bin" "$invalid_setting" \
    CAPTURE_ARGS="$test_home/astra-invalid.args" \
    CAPTURE_STDIN="$test_home/astra-invalid.stdin" \
    "$astra_helper" "Review only." \
    >"$test_home/astra-invalid.stdout" 2>"$test_home/astra-invalid.stderr"; then
    printf 'Expected Astra setting to fail closed: %s\n' "$invalid_setting" >&2
    exit 1
  fi
  grep -qF "Astra review unavailable:" "$test_home/astra-invalid.stderr"
  test ! -e "$test_home/astra-invalid.args"
done

# A renamed shared helper must not silently drop Astra's model or path scope.
cp "$astra_helper" "$fake_bin/unknown-review"
if PATH="$fake_bin:/usr/bin:/bin" ASTRA_REVIEW_DIFF_PATH=tracked.txt \
  CAPTURE_ARGS="$test_home/unknown-review.args" \
  CAPTURE_STDIN="$test_home/unknown-review.stdin" \
  "$fake_bin/unknown-review" "Review only." \
  >"$test_home/unknown-review.stdout" 2>"$test_home/unknown-review.stderr"; then
  printf '%s\n' "Expected an unknown helper name to fail closed." >&2
  exit 1
fi
grep -qF "invoke as sol-review or astra-review" "$test_home/unknown-review.stderr"
test ! -e "$test_home/unknown-review.args"

for invalid_effort in ultra invalid; do
  if PATH="$fake_bin:/usr/bin:/bin" SOL_REVIEW_EFFORT="$invalid_effort" \
    CAPTURE_ARGS="$test_home/sol-invalid-effort.args" \
    CAPTURE_STDIN="$test_home/sol-invalid-effort.stdin" \
    "$test_home/.local/bin/sol-review" "Review only." \
    >"$test_home/sol-invalid-effort.stdout" 2>"$test_home/sol-invalid-effort.stderr"; then
    printf '%s\n' "Expected invalid Sol effort to fail closed." >&2
    exit 1
  fi
  grep -qF "SOL_REVIEW_EFFORT must be" "$test_home/sol-invalid-effort.stderr"
  test ! -e "$test_home/sol-invalid-effort.args"
done

# An unavailable model must preserve the failure, with no hidden fallback call.
sol_status=0
PATH="$fake_bin:/usr/bin:/bin" FAKE_CODEX_STATUS=42 \
  CAPTURE_CALLS="$test_home/sol-failure.calls" \
  CAPTURE_ARGS="$test_home/sol-failure.args" \
  CAPTURE_STDIN="$test_home/sol-failure.stdin" \
  "$test_home/.local/bin/sol-review" "Review only." >/dev/null || sol_status=$?
test "$sol_status" -eq 42
test "$(wc -l <"$test_home/sol-failure.calls")" -eq 1
grep -qxF "gpt-6.2-sol" "$test_home/sol-failure.args"

astra_status=0
PATH="$fake_bin:/usr/bin:/bin" FAKE_CODEX_STATUS=42 \
  CAPTURE_CALLS="$test_home/astra-failure.calls" \
  CAPTURE_ARGS="$test_home/astra-failure.args" \
  CAPTURE_STDIN="$test_home/astra-failure.stdin" \
  "$astra_helper" "Review only." >/dev/null || astra_status=$?
test "$astra_status" -eq 42
test "$(wc -l <"$test_home/astra-failure.calls")" -eq 1
grep -qxF "gpt-6.3-astra" "$test_home/astra-failure.args"

git checkout -- tracked.txt
if PATH="$fake_bin:/usr/bin:/bin" \
  CAPTURE_ARGS="$test_home/astra-empty.args" \
  CAPTURE_STDIN="$test_home/astra-empty.stdin" \
  "$astra_helper" "Review only." \
  >"$test_home/astra-empty.stdout" 2>"$test_home/astra-empty.stderr"; then
  printf '%s\n' "Expected an empty Astra review to fail closed." >&2
  exit 1
fi
grep -qF "Set ASTRA_REVIEW_MODE=audit" "$test_home/astra-empty.stderr"
test ! -e "$test_home/astra-empty.args"

PATH="$fake_bin:/usr/bin:/bin" ASTRA_REVIEW_MODE=audit ASTRA_REVIEW_EFFORT=max \
  CAPTURE_ARGS="$test_home/astra-audit.args" \
  CAPTURE_STDIN="$test_home/astra-audit.stdin" \
  "$astra_helper" "Audit only." >/dev/null
grep -qxF 'model_reasoning_effort="max"' "$test_home/astra-audit.args"
grep -qF "=== git diff HEAD ===" "$test_home/astra-audit.stdin"

sh "$repo_dir/scripts/test-claude-task.sh"
# The refresh suite must ignore a caller's forced or redirected refresh.
SETUP_REFRESH_FORCE=1 SETUP_REFRESH_DATE=1999-01-01 \
  CODEX_SETUP_REPO="$test_home/caller-setup" \
  CODEX_SETUP_STATE_DIR="$test_home/caller-state" \
  sh "$repo_dir/scripts/test-refresh-global-setup.sh"

printf '%s\n' "All orchestration tests passed."
