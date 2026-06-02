#!/usr/bin/env bash
# claude-cybersecurity-skills: daily nuclei sweep against alive hosts
# Diffs against yesterday's findings — only alerts on NEW critical/high

set -euo pipefail

ALIVE_FILE="${ALIVE_FILE:-$HOME/ccs-state/all-alive.txt}"
STATE_DIR="${STATE_DIR:-$HOME/ccs-state}"
NOTIFY_ID="${NOTIFY_ID:-ccs-alerts}"

TODAY="$STATE_DIR/nuclei-daily.txt"
YESTERDAY="$STATE_DIR/nuclei-yesterday.txt"

if [[ ! -f "$ALIVE_FILE" ]]; then
    echo "[!] $ALIVE_FILE not found. Build it from your monitor outputs first."
    exit 1
fi

# Update templates first
nuclei -update-templates -silent 2>/dev/null || true

# Run scan
echo "[*] Nuclei sweep: $(wc -l < "$ALIVE_FILE") hosts"

nuclei -list "$ALIVE_FILE" \
    -severity critical,high \
    -rate-limit 50 \
    -bulk-size 25 \
    -concurrency 25 \
    -silent \
    -nc \
    -o "$TODAY" 2>/dev/null

# Diff vs yesterday
if [[ -f "$YESTERDAY" ]]; then
    NEW_FINDINGS=$(comm -13 <(sort "$YESTERDAY") <(sort "$TODAY") || true)
    if [[ -n "$NEW_FINDINGS" ]]; then
        COUNT=$(echo "$NEW_FINDINGS" | wc -l)
        MSG=$(printf "🚨 **Nuclei: %d new finding(s)** (critical/high)\n\`\`\`\n%s\n\`\`\`" "$COUNT" "$NEW_FINDINGS")
        echo "$MSG" | notify -id "$NOTIFY_ID" -bulk -silent 2>/dev/null || true
    fi
fi

# Rotate
cp "$TODAY" "$YESTERDAY"

echo "[done] $(date -u +%Y-%m-%dT%H:%MZ)"
