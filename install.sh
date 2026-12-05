#!/bin/sh
# Install src/ as the duxTranslate plugin of Dux Shell 2.x.
set -eu

usage() {
	cat <<'EOF'
Usage: install.sh [--link] [--force]

--link   symlink src/ instead of copying (edits in the repo apply after a reload)
--force  replace an existing plugin directory that is not duxTranslate
EOF
	exit "${1:-0}"
}

link=0
force=0
while [ $# -gt 0 ]; do
	case "$1" in
	--link) link=1 ;;
	--force) force=1 ;;
	-h | --help) usage ;;
	*) usage 1 ;;
	esac
	shift
done

id=duxTranslate
repo_url="https://github.com/exec-cmd/dux-translator/archive/refs/heads/main.tar.gz"
remote=0
src_dir=""

if [ -f "$0" ]; then
	repo=$(cd "$(dirname "$0")" && pwd)
	if [ -f "$repo/src/plugin.json" ]; then
		src_dir=$repo/src
	fi
fi

tmp=""
cleanup() {
	if [ -n "$tmp" ] && [ -d "$tmp" ]; then
		rm -rf "$tmp"
	fi
}
trap cleanup EXIT INT TERM

if [ -z "$src_dir" ]; then
	if [ "$link" -eq 1 ]; then
		echo "error: --link requires a local clone of the repository" >&2
		exit 1
	fi
	if ! command -v tar >/dev/null 2>&1; then
		echo "error: tar is required to extract the archive" >&2
		exit 1
	fi
	remote=1
	tmp=$(mktemp -d)
	echo "Downloading Dux Translate..."
	if command -v curl >/dev/null 2>&1; then
		curl -fsSL "$repo_url" | tar -xz -C "$tmp" --strip-components=1
	elif command -v wget >/dev/null 2>&1; then
		wget -qO- "$repo_url" | tar -xz -C "$tmp" --strip-components=1
	else
		echo "error: curl or wget is required to download Dux Translate" >&2
		exit 1
	fi
	src_dir=$tmp/src
	if [ ! -f "$src_dir/plugin.json" ]; then
		echo "error: downloaded archive did not contain src/plugin.json" >&2
		exit 1
	fi
fi

config=${XDG_CONFIG_HOME:-$HOME/.config}
base=$config/dms/plugins
dest=$base/$id

# Before 2.0 the plugin was dmsTranslate. Remove it, or both would show up in the shell.
old=$base/dmsTranslate
if { [ -e "$old" ] || [ -L "$old" ]; } && { [ ! -e "$old/plugin.json" ] || grep -q '"id": "dmsTranslate"' "$old/plugin.json"; }; then
	rm -rf "$old"
	echo "removed old plugin $old"
	echo "migrate: enable Dux Translate in Settings -> Plugins; settings and keys are copied on first load."
	echo "         add the Dux Translate widget to the bar again and change the keybind id to $id."
fi

if [ -e "$dest" ] || [ -L "$dest" ]; then
	if [ "$force" -eq 0 ] && ! grep -q "\"id\": \"$id\"" "$dest/plugin.json" 2>/dev/null; then
		echo "$dest exists and is not $id; use --force to replace it" >&2
		exit 1
	fi
	rm -rf "$dest"
fi

mkdir -p "$base"
if [ "$link" -eq 1 ]; then
	ln -s "$src_dir" "$dest"
else
	cp -R "$src_dir" "$dest"
fi

echo "installed $dest"
if [ "$remote" -eq 1 ] && [ -r /dev/tty ] && command -v dms >/dev/null 2>&1; then
	printf "Reload plugin now with 'dms ipc call plugins reload %s'? [Y/n] " "$id" >/dev/tty
	if IFS= read -r reply </dev/tty; then
		case "$reply" in
		"" | [Yy] | [Yy][Ee][Ss])
			if dms ipc call plugins reload "$id"; then
				echo "reloaded $id"
				exit 0
			else
				echo "warning: reload failed; run: dms ipc call plugins reload $id" >&2
				exit 0
			fi
			;;
		esac
	fi
fi
echo "reload: dms ipc call plugins reload $id (or Settings -> Plugins -> Scan for Plugins)"
