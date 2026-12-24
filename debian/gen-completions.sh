#!/bin/sh
# Generate fnm's shell completions into a package root.
#
# Usage: gen-completions.sh <fnm-binary> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions.
set -eu

BIN=$1
ROOT=$2

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

# fnm reads FNM_* settings and the home directory for some option defaults;
# run it with a clean, fixed environment so nothing from the build machine
# ends up in the completions.
run() {
    env -i PATH=/usr/bin:/bin HOME=/nonexistent "$BIN" completions --shell "$1"
}

# Write to files, never to a pipe that may close early: clap panics on EPIPE.
run bash > "$BASH_DIR/fnm"
run zsh > "$ZSH_DIR/_fnm"
run fish > "$FISH_DIR/fnm.fish"

# Fail loudly if the output format changes or a shell goes missing.
grep -q 'complete .* fnm$' "$BASH_DIR/fnm"
grep -q '^#compdef fnm$' "$ZSH_DIR/_fnm"
grep -q '^complete -c fnm ' "$FISH_DIR/fnm.fish"

chmod 644 "$BASH_DIR/fnm" "$ZSH_DIR/_fnm" "$FISH_DIR/fnm.fish"
