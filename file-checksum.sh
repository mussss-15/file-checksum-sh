#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: bash file-checksum.sh <gen|verify> <path>"
  echo "Generate or verify SHA-256 checksums for files."
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" || $# -lt 2 ]]; then
  usage
  exit $([[ "${1:-}" == "--help" || "${1:-}" == "-h" ]] && echo 0 || echo 1)
fi

cmd="$1"
target="$2"

hasher() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$@"
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$@"
  else
    echo "Error: sha256sum or shasum is required." >&2
    exit 1
  fi
}

case "$cmd" in
  gen)
    if [[ -d "$target" ]]; then
      find "$target" -type f -print0 | sort -z | xargs -0 -r bash -c '
        if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi
      ' _
    elif [[ -f "$target" ]]; then
      hasher "$target"
    else
      echo "Error: path not found: $target" >&2
      exit 1
    fi
    ;;
  verify)
    hasher -c "$target"
    ;;
  *)
    usage
    exit 1
    ;;
esac
