#!/usr/bin/env bash
# Runs on the HOST via devcontainer initializeCommand.
# Ensures these hosts are in the host's known_hosts, appending only when missing:
#   - github.com (key verified against GitHub's published ed25519 fingerprint)
#   - the SSH host from DOCKER_HOST=ssh://[user@]host[:port] in the env file
#     (trust-on-first-use: the scanned key is stored without verification)
# Appends in place (no sed -i) so the bind-mounted known_hosts file keeps its inode.
# Never fails the container start: problems are reported as warnings.
# Usage: init-known-hosts.sh <host ~/.ssh directory> <env file>
set -uo pipefail

ssh_dir="${1:?usage: init-known-hosts.sh <ssh dir> <env file>}"
env_file="${2:?usage: init-known-hosts.sh <ssh dir> <env file>}"
known_hosts="${ssh_dir}/known_hosts"

# GitHub's published ed25519 host key fingerprint (https://docs.github.com/en/authentication)
github_ed25519_fp="SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU"

mkdir -p "$ssh_dir" 2>/dev/null || true
touch "$known_hosts" 2>/dev/null || true

# ensure_host <host> <port> [expected-fingerprint]
ensure_host() {
  local host="$1" port="$2" expected_fp="${3:-}"
  local lookup="$host"
  if [ "$port" != "22" ]; then
    lookup="[${host}]:${port}"
  fi

  if ssh-keygen -F "$lookup" -f "$known_hosts" >/dev/null 2>&1; then
    return 0  # already trusted
  fi

  if ! command -v ssh-keyscan >/dev/null 2>&1; then
    echo "init-known-hosts: ssh-keyscan not found, add ${lookup} to ${known_hosts} manually" >&2
    return 0
  fi

  local keys
  keys="$(ssh-keyscan -T 10 -t ed25519 -p "$port" "$host" 2>/dev/null)"
  if [ -z "$keys" ]; then
    echo "init-known-hosts: could not reach ${lookup} to read its host key; add it to ${known_hosts} manually" >&2
    return 0
  fi

  if [ -n "$expected_fp" ]; then
    local got_fp
    got_fp="$(printf '%s\n' "$keys" | ssh-keygen -lf - 2>/dev/null | awk '{print $2}' | head -n 1)"
    if [ "$got_fp" != "$expected_fp" ]; then
      echo "init-known-hosts: ${lookup} key fingerprint ${got_fp:-unknown} does not match expected ${expected_fp}; NOT adding it" >&2
      return 0
    fi
  fi

  printf '%s\n' "$keys" >> "$known_hosts"
  echo "init-known-hosts: added host key for ${lookup} to ${known_hosts}"
  if [ -z "$expected_fp" ]; then
    echo "init-known-hosts: verify the fingerprint: ssh-keygen -lf <(ssh-keyscan -t ed25519 -p ${port} ${host} 2>/dev/null)" >&2
  fi
}

# github.com, pinned to the published fingerprint
ensure_host github.com 22 "$github_ed25519_fp"

# SSH remote from DOCKER_HOST in the env file
docker_host=""
if [ -f "$env_file" ]; then
  docker_host="$(sed -n 's/^DOCKER_HOST=//p' "$env_file" | tail -n 1)"
fi
docker_host="${docker_host%\"}"; docker_host="${docker_host#\"}"

case "$docker_host" in
  ssh://*)
    target="${docker_host#ssh://}"
    target="${target%%/*}"   # drop any path
    target="${target#*@}"    # drop user@
    host="$target"
    port=22
    if [[ "$target" == *:* ]]; then
      host="${target%:*}"
      port="${target##*:}"
    fi
    if [ -n "$host" ]; then
      ensure_host "$host" "$port"
    else
      echo "init-known-hosts: could not parse host from DOCKER_HOST, skipping" >&2
    fi
    ;;
esac

exit 0
