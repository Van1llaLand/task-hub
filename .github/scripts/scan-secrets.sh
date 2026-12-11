#!/usr/bin/env bash
set -euo pipefail

scan_dir=$1
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

version=8.30.1
archive="gitleaks_${version}_linux_x64.tar.gz"
digest=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
curl --fail --silent --show-error --location --retry 3 \
  "https://github.com/gitleaks/gitleaks/releases/download/v${version}/$archive" \
  --output "$tmp/$archive"
printf '%s  %s\n' "$digest" "$tmp/$archive" | sha256sum --check
tar -xzf "$tmp/$archive" -C "$tmp" gitleaks
"$tmp/gitleaks" dir --redact=100 --no-banner "$scan_dir"
