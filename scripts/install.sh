#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
python3 "$script_dir/skill-links.py" "$@"

if [[ "${1:-}" == "--apply" ]]; then
  "$script_dir/check.sh" --installed
fi
