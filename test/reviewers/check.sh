#!/bin/sh
# Compare the reviewer list in a generated LaTeX file with the expected
# list (one `\item` per line). Whitespace is normalized, as pandoc wraps
# long lines.
# Usage: check.sh GENERATED_TEX EXPECTED_ITEMS
set -e
awk '
  /bfseries Reviewers:/ { on = 1; next }
  on && /\\end\{itemize\}/ { sub(/\\end\{itemize\}.*/, ""); buf = buf " " $0; on = 0 }
  on { buf = buf " " $0 }
  END {
    gsub(/[ \t]+/, " ", buf)
    n = split(buf, parts, /\\item /)
    for (i = 2; i <= n; i++) {
      s = parts[i]; sub(/^ +/, "", s); sub(/ +$/, "", s)
      print "\\item " s
    }
  }
' "$1" > "$1.reviewers"
diff -u "$2" "$1.reviewers"
