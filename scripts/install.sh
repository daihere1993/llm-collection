#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: install.sh <skill-name|--all> <target-project> [--platform codex|claude|cursor|all] [--no-backup]

Examples:
  scripts/install.sh commit-skill /path/to/project
  scripts/install.sh commit-skill /path/to/project --platform claude
  scripts/install.sh --all /path/to/project --platform cursor

Options:
  --platform    Target platform. Defaults to all.
  --no-backup   Overwrite existing skills without creating a backup.
  -h, --help    Show this help message.
USAGE
}

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skills_root="$repo_root/skills"

selection=""
target_project=""
platform="all"
backup=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      [[ -z "$selection" ]] || { echo "Error: provide one skill name or --all, not both" >&2; exit 1; }
      selection="--all"
      ;;
    --platform)
      shift
      [[ $# -gt 0 ]] || { echo "Error: missing value for --platform" >&2; exit 1; }
      platform="$1"
      ;;
    --no-backup)
      backup=0
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --*)
      echo "Error: unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [[ -z "$selection" ]]; then
        selection="$1"
      elif [[ -z "$target_project" ]]; then
        target_project="$1"
      else
        echo "Error: unexpected argument: $1" >&2
        usage >&2
        exit 1
      fi
      ;;
  esac
  shift
done

[[ -n "$selection" ]] || { echo "Error: missing skill name or --all" >&2; usage >&2; exit 1; }
[[ -n "$target_project" ]] || { echo "Error: missing target project" >&2; usage >&2; exit 1; }
[[ -d "$target_project" ]] || { echo "Error: target project does not exist: $target_project" >&2; exit 1; }

platforms=()

case "$platform" in
  all)
    platforms=(codex claude cursor)
    ;;
  codex|claude|cursor)
    platforms=("$platform")
    ;;
  *)
    echo "Error: unknown platform: $platform" >&2
    usage >&2
    exit 1
    ;;
esac

skill_names=()

if [[ "$selection" == "--all" ]]; then
  shopt -s nullglob
  for skill_dir in "$skills_root"/*; do
    [[ -d "$skill_dir" ]] || continue
    [[ -f "$skill_dir/SKILL.md" ]] || continue
    skill_names+=("$(basename "$skill_dir")")
  done
  shopt -u nullglob
  [[ ${#skill_names[@]} -gt 0 ]] || { echo "Error: no skills found under $skills_root" >&2; exit 1; }
else
  skill_names+=("$selection")
fi

platform_skills_dir() {
  local platform_name="$1"

  case "$platform_name" in
    codex)
      printf '%s\n' "$target_project/.agents/skills"
      ;;
    claude)
      printf '%s\n' "$target_project/.claude/skills"
      ;;
    cursor)
      printf '%s\n' "$target_project/.cursor/skills"
      ;;
    *)
      echo "Error: unknown platform: $platform_name" >&2
      exit 1
      ;;
  esac
}

install_skill() {
  local skill_name="$1"
  local platform_name="$2"
  local source_dir="$skills_root/$skill_name"
  local platform_dir
  platform_dir="$(platform_skills_dir "$platform_name")"
  local target_dir
  target_dir="$platform_dir/$skill_name"

  [[ -d "$source_dir" ]] || { echo "Error: skill not found: $skill_name" >&2; exit 1; }
  [[ -f "$source_dir/SKILL.md" ]] || { echo "Error: skill is missing SKILL.md: $skill_name" >&2; exit 1; }

  mkdir -p "$platform_dir"

  if [[ -e "$target_dir" ]]; then
    if [[ $backup -eq 1 ]]; then
      local stamp
      local backup_dir
      local suffix
      stamp="$(date +%Y%m%d-%H%M%S)"
      backup_dir="$platform_dir/.backup/$skill_name-$stamp"
      suffix=1
      while [[ -e "$backup_dir" ]]; do
        backup_dir="$platform_dir/.backup/$skill_name-$stamp-$suffix"
        suffix=$((suffix + 1))
      done
      mkdir -p "$(dirname "$backup_dir")"
      mv "$target_dir" "$backup_dir"
      echo "Backed up $skill_name to $backup_dir"
    else
      rm -rf "$target_dir"
    fi
  fi

  cp -R "$source_dir" "$target_dir"

  if [[ -d "$target_dir/scripts" ]]; then
    find "$target_dir/scripts" -type f -name '*.sh' -exec chmod +x {} +
  fi

  echo "Installed $skill_name for $platform_name to $target_dir"
}

for platform_name in "${platforms[@]}"; do
  for skill_name in "${skill_names[@]}"; do
    install_skill "$skill_name" "$platform_name"
  done
done
