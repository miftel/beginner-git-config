#!/usr/bin/env bash
# Regression tests for install.sh and scripts/doctor.sh.
# Each test runs in a throwaway HOME so real dotfiles are never touched.

set -eu

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp_root=$(mktemp -d)
trap 'rm -rf -- "$tmp_root"' EXIT

passed=0
failed=0

assert_eq() {
	label=$1
	want=$2
	got=$3
	if [ "$want" = "$got" ]; then
		passed=$((passed + 1))
		printf 'ok   %s\n' "$label"
	else
		failed=$((failed + 1))
		printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$label" "$want" "$got"
	fi
}

assert_file() {
	label=$1
	path=$2
	if [ -f "$path" ]; then
		passed=$((passed + 1))
		printf 'ok   %s\n' "$label"
	else
		failed=$((failed + 1))
		printf 'FAIL %s (missing %s)\n' "$label" "$path"
	fi
}

new_home() {
	name=$1
	home=$tmp_root/$name
	mkdir -p -- "$home"
	printf '%s\n' "$home"
}

count_backups() {
	find "$1" -name '.gitconfig.backup.*' | wc -l | tr -d ' '
}

test_dry_run_writes_nothing() {
	home=$(new_home dry)
	HOME=$home XDG_CONFIG_HOME=$home/.config "$repo_dir/install.sh" --dry-run >/dev/null
	if [ -e "$home/.gitconfig" ]; then
		failed=$((failed + 1))
		printf 'FAIL dry run created ~/.gitconfig\n'
	else
		passed=$((passed + 1))
		printf 'ok   dry run leaves home untouched\n'
	fi
}

test_install_links_files() {
	home=$(new_home link)
	HOME=$home XDG_CONFIG_HOME=$home/.config "$repo_dir/install.sh" >/dev/null
	assert_file "global config linked" "$home/.gitconfig"
	assert_file "aliases linked" "$home/.config/git/aliases"
	assert_file "ignore list linked" "$home/.config/git/ignore"
}

test_install_is_idempotent() {
	home=$(new_home again)
	HOME=$home XDG_CONFIG_HOME=$home/.config "$repo_dir/install.sh" >/dev/null
	HOME=$home XDG_CONFIG_HOME=$home/.config "$repo_dir/install.sh" >/dev/null
	assert_eq "second run makes no backup" "0" "$(count_backups "$home")"
}

test_existing_file_is_backed_up() {
	home=$(new_home backup)
	printf '[user]\n\tname = Old\n' > "$home/.gitconfig"
	HOME=$home XDG_CONFIG_HOME=$home/.config "$repo_dir/install.sh" >/dev/null
	assert_eq "previous config kept as backup" "1" "$(count_backups "$home")"
}

test_unknown_flag_exits_two() {
	home=$(new_home flags)
	status=0
	HOME=$home "$repo_dir/install.sh" --nope >/dev/null 2>&1 || status=$?
	assert_eq "unknown flag exit code" "2" "$status"
}

test_doctor_reports_missing_config() {
	home=$(new_home doctor)
	status=0
	HOME=$home XDG_CONFIG_HOME=$home/.config "$repo_dir/scripts/doctor.sh" >/dev/null || status=$?
	assert_eq "doctor fails without config" "1" "$status"
}

test_dry_run_writes_nothing
test_install_links_files
test_install_is_idempotent
test_existing_file_is_backed_up
test_unknown_flag_exits_two
test_doctor_reports_missing_config

printf '\n%d passed, %d failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
