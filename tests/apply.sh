#!/usr/bin/env bash
# Apply core packages plus a selective subset of catalog skills and sidecars to
# throwaway homes using rsync, GNU Stow, and chezmoi import. Never touches the real home.
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin"

path=$work/bin:/usr/bin:/bin:/usr/sbin:/sbin

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
ok() { printf 'ok: %s\n' "$*"; }

bad_files=$(find "$repo/packages" "$repo/catalog" \( -name '.chezmoi*' -o -name '*.tmpl' -o -name 'dot_*' -o -name '.stow*' \) -print)
[[ -z $bad_files ]] || fail "manager-specific files found in packages/ or catalog/: $bad_files"
ok "no manager-specific files in packages/ or catalog/"

copy_tool() {
	local tool=$1
	local bin_path
	if bin_path=$(command -v "$tool" 2>/dev/null); then
		ln -s "$bin_path" "$work/bin/$tool"
		return 0
	fi
	return 1
}

has_stow=0
if copy_tool stow; then
	has_stow=1
elif [[ ${REQUIRE_STOW:-0} == 1 ]]; then
	fail "stow is required (REQUIRE_STOW=1) but not installed"
fi

has_chezmoi=0
if copy_tool chezmoi; then
	has_chezmoi=1
elif [[ ${REQUIRE_CHEZMOI:-0} == 1 ]]; then
	fail "chezmoi is required (REQUIRE_CHEZMOI=1) but not installed"
fi

clean() {
	local h=$1
	shift
	env -i HOME="$h" USERPROFILE="$h" PATH="$path" TERM=dumb LANG="${LANG:-C.UTF-8}" "$@"
}

core_pkgs=(agents agents-gemini agents-claude)
selected_skills=(eli5 my-writing-style)
selected_rules=(git-safety)
selected_sidecars=(monthly-subscription-check)

selected_dirs=()
for p in "${core_pkgs[@]}"; do selected_dirs+=("$repo/packages/$p"); done
for s in "${selected_skills[@]}"; do selected_dirs+=("$repo/catalog/skills/$s"); done
for r in "${selected_rules[@]}"; do selected_dirs+=("$repo/catalog/rules/$r"); done
for c in "${selected_sidecars[@]}"; do selected_dirs+=("$repo/catalog/sidecars/$c"); done

seed_existing() {
	local h=$1
	mkdir -p "$h/.gemini/config/sidecars/local-job" "$h/.agents/skills/local-skill" "$h/.agents/rules" "$h/.claude"
	printf '{"remoteControlHostname":"keep-host"}\n' >"$h/.gemini/config/config.json"
	printf '{"mcpServers":{"local":{"command":"keep"}}}\n' >"$h/.gemini/config/mcp_config.json"
	printf '{"mcpServers":{"local":{"command":"keep"}}}\n' >"$h/.gemini/settings.json"
	printf '{"local":true}\n' >"$h/.gemini/config/sidecars/local-job/sidecar.json"
	printf '# local skill\n' >"$h/.agents/skills/local-skill/SKILL.md"
	printf '# local rule\n' >"$h/.agents/rules/local-rule.md"
	printf '{"local":true}\n' >"$h/.claude/settings.json"
}

verify_home() {
	local h=$1
	local label=$2

	[[ -f $h/.agents/AGENTS.md ]] || fail "$label: missing ~/.agents/AGENTS.md"
	[[ -f $h/.agents/skills/eli5/SKILL.md ]] || fail "$label: missing selected skill eli5"
	[[ -f $h/.agents/skills/my-writing-style/SKILL.md ]] || fail "$label: missing selected skill my-writing-style"
	[[ ! -e $h/.agents/skills/tailor-resume ]] || fail "$label: unselected skill tailor-resume was installed"
	[[ -f $h/.agents/rules/git-safety.md ]] || fail "$label: missing selected rule git-safety"
	[[ ! -e $h/.agents/rules/plain-writing.md ]] || fail "$label: unselected rule plain-writing was installed"
	[[ -f $h/.gemini/GEMINI.md ]] || fail "$label: missing ~/.gemini/GEMINI.md"
	[[ -f $h/.gemini/config/sidecars/monthly-subscription-check/sidecar.json ]] ||
		fail "$label: missing selected sidecar monthly-subscription-check"
	[[ -f $h/.claude/CLAUDE.md ]] || fail "$label: missing ~/.claude/CLAUDE.md"

	[[ $(cat "$h/.gemini/config/config.json") == '{"remoteControlHostname":"keep-host"}' ]] ||
		fail "$label: unmanaged ~/.gemini/config/config.json was changed"
	[[ $(cat "$h/.gemini/config/mcp_config.json") == '{"mcpServers":{"local":{"command":"keep"}}}' ]] ||
		fail "$label: unmanaged ~/.gemini/config/mcp_config.json was changed"
	[[ $(cat "$h/.gemini/settings.json") == '{"mcpServers":{"local":{"command":"keep"}}}' ]] ||
		fail "$label: unmanaged ~/.gemini/settings.json was changed"
	[[ $(cat "$h/.gemini/config/sidecars/local-job/sidecar.json") == '{"local":true}' ]] ||
		fail "$label: unmanaged local sidecar was changed"
	[[ $(cat "$h/.agents/skills/local-skill/SKILL.md") == "# local skill" ]] ||
		fail "$label: unmanaged local skill was changed"
	[[ $(cat "$h/.agents/rules/local-rule.md") == "# local rule" ]] ||
		fail "$label: unmanaged local rule was changed"
	[[ $(cat "$h/.claude/settings.json") == '{"local":true}' ]] ||
		fail "$label: unmanaged ~/.claude/settings.json was changed"
	ok "$label: selected items applied, unselected omitted, and unmanaged files preserved"
}

# --- Mode 1: Plain copy (rsync) ---
home_rsync=$work/home-rsync
seed_existing "$home_rsync"
for dir in "${selected_dirs[@]}"; do
	clean "$home_rsync" rsync -aO "$dir/" "$home_rsync/"
done
second_rsync=""
for dir in "${selected_dirs[@]}"; do
	out=$(clean "$home_rsync" rsync -aiO "$dir/" "$home_rsync/")
	second_rsync+=$out
done
[[ -z $second_rsync ]] || fail "rsync: second apply changed: $second_rsync"
ok "rsync: applies cleanly and is idempotent"
verify_home "$home_rsync" "rsync"

# --- Mode 2: GNU Stow (--no-folding) ---
if [[ $has_stow == 1 ]]; then
	home_stow=$work/home-stow
	seed_existing "$home_stow"
	clean "$home_stow" stow --no-folding -d "$repo/packages" -t "$home_stow" "${core_pkgs[@]}"
	clean "$home_stow" stow --no-folding -d "$repo/catalog/skills" -t "$home_stow" "${selected_skills[@]}"
	clean "$home_stow" stow --no-folding -d "$repo/catalog/rules" -t "$home_stow" "${selected_rules[@]}"
	clean "$home_stow" stow --no-folding -d "$repo/catalog/sidecars" -t "$home_stow" "${selected_sidecars[@]}"
	[[ -L $home_stow/.agents/AGENTS.md ]] || fail "stow: ~/.agents/AGENTS.md is not a symlink"
	[[ -L $home_stow/.agents/skills/eli5/SKILL.md ]] || fail "stow: selected skill eli5 is not a symlink"
	[[ -L $home_stow/.agents/rules/git-safety.md ]] || fail "stow: selected rule git-safety is not a symlink"
	[[ -L $home_stow/.gemini/GEMINI.md ]] || fail "stow: ~/.gemini/GEMINI.md is not a symlink"
	[[ ! -L $home_stow/.agents ]] || fail "stow: ~/.agents was folded"
	[[ ! -L $home_stow/.agents/skills ]] || fail "stow: ~/.agents/skills was folded"
	[[ ! -L $home_stow/.agents/rules ]] || fail "stow: ~/.agents/rules was folded"
	[[ ! -L $home_stow/.gemini ]] || fail "stow: ~/.gemini was folded"
	[[ ! -L $home_stow/.gemini/config ]] || fail "stow: ~/.gemini/config was folded"
	[[ ! -L $home_stow/.gemini/config/sidecars ]] || fail "stow: ~/.gemini/config/sidecars was folded"
	[[ ! -L $home_stow/.claude ]] || fail "stow: ~/.claude was folded"
	clean "$home_stow" stow --no-folding --restow -d "$repo/packages" -t "$home_stow" "${core_pkgs[@]}"
	clean "$home_stow" stow --no-folding --restow -d "$repo/catalog/skills" -t "$home_stow" "${selected_skills[@]}"
	clean "$home_stow" stow --no-folding --restow -d "$repo/catalog/rules" -t "$home_stow" "${selected_rules[@]}"
	clean "$home_stow" stow --no-folding --restow -d "$repo/catalog/sidecars" -t "$home_stow" "${selected_sidecars[@]}"
	ok "stow: applies selective catalog with --no-folding and restows cleanly"
	verify_home "$home_stow" "stow"
	clean "$home_stow" stow -D -d "$repo/catalog/skills" -t "$home_stow" eli5
	[[ ! -e $home_stow/.agents/skills/eli5/SKILL.md ]] || fail "stow -D: eli5 skill was not removed"
	[[ -L $home_stow/.agents/skills/my-writing-style/SKILL.md ]] || fail "stow -D: sibling skill was affected"
	[[ $(cat "$home_stow/.agents/skills/local-skill/SKILL.md") == "# local skill" ]] ||
		fail "stow -D: unmanaged local skill was affected"
	clean "$home_stow" stow -D -d "$repo/catalog/rules" -t "$home_stow" git-safety
	[[ ! -e $home_stow/.agents/rules/git-safety.md ]] || fail "stow -D: git-safety rule was not removed"
	[[ $(cat "$home_stow/.agents/rules/local-rule.md") == "# local rule" ]] ||
		fail "stow -D: unmanaged local rule was affected"
	ok "stow: uninstalls single catalog items cleanly without affecting siblings or local files"
else
	ok "stow: skipped (not installed; set REQUIRE_STOW=1 to enforce)"
fi

# --- Mode 3: chezmoi import ---
if [[ $has_chezmoi == 1 ]]; then
	home_chezmoi=$work/home-chezmoi
	seed_existing "$home_chezmoi"
	clean "$home_chezmoi" chezmoi init </dev/null
	idx=0
	for dir in "${selected_dirs[@]}"; do
		idx=$((idx + 1))
		archive=$work/item-$idx.tar
		COPYFILE_DISABLE=1 tar -C "$dir" -cf "$archive" .
		clean "$home_chezmoi" chezmoi import --destination "$home_chezmoi" "$archive"
	done
	clean "$home_chezmoi" chezmoi apply --force </dev/null
	clean "$home_chezmoi" chezmoi verify || fail "chezmoi: verify found differences"
	changes=$(clean "$home_chezmoi" chezmoi apply --verbose </dev/null)
	[[ -z $changes ]] || fail "chezmoi: second apply changed: $changes"
	appledouble=$(find "$home_chezmoi" -name '._*' -print)
	[[ -z $appledouble ]] || fail "chezmoi: AppleDouble files leaked: $appledouble"
	ok "chezmoi: import, apply, verify, and second apply clean"
	verify_home "$home_chezmoi" "chezmoi"
else
	ok "chezmoi: skipped (not installed; set REQUIRE_CHEZMOI=1 to enforce)"
fi
