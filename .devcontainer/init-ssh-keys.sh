#!/usr/bin/env bash
# Runs on the HOST via devcontainer initializeCommand.
# Ensures a devcontainer-only ed25519 keypair exists in the host's ~/.ssh,
# generating it when the private key file is missing or empty.
# Usage: init-ssh-keys.sh <host ~/.ssh directory>
set -euo pipefail

ssh_dir="${1:?usage: init-ssh-keys.sh <ssh dir>}"
key="${ssh_dir}/trueforge_devcontainer"

mkdir -p "$ssh_dir"
chmod 700 "$ssh_dir" 2>/dev/null || true
touch "$key" "$key.pub"

if [ ! -s "$key" ]; then
  # Empty or missing private key: regenerate the pair from scratch.
  rm -f "$key" "$key.pub"
  ssh-keygen -q -t ed25519 -N "" -C "trueforge-devcontainer" -f "$key"
  echo "init-ssh-keys: generated new keypair at $key"
elif [ ! -s "$key.pub" ]; then
  # Private key present but public key missing or empty: derive it.
  ssh-keygen -y -f "$key" > "$key.pub"
  echo "init-ssh-keys: rebuilt public key at $key.pub"
fi

chmod 600 "$key" 2>/dev/null || true
chmod 644 "$key.pub" 2>/dev/null || true
