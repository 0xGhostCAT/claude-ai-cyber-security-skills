#!/usr/bin/env bash
# claude-cybersecurity-skills: JS file hash + endpoint diff monitor
# Reads ~/ccs-state/js-urls.txt (one JS URL per line)
# Detects content changes via md5 hash
# Extracts new endpoints with LinkFinder
# Alerts via notify

set -euo pipefail

URLS_FILE="${URLS_FILE:-$HOME/ccs-state/js-urls.txt}"
STATE_DIR="${STATE_DIR:-$HOME/ccs-state/js}"
NOTIFY_ID="${NOTIFY_ID:-ccs-alerts}"
LINKFINDER="${LINKFINDER:-$HOME/tools/LinkFinder/linkfinder.py}"

mkdir -p "$STATE_DIR"

if [[ ! -f "$URLS_FILE" ]]; then
    echo "[!] $URLS_FILE not found."
    exit 1
fi

while read -r JS_URL; do
    [[ -z "$JS_URL" || "$JS_URL" =~ ^# ]] && continue

    KEY=$(echo "$JS_URL" | md5sum | cut -d' ' -f1)
    HASH_FILE="$STATE_DIR/$KEY.hash"
    ENDPOINTS_FILE="$STATE_DIR/$KEY.endpoints"
    JS_FILE="/tmp/ccs-monitor-$KEY.js"

    # Download
    if ! curl -s -L -o "$JS_FILE" --max-time 30 "$JS_URL"; then
        echo "[!] Failed to download $JS_URL"
        continue
    fi

    CURRENT_HASH=$(md5sum "$JS_FILE" | cut -d' ' -f1)

    if [[ -f "$HASH_FILE" ]]; then
        OLD_HASH=$(cat "$HASH_FILE")

        if [[ "$OLD_HASH" != "$CURRENT_HASH" ]]; then
            echo "[!] Changed: $JS_URL"

            # Extract endpoints
            CURRENT_ENDPOINTS=$(python3 "$LINKFINDER" -i "$JS_FILE" -o cli 2>/dev/null | sort -u || true)

            if [[ -f "$ENDPOINTS_FILE" ]] && [[ -n "$CURRENT_ENDPOINTS" ]]; then
                NEW_ENDPOINTS=$(comm -13 <(sort "$ENDPOINTS_FILE") <(echo "$CURRENT_ENDPOINTS") || true)
                if [[ -n "$NEW_ENDPOINTS" ]]; then
                    MSG=$(printf "🔧 **JS file changed:** %s\n**New endpoints:**\n\`\`\`\n%s\n\`\`\`" "$JS_URL" "$NEW_ENDPOINTS")
                    echo "$MSG" | notify -id "$NOTIFY_ID" -bulk -silent 2>/dev/null || true
                fi
            elif [[ ! -f "$ENDPOINTS_FILE" ]]; then
                # First time seeing it — note baseline
                echo "[*] Endpoint baseline established for $JS_URL"
            fi

            # Save new endpoints
            echo "$CURRENT_ENDPOINTS" > "$ENDPOINTS_FILE"
        fi
    fi

    echo "$CURRENT_HASH" > "$HASH_FILE"
    rm -f "$JS_FILE"

done < "$URLS_FILE"

echo "[done] $(date -u +%Y-%m-%dT%H:%MZ)"
