#!/usr/bin/env bash
# Clones or updates all repositories of a GitLab namespace (including subgroups).
# Usage: glab-clone.sh [-http] [namespace-url]
set -euo pipefail

: "${GITLAB_TOKEN:?missing GITLAB_TOKEN (personal access token with read_api scope)}"
: "${GITLAB_NAMESPACE_URL:=https://gitlab.example.com/myapp/}"
: "${GIT_PROTOCOL:=ssh}"
: "${WORKDIR:=$PWD}"
: "${PER_PAGE:=100}"

cloned=0; updated=0; warnings=0

main() {
  parse_args "$@"
  require_tools git curl jq
  log "Namespace: $NAMESPACE ($GITLAB_HOST) -> $WORKDIR [$GIT_PROTOCOL]"
  projects="$(list_projects)"
  while IFS=$'\t' read -r path ssh_url http_url branch; do
    [ -n "$path" ] || continue
    sync_repo "$path" "$(clone_url "$ssh_url" "$http_url")" "$branch"
  done <<< "$projects"
  log "Done: $cloned cloned, $updated updated, $warnings warnings"
}

parse_args() {
  for arg in "$@"; do
    case "$arg" in
      -http|--http) GIT_PROTOCOL=http ;;
      -*) die "Unknown option: $arg (allowed: -http)" ;;
      *) GITLAB_NAMESPACE_URL="$arg" ;;
    esac
  done
  case "$GIT_PROTOCOL" in
    ssh|http) ;;
    *) die "Invalid GIT_PROTOCOL: $GIT_PROTOCOL (allowed: ssh, http)" ;;
  esac
  GITLAB_HOST="$(echo "$GITLAB_NAMESPACE_URL" | sed -E 's#^(https?://[^/]+)/?.*#\1#')"
  NAMESPACE="$(echo "$GITLAB_NAMESPACE_URL" | sed -E 's#^https?://[^/]+/?##; s#/+$##')"
  [ -n "$NAMESPACE" ] || die "No namespace in URL: $GITLAB_NAMESPACE_URL"
}

require_tools() {
  for tool in "$@"; do
    command -v "$tool" >/dev/null 2>&1 || die "Required tool missing: $tool"
  done
}

list_projects() { # output: <path_with_namespace>\t<ssh_url>\t<http_url>\t<default_branch>
  group="$(jq -rn --arg n "$NAMESPACE" '$n | @uri')"
  page=1
  while [ -n "$page" ]; do
    headers="$(mktemp)"
    curl -fsS -D "$headers" -H "PRIVATE-TOKEN: $GITLAB_TOKEN" \
      "$GITLAB_HOST/api/v4/groups/$group/projects?include_subgroups=true&archived=false&per_page=$PER_PAGE&page=$page" |
      jq -r '.[] | select(.empty_repo | not)
             | [.path_with_namespace, .ssh_url_to_repo, .http_url_to_repo, .default_branch] | @tsv'
    page="$(tr -d '\r' < "$headers" | awk 'tolower($1) == "x-next-page:" {print $2}')"
    rm -f "$headers"
  done
}

clone_url() { # <ssh-url> <http-url>
  if [ "$GIT_PROTOCOL" = http ]; then echo "$2"; else echo "$1"; fi
}

sync_repo() { # <path> <clone-url> <default-branch>
  repo_dir="$WORKDIR/$1"
  if [ -d "$repo_dir/.git" ]; then
    update_repo "$repo_dir" "$3"
  else
    clone_repo "$2" "$repo_dir"
  fi
}

clone_repo() { # <clone-url> <target-dir>
  log "Clone: $2"
  mkdir -p "$(dirname "$2")"
  if git clone --quiet "$1" "$2"; then cloned=$((cloned + 1)); else warn "Clone failed: $1"; fi
}

update_repo() { # <repo-dir> <default-branch>
  log "Update: $1"
  git -C "$1" fetch --quiet --prune --tags origin || { warn "Fetch failed: $1"; return; }
  update_default_branch "$1" "$2"
  delete_gone_branches "$1"
  updated=$((updated + 1))
}

update_default_branch() { # <repo-dir> <branch>: fast-forward only, never overwrites local work
  if [ "$(git -C "$1" branch --show-current)" = "$2" ]; then
    [ -z "$(git -C "$1" status --porcelain)" ] || { warn "Local changes, $2 not updated: $1"; return; }
    git -C "$1" merge --quiet --ff-only "origin/$2" || warn "$2 diverged from origin: $1"
  else
    git -C "$1" fetch --quiet origin "$2:$2" 2>/dev/null || warn "$2 cannot be fast-forwarded: $1"
  fi
}

delete_gone_branches() { # <repo-dir>: keeps the checked-out branch
  current="$(git -C "$1" branch --show-current)"
  git -C "$1" for-each-ref --format '%(refname:short) %(upstream:track)' refs/heads |
    awk '$2 == "[gone]" {print $1}' |
    while read -r branch; do
      [ "$branch" = "$current" ] && continue
      log "  Delete gone branch: $branch"
      git -C "$1" branch --quiet -D "$branch"
    done
}

log() {
  printf '==> %s\n' "$*"
}

warn() {
  warnings=$((warnings + 1))
  printf 'Warning: %s\n' "$*" >&2
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

main "$@"
