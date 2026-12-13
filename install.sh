#!/usr/bin/env bash
# Link this repository's git configuration into the current user's home.
# Safe to run more than once: existing links are replaced, real files are backed up.

set -eu

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
target_dir=$config_home/git
backup_suffix=.backup.$(date +%Y%m%d%H%M%S)

dry_run=0
for arg in "$@"; do
	case $arg in
		--dry-run) dry_run=1 ;;
		-h|--help)
			printf 'usage: %s [--dry-run]\n' "${0##*/}"
			exit 0
			;;
		*)
			printf 'unknown option: %s\n' "$arg" >&2
			exit 2
			;;
	esac
done

link_file() {
	src=$1
	dst=$2
	if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
		printf 'ok      %s\n' "$dst"
		return 0
	fi
	if [ -e "$dst" ] && [ ! -L "$dst" ]; then
		printf 'backup  %s -> %s%s\n' "$dst" "$dst" "$backup_suffix"
		if [ "$dry_run" -eq 0 ]; then
			mv -- "$dst" "$dst$backup_suffix"
		fi
	fi
	printf 'link    %s -> %s\n' "$dst" "$src"
	if [ "$dry_run" -eq 0 ]; then
		mkdir -p -- "$(dirname -- "$dst")"
		ln -sfn -- "$src" "$dst"
	fi
}

link_file "$repo_dir/.gitconfig" "$HOME/.gitconfig"
link_file "$repo_dir/config/git/aliases" "$target_dir/aliases"
link_file "$repo_dir/config/git/ignore" "$target_dir/ignore"

if [ "$dry_run" -eq 0 ]; then
	printf '\nDone. Open a new shell and run: git config --global --list\n'
else
	printf '\nDry run only. Nothing was written.\n'
fi
