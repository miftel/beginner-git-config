#!/usr/bin/env bash
# Print a short health report for the git configuration installed by install.sh.
# Exit status is 0 when every check passes and 1 when something needs attention.

set -u

config_home=${XDG_CONFIG_HOME:-$HOME/.config}
global_config=$HOME/.gitconfig
aliases_file=$config_home/git/aliases
ignore_file=$config_home/git/ignore

failures=0

report() {
	status=$1
	label=$2
	detail=${3:-}
	printf '%-6s %-22s %s\n' "$status" "$label" "$detail"
}

check_file() {
	path=$1
	label=$2
	if [ -f "$path" ]; then
		report ok "$label" "$path"
	else
		report fail "$label" "missing: $path"
		failures=$((failures + 1))
	fi
}

check_setting() {
	key=$1
	want=$2
	got=$(git config --global --get "$key" 2>/dev/null || true)
	if [ "$got" = "$want" ]; then
		report ok "$key" "$got"
	else
		report fail "$key" "expected '$want', got '${got:-<unset>}'"
		failures=$((failures + 1))
	fi
}

printf 'git configuration report\n\n'
check_file "$global_config" "global config"
check_file "$aliases_file" "aliases module"
check_file "$ignore_file" "ignore list"
printf '\n'
check_setting pull.rebase true
check_setting merge.ff only
check_setting init.defaultBranch main
check_setting core.excludesFile '~/.config/git/ignore'
printf '\n'
if [ "$failures" -eq 0 ]; then
	printf 'all checks passed\n'
	exit 0
fi
printf '%d check(s) failed; run ./install.sh to repair\n' "$failures"
exit 1
