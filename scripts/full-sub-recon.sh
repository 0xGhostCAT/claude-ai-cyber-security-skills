#!/usr/bin/env bash
# claude-cybersecurity-skills: full subdomain recon pipeline for a single target
# Usage: ./full-sub-recon.sh <target.com>
# Output: loot/<target>/subs/ + ports.txt + httpx.jsonl

set -euo pipefail

TARGET="${1:?Usage: $0 <target.com>}"
OUT="loot/$TARGET"
SUBS_DIR="$OUT/subs"

mkdir -p "$SUBS_DIR"

echo "[*] $TARGET — recon pipeline starting"

# ─────────────────────────────────────────────────────────────
# Passive subdomain enumeration
# ─────────────────────────────────────────────────────────────
echo "[*] Passive subdomain enum (subfinder + assetfinder + chaos + crtsh)"

subfinder -d "$TARGET" -all -silent > "$SUBS_DIR/subfinder.txt" 2>/dev/null || true
assetfinder --subs-only "$TARGET" > "$SUBS_DIR/assetfinder.txt" 2>/dev/null || true
chaos -d "$TARGET" -silent > "$SUBS_DIR/chaos.txt" 2>/dev/null || true

curl -s "https://crt.sh/?q=%25.${TARGET}&output=json" 2>/dev/null | \
    jq -r '.[].name_value' 2>/dev/null | \
    sed 's/\*\.//g' > "$SUBS_DIR/crtsh.txt" || true

findomain -t "$TARGET" -q 2>/dev/null > "$SUBS_DIR/findomain.txt" || true

# Combine and dedupe
cat "$SUBS_DIR"/*.txt 2>/dev/null | sort -u > "$SUBS_DIR/passive.txt"

PASSIVE_COUNT=$(wc -l < "$SUBS_DIR/passive.txt")
echo "[+] Passive: $PASSIVE_COUNT unique subdomains"

# ─────────────────────────────────────────────────────────────
# DNS resolution
# ─────────────────────────────────────────────────────────────
echo "[*] DNS resolution"

cat "$SUBS_DIR/passive.txt" | dnsx -silent > "$OUT/alive-dns.txt" 2>/dev/null
ALIVE_COUNT=$(wc -l < "$OUT/alive-dns.txt")
echo "[+] DNS-resolvable: $ALIVE_COUNT"

# ─────────────────────────────────────────────────────────────
# Port scan (top 1000)
# ─────────────────────────────────────────────────────────────
echo "[*] Port scan (naabu top 1000)"

naabu -list "$OUT/alive-dns.txt" -top-ports 1000 -rate 3000 -silent -o "$OUT/ports.txt" 2>/dev/null
PORT_COUNT=$(wc -l < "$OUT/ports.txt")
echo "[+] Open host:ports: $PORT_COUNT"

# ─────────────────────────────────────────────────────────────
# HTTP probing
# ─────────────────────────────────────────────────────────────
echo "[*] HTTP probing (httpx)"

cat "$OUT/ports.txt" | httpx \
    -silent \
    -status-code \
    -title \
    -tech-detect \
    -web-server \
    -follow-redirects \
    -timeout 10 \
    -json \
    -o "$OUT/httpx.jsonl" 2>/dev/null

LIVE_COUNT=$(grep -c '^{' "$OUT/httpx.jsonl" 2>/dev/null || echo 0)
echo "[+] Live HTTP hosts: $LIVE_COUNT"

# Plain text version
cat "$OUT/httpx.jsonl" | jq -r '.url' 2>/dev/null | sort -u > "$OUT/live.txt"

# ─────────────────────────────────────────────────────────────
# Categorize findings
# ─────────────────────────────────────────────────────────────
echo "[*] Categorizing"

# Interesting tech
cat "$OUT/httpx.jsonl" | \
    jq -r 'select(.tech != null and (.tech | tostring | test("Jenkins|GitLab|phpMyAdmin|Spring|GraphQL|Swagger|Kubernetes|Grafana|Elasticsearch|Kibana|Actuator|h2-console"; "i"))) | .url' \
    > "$OUT/interesting-tech.txt" 2>/dev/null || true

# API candidates
cat "$OUT/httpx.jsonl" | \
    jq -r '.url' 2>/dev/null | \
    grep -iE 'api|graphql|v1|v2|v3|swagger|openapi' \
    > "$OUT/api-candidates.txt" || true

# Admin candidates
cat "$OUT/httpx.jsonl" | \
    jq -r '.url' 2>/dev/null | \
    grep -iE 'admin|dashboard|portal|console|manage|internal' \
    > "$OUT/admin-candidates.txt" || true

# 401/403 protected
cat "$OUT/httpx.jsonl" | \
    jq -r 'select(.status_code == 401 or .status_code == 403) | .url' 2>/dev/null \
    > "$OUT/protected.txt" || true

# ─────────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────────
echo ""
echo "═══════════════════════════════════════════════"
echo " RECON SUMMARY for $TARGET"
echo "═══════════════════════════════════════════════"
echo " Passive subs:        $PASSIVE_COUNT"
echo " DNS-resolved:        $ALIVE_COUNT"
echo " Open host:ports:     $PORT_COUNT"
echo " Live HTTP:           $LIVE_COUNT"
echo " Interesting tech:    $(wc -l < "$OUT/interesting-tech.txt" 2>/dev/null || echo 0)"
echo " API candidates:      $(wc -l < "$OUT/api-candidates.txt" 2>/dev/null || echo 0)"
echo " Admin candidates:    $(wc -l < "$OUT/admin-candidates.txt" 2>/dev/null || echo 0)"
echo " Protected (401/403): $(wc -l < "$OUT/protected.txt" 2>/dev/null || echo 0)"
echo "═══════════════════════════════════════════════"
echo ""
echo "Output: $OUT/"
echo "Next: review interesting-tech.txt + protected.txt for first targets"
