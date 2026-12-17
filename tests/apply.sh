#!/usr/bin/env bash
# Apply agent-configs packages to throwaway homes using rsync, GNU Stow, and
# chezmoi import. Never touches the real home.
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin"

path=$work/bin:/usr/bin:/bin:/usr/sbin:/sbin

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
ok() { printf 'ok: %s\n' "$*"; }

bad_files=$(find "$repo/packages" \( -name '.chezmoi*' -o -name '*.tmpl' -o -name 'dot_*' -o -name '.stow*' \) -print)
[[ -z $bad_files ]] || fail "manager-specific files found in packages/: $bad_files"
ok "no manager-specific files in packages/"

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

pkgs=(agents agents-gemini agents-gemini-sidecars agents-claude)

seed_existing() {
	local h=$1
	mkdir -p "$h/.gemini/config/sidecars/local-job" "$h/.agents/skills/local-skill" "$h/.claude"
	printf '{"remoteControlHostname":"keep-host"}\n' >"$h/.gemini/config/config.json"
	printf '{"mcpServers":{"local":{"command":"keep"}}}\n' >"$h/.gemini/config/mcp_config.json"
	printf '{"mcpServers":{"local":{"command":"keep"}}}\n' >"$h/.gemini/settings.json"
	printf '{"local":true}\n' >"$h/.gemini/config/sidecars/local-job/sidecar.json"
	printf '# local skill\n' >"$h/.agents/skills/local-skill/SKILL.md"
	printf '{"local":true}\n' >"$h/.claude/settings.json"
}

verify_home() {
	local h=$1
	local label=$2

	[[ -f $h/.agents/AGENTS.md ]] || fail "$label: missing ~/.agents/AGENTS.md"
	[[ -f $h/.agents/skills/eli5/SKILL.md ]] || fail "$label: missing ~/.agents/skills/eli5/SKILL.md"
	[[ -f $h/.gemini/GEMINI.md ]] || fail "$label: missing ~/.gemini/GEMINI.md"
	[[ -f $h/.gemini/config/sidecars/portfolio-pr-check/sidecar.json ]] ||
		fail "$label: missing sidecar portfolio-pr-check"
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
	[[ $(cat "$h/.claude/settings.json") == '{"local":true}' ]] ||
		fail "$label: unmanaged ~/.claude/settings.json was changed"
	ok "$label: managed agent files applied and unmanaged runtime files preserved"
}

# --- Mode 1: Plain copy (rsync) ---
home_rsync=$work/home-rsync
seed_existing "$home_rsync"
for pkg in "${pkgs[@]}"; do
	clean "$home_rsync" rsync -aO "$repo/packages/$pkg/" "$home_rsync/"
done
second_rsync=""
for pkg in "${pkgs[@]}"; do
	out=$(clean "$home_rsync" rsync -aiO "$repo/packages/$pkg/" "$home_rsync/")
	second_rsync+=$out
done
[[ -z $second_rsync ]] || fail "rsync: second apply changed: $second_rsync"
ok "rsync: applies cleanly and is idempotent"
verify_home "$home_rsync" "rsync"

# --- Mode 2: GNU Stow (--no-folding) ---
if [[ $has_stow == 1 ]]; then
	home_stow=$work/home-stow
	seed_existing "$home_stow"
	clean "$home_stow" stow --no-folding -d "$repo/packages" -t "$home_stow" "${pkgs[@]}"
	[[ -L $home_stow/.agents/AGENTS.md ]] || fail "stow: ~/.agents/AGENTS.md is not a symlink"
	[[ -L $home_stow/.gemini/GEMINI.md ]] || fail "stow: ~/.gemini/GEMINI.md is not a symlink"
	[[ ! -L $home_stow/.agents ]] || fail "stow: ~/.agents was folded"
	[[ ! -L $home_stow/.agents/skills ]] || fail "stow: ~/.agents/skills was folded"
	[[ ! -L $home_stow/.gemini ]] || fail "stow: ~/.gemini was folded"
	[[ ! -L $home_stow/.gemini/config ]] || fail "stow: ~/.gemini/config was folded"
	[[ ! -L $home_stow/.gemini/config/sidecars ]] || fail "stow: ~/.gemini/config/sidecars was folded"
	[[ ! -L $home_stow/.claude ]] || fail "stow: ~/.claude was folded"
	clean "$home_stow" stow --no-folding --restow -d "$repo/packages" -t "$home_stow" "${pkgs[@]}"
	ok "stow: applies with --no-folding and restows cleanly"
	verify_home "$home_stow" "stow"
else
	ok "stow: skipped (not installed; set REQUIRE_STOW=1 to enforce)"
fi

# --- Mode 3: chezmoi import ---
if [[ $has_chezmoi == 1 ]]; then
	home_chezmoi=$work/home-chezmoi
	seed_existing "$home_chezmoi"
	clean "$home_chezmoi" chezmoi init </dev/null
	for pkg in "${pkgs[@]}"; do
		archive=$work/$pkg.tar
		COPYFILE_DISABLE=1 tar -C "$repo/packages/$pkg" -cf "$archive" .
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
