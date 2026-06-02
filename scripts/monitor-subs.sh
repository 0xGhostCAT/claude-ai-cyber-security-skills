#!/usr/bin/env bash
# claude-cybersecurity-skills: nightly subdomain diff monitor
# Reads ~/ccs-state/targets.txt (one root domain per line)
# Diffs against ~/ccs-state/subs/<target>.txt
# Sends new findings to Discord via notify

set -euo pipefail

TARGETS_FILE="${TARGETS_FILE:-$HOME/ccs-state/targets.txt}"
STATE_DIR="${STATE_DIR:-$HOME/ccs-state/subs}"
NOTIFY_ID="${NOTIFY_ID:-ccs-alerts}"

mkdir -p "$STATE_DIR"

if [[ ! -f "$TARGETS_FILE" ]]; then
    echo "[!] $TARGETS_FILE not found. Create it with one root domain per line."
    exit 1
fi

while read -r TARGET; do
    [[ -z "$TARGET" || "$TARGET" =~ ^# ]] && continue

    OLD="$STATE_DIR/$TARGET.txt"
    NEW="$STATE_DIR/$TARGET.new.txt"

    echo "[*] Scanning $TARGET..."

    # Combined passive enumeration
    {
        subfinder -d "$TARGET" -all -silent 2>/dev/null || true
        assetfinder --subs-only "$TARGET" 2>/dev/null || true
        chaos -d "$TARGET" -silent 2>/dev/null || true
        curl -s "https://crt.sh/?q=%25.${TARGET}&output=json" 2>/dev/null | \
            jq -r '.[].name_value' 2>/dev/null | \
            sed 's/\*\.//g; s/^[ \t]*//; s/[ \t]*$//' || true
        findomain -t "$TARGET" -q 2>/dev/null || true
    } | sort -u | grep -E "\\.${TARGET}$|^${TARGET}$" > "$NEW"

    NEW_COUNT=$(wc -l < "$NEW")
    echo "[+] Found $NEW_COUNT subdomains for $TARGET"

    if [[ -f "$OLD" ]]; then
        # Find new ones (in NEW but not in OLD)
        DIFF=$(comm -13 <(sort "$OLD") <(sort "$NEW") || true)

        if [[ -n "$DIFF" ]]; then
            DIFF_COUNT=$(echo "$DIFF" | wc -l)
            echo "[!] $DIFF_COUNT new subdomains for $TARGET"

            # Notify
            MSG=$(printf "🆕 **New subdomains** for \`%s\` (%d)\n\`\`\`\n%s\n\`\`\`" "$TARGET" "$DIFF_COUNT" "$DIFF")
            echo "$MSG" | notify -id "$NOTIFY_ID" -bulk -silent 2>/dev/null || \
                echo "[!] notify failed; raw diff:"
            echo "$DIFF"

            # Auto-probe new subdomains for quick wins
            PROBED=$(echo "$DIFF" | httpx -silent -tech-detect -title -status-code 2>/dev/null || true)
            if [[ -n "$PROBED" ]]; then
                MSG=$(printf "📡 **Live probe results** for new subdomains on \`%s\`\n\`\`\`\n%s\n\`\`\`" "$TARGET" "$PROBED")
                echo "$MSG" | notify -id "$NOTIFY_ID" -bulk -silent 2>/dev/null || true
            fi

            # Check takeover candidates
            TAKEOVER=$(echo "$DIFF" | nuclei -t http/takeovers/ -silent -severity high,critical -nc 2>/dev/null || true)
            if [[ -n "$TAKEOVER" ]]; then
                MSG=$(printf "🚨 **Takeover candidates** on \`%s\`\n\`\`\`\n%s\n\`\`\`" "$TARGET" "$TAKEOVER")
                echo "$MSG" | notify -id "$NOTIFY_ID" -bulk -silent 2>/dev/null || true
            fi
        else
            echo "[ok] no new subdomains"
        fi
    else
        echo "[*] Initial baseline created ($NEW_COUNT subs)"
    fi

    # Atomic state update
    mv "$NEW" "$OLD"

done < "$TARGETS_FILE"

echo "[done] $(date -u +%Y-%m-%dT%H:%MZ)"
