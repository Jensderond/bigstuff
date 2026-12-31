#!/usr/bin/env bash
# Find (and optionally clean up) big log files.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: biglogs [-s MB] [-c] [-y] [DIR]

  DIR     where to search (default: ~/Sites)
  -s MB   only files larger than this (default: 5)
  -c      clean up: empty live logs, delete rotated ones (asks first)
  -y      with -c, don't ask
  -h      show this help
EOF
}

min=5 clean=0 yes=0
while getopts 's:cyh' opt; do
  case $opt in
    s) min=$OPTARG ;;
    c) clean=1 ;;
    y) yes=1 ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
dir=${1:-$HOME/Sites}

[[ $min =~ ^[0-9]+$ ]] || { echo "biglogs: -s needs a whole number of MB" >&2; exit 2; }
[[ -d $dir ]] || { echo "biglogs: no such directory: $dir" >&2; exit 2; }

human() { awk -v b="$1" 'BEGIN { if (b >= 1073741824) printf "%.2f GB", b/1073741824; else printf "%.1f MB", b/1048576 }'; }

# size<TAB>path, biggest first
list=$(find "$dir" -name .git -prune -o -type f -size +"$((min * 1048576))"c \
  \( -iname '*.log' -o -iname '*.log.*' -o -iname '*.log[0-9]' -o -iname '*_log' \) \
  -exec stat -f "%z%t%N" {} + 2>/dev/null | sort -rn) || true

if [[ -z $list ]]; then
  echo "No log files over $min MB in $dir"
  exit 0
fi

count=0 total=0
while IFS=$'\t' read -r size path; do
  printf '%10s  %s\n' "$(human "$size")" "$path"
  count=$((count + 1))
  total=$((total + size))
done <<<"$list"
printf '\n%d file(s), %s in total\n' "$count" "$(human "$total")"

((clean)) || { echo "Run with -c to clean them up."; exit 0; }

if ((!yes)); then
  read -r -p "Clean up these $count file(s)? [y/N] " answer
  [[ $answer == [yY] ]] || { echo "Nothing changed."; exit 0; }
fi

failed=0
while IFS=$'\t' read -r _ path; do
  case $path in
    # rotated or compressed copies: nothing writes to these anymore
    *.gz | *.zip | *.bz2 | *.xz | *.zst | *.[0-9] | *[-.]20[0-9][0-9]*[0-9][0-9]) rm -f -- "$path" || failed=1 ;;
    # live logs: empty in place so running processes keep their file handle
    *) : >"$path" || failed=1 ;;
  esac
done <<<"$list"

((failed)) && { echo "biglogs: some files could not be cleaned" >&2; exit 1; }
echo "Freed about $(human "$total")."
