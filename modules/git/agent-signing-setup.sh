#!/usr/bin/env bash
#
# agent-signing-setup
#
# Interactively writes the machine-specific files for agent signing (see
# modules/git/README.md): the public key, the agent directories, the git and jj
# settings that apply the key under them, and optionally an allowed signers
# file and the key's registration on GitHub. Safe to run again: each run
# rewrites the files from the answers given.

set -euo pipefail

SOCK="$HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
PUB="$CFG/git/agent_signing.pub"
INCLUDE="$CFG/git/agent_signing.gitconfig"
LOCAL="$CFG/git/config.local"
DIRS="$CFG/worktree-setup/agent-signing-dirs"
JJ_TOML="$CFG/jj/conf.d/agent-signing.toml"
SIGNERS="$CFG/git/allowed_signers"
SIGNERS_LOCAL="$CFG/git/allowed_signers.local"
SIGN="$HOME/.local/bin/agent-ssh-sign"

die() { echo "agent-signing-setup: $*" >&2; exit 1; }

confirm() {
    local answer
    read -r -p "$1 [y/N] " answer
    [[ "$answer" == [yY]* ]]
}

expand() {
    local dir="$1"
    [[ "$dir" == "~/"* ]] && dir="$HOME/${dir#"~/"}"
    echo "${dir%/}"
}

[[ -x "$SIGN" && -f "$INCLUDE" ]] || die "$SIGN or $INCLUDE is missing; run make switch first"

# 1. Public key
[[ -S "$SOCK" ]] || die "Secretive agent socket not found; install and start Secretive"
keys=()
while IFS= read -r line; do
    if [[ "$line" == ssh-* || "$line" == ecdsa-* ]]; then keys+=("$line"); fi
done < <(SSH_AUTH_SOCK="$SOCK" ssh-add -L 2>/dev/null || true)
((${#keys[@]} > 0)) || die "Secretive holds no key; create one (without authentication) in Secretive and run again"

if ((${#keys[@]} == 1)); then
    key="${keys[0]}"
    echo "Key: $key"
else
    echo "Keys in Secretive:"
    for i in "${!keys[@]}"; do echo "  $((i + 1))) ${keys[$i]}"; done
    read -r -p "Key to use [1-${#keys[@]}]: " n
    [[ "$n" =~ ^[0-9]+$ ]] && ((n >= 1 && n <= ${#keys[@]})) || die "invalid choice: $n"
    key="${keys[$((n - 1))]}"
fi
mkdir -p "$(dirname "$PUB")"
echo "$key" > "$PUB"
echo "Wrote $PUB"

# 2. Agent directories
default="~/.claude-worktrees"
[[ -f "$DIRS" ]] && default="$(paste -sd ' ' - < "$DIRS")"
read -r -p "Agent directories, separated by spaces [$default]: " input
read -r -a dirs <<< "${input:-$default}"
((${#dirs[@]} > 0)) || die "no agent directory given"

mkdir -p "$(dirname "$DIRS")"
printf '%s\n' "${dirs[@]}" > "$DIRS"
echo "Wrote $DIRS"

# 3. git: drop includes from earlier runs, then add one per directory
touch "$LOCAL"
while read -r name value; do
    [[ "$value" == "$INCLUDE" ]] || continue
    # --get-regexp prints the section name lowercased; --remove-section wants it as written.
    name="${name#includeif.}"
    git config --file "$LOCAL" --remove-section "includeIf.${name%.path}" 2>/dev/null || true
done < <(git config --file "$LOCAL" --get-regexp '^includeif\.gitdir:.*\.path$' || true)
for dir in "${dirs[@]}"; do
    git config --file "$LOCAL" --add "includeIf.gitdir:$(expand "$dir")/.path" "$INCLUDE"
done
echo "Updated $LOCAL"

# 4. jj
mkdir -p "$(dirname "$JJ_TOML")"
{
    echo "# Written by agent-signing-setup"
    echo "[[--scope]]"
    printf -- '--when.repositories = ['
    sep=""
    for dir in "${dirs[@]}"; do printf '%s"%s"' "$sep" "$(expand "$dir")"; sep=", "; done
    echo "]"
    echo "[--scope.signing]"
    echo "key = \"$PUB\""
    echo "backends.ssh.program = \"$SIGN\""
} > "$JJ_TOML"
echo "Wrote $JJ_TOML"

# 5. Optional: verify agent signatures locally
if confirm "Add the key to an allowed signers file for local verification?"; then
    # Not --global: it ignores ~/.config/git/config when ~/.gitconfig exists. -C / skips repo-local config.
    email="$(git -C / config user.email)" || die "git user.email is not set"
    { cat "$SIGNERS" 2>/dev/null; echo "$email $key"; } > "$SIGNERS_LOCAL"
    git config --file "$LOCAL" gpg.ssh.allowedSignersFile "$SIGNERS_LOCAL"
    echo "Wrote $SIGNERS_LOCAL"
fi

# 6. Optional: register on GitHub
if command -v gh >/dev/null && confirm "Register the key on GitHub as a Signing Key (gh ssh-key add)?"; then
    gh ssh-key add "$PUB" --type signing --title "agent-signing $(hostname -s)"
fi

# 7. Check
if echo test | "$SIGN" -Y sign -n git -f "$PUB" 2>/dev/null | grep -q -- '-----BEGIN SSH SIGNATURE-----'; then
    echo "Signing works."
else
    die "signing test failed: echo test | $SIGN -Y sign -n git -f $PUB"
fi
echo "Existing worktrees under the agent directories need ~/.local/share/worktree-setup/setup-worktree.sh run inside them."
