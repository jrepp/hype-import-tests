#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_dir="$repo_root/canaries"
output_dir="$repo_root/uncompressed"
clean=0
resource_forks="fork"

usage() {
  cat <<'EOF'
Usage: scripts/extract-canaries.sh [--clean] [--source DIR] [--output DIR] [--forks MODE]

Extract every archive under canaries/ into a parallel uncompressed/ tree.

Options:
  --clean       Remove the output tree before extracting.
  --source DIR  Archive tree to extract. Defaults to ./canaries.
  --output DIR  Destination tree. Defaults to ./uncompressed.
  --forks MODE  Resource-fork handling for unar: fork, visible, hidden, or skip.
                Defaults to fork for cleaner importer scans on macOS.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --clean)
      clean=1
      shift
      ;;
    --source)
      if [[ $# -lt 2 ]]; then
        echo "error: --source requires a directory" >&2
        exit 2
      fi
      source_dir="$2"
      shift 2
      ;;
    --output)
      if [[ $# -lt 2 ]]; then
        echo "error: --output requires a directory" >&2
        exit 2
      fi
      output_dir="$2"
      shift 2
      ;;
    --forks)
      if [[ $# -lt 2 ]]; then
        echo "error: --forks requires a mode" >&2
        exit 2
      fi
      resource_forks="$2"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "$resource_forks" in
  fork|visible|hidden|skip) ;;
  *)
    echo "error: unsupported --forks mode: $resource_forks" >&2
    exit 2
    ;;
esac

if ! command -v unar >/dev/null 2>&1; then
  echo "error: unar is required. Install it with: brew install unar" >&2
  exit 1
fi

if [[ ! -d "$source_dir" ]]; then
  echo "error: source directory does not exist: $source_dir" >&2
  exit 1
fi

if [[ "$clean" -eq 1 ]]; then
  rm -rf "$output_dir"
fi

mkdir -p "$output_dir"

count=0
while IFS= read -r -d '' archive; do
  rel="${archive#"$source_dir"/}"
  rel_no_ext="${rel%.*}"
  target="$output_dir/$rel_no_ext"

  mkdir -p "$target"
  printf 'extract %s -> %s\n' "$rel" "${target#"$repo_root"/}"
  unar -q -f -d -k "$resource_forks" -o "$target" "$archive"
  count=$((count + 1))
done < <(find "$source_dir" -type f \( -name '*.sit' -o -name '*.hqx' -o -name '*.bin' -o -name '*.zip' \) -print0 | sort -z)

printf 'extracted %d archive(s) into %s\n' "$count" "$output_dir"
