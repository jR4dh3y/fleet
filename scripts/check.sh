#!/usr/bin/env bash

set -Eeuo pipefail

readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly FLEET_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
readonly SKILLS_DIR="$FLEET_DIR/skills"
readonly CODEX_DIR="${CODEX_HOME:-${HOME:?}/.codex}"
readonly CODEX_VALIDATOR="$CODEX_DIR/skills/.system/skill-creator/scripts/quick_validate.py"

shopt -s nullglob
failures=0
check_installed=false

if [[ "${1:-}" == "--installed" ]]; then
  check_installed=true
elif (($# > 0)); then
  printf 'Usage: %s [--installed]\n' "${0##*/}" >&2
  exit 2
fi

report_failure() {
  printf 'FAIL: %s\n' "$*" >&2
  failures=$((failures + 1))
}

is_strict_skill() {
  case "$1" in
    anti-slop-code | architect | babysit-pr | blast-radius | figure-it-out | file-a-pr | finish-the-work | hit-every-surface | how | no-comments | publish-qckpage | recall | reflect | share-with-fbs | show-me-your-work | teach | technical-writing | unslop | verify-real-behavior | why)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

is_local_skill() {
  case "$1" in
    anti-slop-code | babysit-pr | file-a-pr | finish-the-work | hit-every-surface | publish-qckpage | share-with-fbs | verify-real-behavior)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

check_skill() {
  local skill_dir="$1"
  local skill_name="${skill_dir##*/}"
  local skill_file="$skill_dir/SKILL.md"

  [[ -f "$skill_file" ]] || {
    report_failure "$skill_name has no SKILL.md"
    return
  }

  grep -Eq '^name: .+' "$skill_file" ||
    report_failure "$skill_name has no name"
  grep -Eq '^description:([[:space:]]|$)' "$skill_file" ||
    report_failure "$skill_name has no description"

  if is_local_skill "$skill_name"; then
    grep -Fqx "name: $skill_name" "$skill_file" ||
      report_failure "$skill_name has an incorrect name"
    if rg -n 'TODO|PLACEHOLDER' "$skill_dir" >/dev/null; then
      report_failure "$skill_name contains template text"
    else
      local scan_status=$?
      if ((scan_status != 1)); then
        report_failure "$skill_name could not be scanned for template text"
      fi
    fi

  fi

  if [[ -f "$CODEX_VALIDATOR" ]] && is_strict_skill "$skill_name"; then
    python3 "$CODEX_VALIDATOR" "$skill_dir" >/dev/null ||
      report_failure "$skill_name failed the Codex validator"
  fi
}

main() {
  local skill_dir
  local credential_pattern
  local scan_status

  [[ -d "$SKILLS_DIR" ]] || report_failure "The skills directory does not exist"
  for skill_dir in "$SKILLS_DIR"/*; do
    [[ "${skill_dir##*/}" == synced ]] && continue
    [[ -d "$skill_dir" ]] || continue
    check_skill "$skill_dir"
  done

  bash -n "$FLEET_DIR/scripts/install.sh" ||
    report_failure "install.sh has invalid Bash syntax"

  if [[ -f "$SKILLS_DIR/wizard/template.sh" ]]; then
    bash -n "$SKILLS_DIR/wizard/template.sh" ||
      report_failure "The wizard template has invalid Bash syntax"
  fi

  credential_pattern='-----BEGIN ([A-Z]+ )?PRIVATE KEY-----|\b(gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{40,}|sk-(proj-|ant-api[0-9]+-)[A-Za-z0-9_-]{24,}|AIza[A-Za-z0-9_-]{35}|AKIA[A-Z0-9]{16})\b'
  if rg -n -i --hidden \
    --glob '!scripts/check.sh' \
    --glob '!notes/session-audit.md' \
    --glob '!skills/**/node_modules/**' \
    -e "$credential_pattern" \
    "$FLEET_DIR" >/dev/null; then
    report_failure "Fleet can contain a credential value"
  else
    scan_status=$?
    if ((scan_status != 1)); then
      report_failure "Fleet could not be scanned for credential values"
    fi
  fi

  if [[ "$check_installed" == true ]]; then
    python3 "$FLEET_DIR/scripts/skill-links.py" --check ||
      report_failure "Fleet links differ from the install plan"
  fi

  if ((failures > 0)); then
    printf '%d check(s) failed.\n' "$failures" >&2
    exit 1
  fi

  if [[ "$check_installed" == true ]]; then
    printf 'All Fleet source and installed-link checks passed.\n'
  else
    printf 'All Fleet source checks passed.\n'
  fi
}

main "$@"
