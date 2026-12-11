#!/usr/bin/env bash
# First look at a support dump: layout, biggest files, and where the trouble words appear.
#   bin/dump-scan.sh <dump.zip | dump.tar.gz | extracted-folder> [extra-regex]
set -euo pipefail
src="${1:?usage: bin/dump-scan.sh <dump.zip|dump.tar.gz|folder> [extra-regex]}"
extra="${2:-}"
if [ -d "$src" ]; then dir="$src"
else
  dir="${src%.zip}"; dir="${dir%.tar.gz}"; dir="${dir%.tgz}.d"
  mkdir -p "$dir"
  case "$src" in
    *.zip) unzip -q -o "$src" -d "$dir" ;;
    *.tar.gz|*.tgz) tar -xzf "$src" -C "$dir" ;;
    *) echo "unknown archive type: $src"; exit 1 ;;
  esac
  echo "Extracted to $dir"
fi
echo; echo "== Size and file count"
du -sh "$dir" | cut -f1; find "$dir" -type f | wc -l
echo; echo "== Layout (two levels)"
find "$dir" -mindepth 1 -maxdepth 2 | sed "s#^$dir/##" | sort | head -n 60
echo; echo "== Ten biggest files"
find "$dir" -type f -printf '%s\t%P\n' | sort -rn | head -n 10 | awk -F'\t' '{printf "%10.1f KB  %s\n", $1/1024, $2}'
pattern='OOMKilled|CrashLoopBackOff|ImagePullBackOff|ErrImagePull|BackOff|FailedScheduling|NotReady|Evicted|x509|certificate|connection refused|i/o timeout|no route to host|context deadline exceeded|panic|level=error|"level":"error"|Error'
[ -n "$extra" ] && pattern="$pattern|$extra"
echo; echo "== Files with the most trouble words"
grep -rEc "$pattern" "$dir" 2>/dev/null | grep -v ':0$' | sort -t: -k2 -rn | head -n 15 | sed "s#^$dir/##"
echo; echo "== Trouble words, counted"
grep -rhoE "$pattern" "$dir" 2>/dev/null | sort | uniq -c | sort -rn | head -n 15
echo; echo "Next: open the top files, read the lines around each hit (grep -n -C3 '<word>' <file>)."
