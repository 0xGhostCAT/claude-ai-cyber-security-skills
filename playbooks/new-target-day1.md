# Playbook: New Target — Day 1

> The first 8 hours on a new H1/BC program. From "invited" to "first PoC candidates."

## When to use

- Just got invited to a new H1 / BC program
- Just decided to commit time to a public program
- Re-engaging an old program after long break

## Skills chained

```
program-selection  ─►  scope-analysis  ─►  threat-modeling-mindmap
        ▼                                            ▼
            ┌──────── subdomain-enum ────────┐
            │                                │
            ▼                                ▼
    asset-discovery               continuous-monitoring (setup)
            │
            ▼
    fingerprinting
            │
            ▼
    ┌─── js-analysis ────┐
    │                    │
    ▼                    ▼
content-discovery   prioritize → batch of vuln-class skills
```

## 8-hour timeline

### Hour 1 — Decision & scope (program-selection + scope-analysis)

```bash
mkdir -p loot/target.com
cd loot/target.com

# Save the program page locally for reference
# (manually copy URL into Claude / archive)

# Score against 7 criteria:
# 1. Payout history
# 2. Response time
# 3. Scope size
# 4. Scope quality
# 5. Competition
# 6. Tech stack match
# 7. Program hygiene

# If score ≥ 25/35 → continue. If not → next program.

# Save scope structurally
cat > scope.yaml <<EOF
program: target-inc
platform: hackerone
in_scope:
  - *.target.com
  - api.target.com
out_of_scope:
  - blog.target.com
  - marketing.target.com
excluded_vulns:
  - subdomain_takeover
  - self_xss
  - missing_security_headers
EOF
```

### Hour 2 — Recon, passive (subdomain-enum + asset-discovery)

```bash
TARGET="target.com"
OUT="loot/$TARGET"

# Passive subdomain enum (all sources)
(subfinder -d "$TARGET" -all -silent;
 assetfinder --subs-only "$TARGET";
 chaos -d "$TARGET" -silent;
 curl -s "https://crt.sh/?q=%25.${TARGET}&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g';
 findomain -t "$TARGET" -q 2>/dev/null) | sort -u > "$OUT/subs-passive.txt"

# Filter OOS
grep -vFf <(grep -hE '^- ' scope.yaml | sed 's/^- //') "$OUT/subs-passive.txt" > "$OUT/subs-in-scope.txt"

echo "[+] In-scope subdomains: $(wc -l < "$OUT/subs-in-scope.txt")"

# Resolve + probe
cat "$OUT/subs-in-scope.txt" | dnsx -silent > "$OUT/alive-dns.txt"
naabu -list "$OUT/alive-dns.txt" -top-ports 1000 -rate 3000 -silent -o "$OUT/ports.txt"
cat "$OUT/ports.txt" | httpx -silent -status-code -title -tech-detect -web-server -follow-redirects -json > "$OUT/httpx.jsonl"

# Get the "interesting" list
cat "$OUT/httpx.jsonl" | jq -r 'select(.status_code | tostring | test("200|301|302|401|403")) | .url' > "$OUT/live.txt"
echo "[+] Live hosts: $(wc -l < "$OUT/live.txt")"
```

### Hour 3 — Threat-model + fingerprint (threat-modeling-mindmap + fingerprinting)

For each top-priority host (3-5 of them):

```bash
# Manual exploration
# - sign up
# - click every feature
# - note URL patterns
# - note IDs, parameters, roles

# Save mind map to:
$EDITOR loot/target.com/mindmap.md

# Fingerprint detail
for host in $(cat "$OUT/live.txt" | head -5); do
    echo "=== $host ==="
    curl -sI "$host" | grep -iE 'server|x-powered-by|x-aspnet|x-runtime|via|set-cookie'
done > "$OUT/headers.txt"

# Nuclei tech-detect on all live
nuclei -list "$OUT/live.txt" -tags tech,version -silent -o "$OUT/nuclei-tech.txt"
```

### Hour 4 — JS analysis (js-analysis)

```bash
# Crawl + extract JS
mkdir -p "$OUT/js"
katana -u "$(head -3 "$OUT/live.txt" | tr '\n' ',')" -d 3 -jc -kf all -silent | \
    grep -E '\.js(\?|$)' | sort -u > "$OUT/js/urls.txt"

# Download JS files
mkdir -p "$OUT/js/files"
cat "$OUT/js/urls.txt" | xargs -P 10 -I{} sh -c '
    f="$1/files/$(echo "$2" | md5sum | cut -d" " -f1).js"
    curl -s -L -o "$f" "$2"
' _ "$OUT/js" {}

# Extract endpoints + secrets
cd ~/tools/LinkFinder
while read js; do python3 linkfinder.py -i "$js" -o cli; done < "$OUT/js/urls.txt" | sort -u > "$OUT/js/endpoints.txt"

cd ~/tools/SecretFinder
while read js; do python3 SecretFinder.py -i "$js" -o cli; done < "$OUT/js/urls.txt" > "$OUT/js/secrets.txt"

trufflehog filesystem "$OUT/js/files" --json > "$OUT/js/trufflehog.jsonl"
```

### Hour 5 — Content discovery (content-discovery)

```bash
# For each top host, fuzz the top-30 high-value paths
for host in $(head -3 "$OUT/live.txt"); do
    name=$(echo "$host" | sed 's|https://||;s|/.*||')

    # High-value paths
    cat > /tmp/hv-paths.txt <<EOF
/.env
/.git/config
/swagger.json
/openapi.json
/api-docs
/actuator
/actuator/env
/actuator/heapdump
/server-status
/admin
/admin.php
/wp-admin
/console
/debug
/.well-known/security.txt
/graphql
/graphiql
EOF

    while read path; do
        code=$(curl -s -o /dev/null -w "%{http_code}" "${host}${path}")
        [[ "$code" != "404" ]] && echo "[$code] ${host}${path}"
    done < /tmp/hv-paths.txt
done > "$OUT/high-value-paths.txt"

# Fuzz one or two key hosts more thoroughly
ffuf -u "$(head -1 $OUT/live.txt)/FUZZ" \
    -w ~/tools/SecLists/Discovery/Web-Content/raft-medium-directories.txt \
    -mc 200,204,301,302,401,403 -fc 404 -t 30 -c \
    -o "$OUT/ffuf-main.json" -of json

# Parameter mining
arjun -i "$OUT/live.txt" -m GET -oJ "$OUT/arjun.json" 2>/dev/null
```

### Hour 6 — Monitoring setup (continuous-monitoring)

```bash
# Setup nightly monitoring for this target
echo "target.com" >> ~/ccs-state/targets.txt
mkdir -p ~/ccs-state/subs

cp "$OUT/subs-in-scope.txt" ~/ccs-state/subs/target.com.txt

# Cron entry (if not already present)
crontab -l | grep -q "monitor-subs" || (
    (crontab -l; echo "0 3 * * * /home/user/ccs-state/scripts/monitor-subs.sh") | crontab -
)

# JS file monitoring
cp "$OUT/js/urls.txt" ~/ccs-state/js-urls.txt
```

### Hour 7 — Prioritize hunt

Review your output. Decide which vuln classes to hunt over next 1-2 weeks:

```markdown
# loot/target.com/hunt-plan.md

## Target intel
- Tech stack: Next.js + Node + GraphQL
- 247 live hosts in scope
- 12 with interesting tech (Spring Boot, GraphQL, exposed Swagger)
- 1 Firebase RTDB found in JS — needs testing
- 1 hardcoded API key (Mapbox, lower impact)

## Day 2-3: GraphQL + IDOR
- Endpoint: api.target.com/graphql (introspection ON!)
- Skill: [[graphql]] + [[idor-hunting]]
- Test field-level auth on Query.user, Query.organization, Query.order

## Day 4: SSRF
- Found URL-fetcher: api.target.com/api/v3/import/url
- Skill: [[ssrf]]
- Try: cloud metadata, internal services, file://

## Day 5: Auth + JWT
- JWT in cookies (next-auth.session-token)
- Skill: [[jwt-attacks]]
- Test alg=none, secret crack, kid traversal

## Day 6: OAuth flow
- Google + GitHub SSO
- Skill: [[oauth-oidc]]
- Test redirect_uri, state, PKCE

## Day 7-10: Vulnerabilities found, write reports
- Skills: [[triage-validation]] + [[hackerone-reporting]]
```

### Hour 8 — Quick wins pass

Before deep hunting, sweep for obvious bugs:

```bash
# Nuclei on all live hosts (critical+high only)
nuclei -list "$OUT/live.txt" -severity critical,high -rate-limit 50 -silent -o "$OUT/nuclei-findings.txt"

# Subdomain takeover check (even if OOS, useful info)
nuclei -list "$OUT/subs-in-scope.txt" -t http/takeovers/ -silent -o "$OUT/takeover-candidates.txt"

# 403-bypass check on auth-required paths
cat "$OUT/httpx.jsonl" | jq -r 'select(.status_code == 403) | .url' | head -20 | \
    while read url; do
        for tail in "/" "/." "/.." "/.;/" "/?" "%20"; do
            code=$(curl -s -o /dev/null -w "%{http_code}" "${url}${tail}")
            [[ "$code" == "200" ]] && echo "[BYPASS] ${url}${tail}"
        done
    done > "$OUT/403-bypass.txt"
```

## End-of-Day-1 deliverable

You should have:

```
loot/target.com/
├── scope.yaml                  ← in/out of scope
├── mindmap.md                  ← features mapped
├── hunt-plan.md                ← prioritized vuln classes
├── subs-in-scope.txt           ← 200+ subdomains
├── live.txt                    ← 80+ live hosts
├── httpx.jsonl                 ← rich metadata
├── nuclei-tech.txt
├── nuclei-findings.txt         ← maybe a quick win
├── js/
│   ├── endpoints.txt           ← hidden API routes
│   ├── secrets.txt             ← API keys, etc.
│   └── trufflehog.jsonl
├── high-value-paths.txt        ← .env, swagger, actuator?
├── ffuf-main.json              ← directory fuzz
├── arjun.json                  ← discovered parameters
├── 403-bypass.txt              ← potential bypasses
└── takeover-candidates.txt     ← if any
```

And a running continuous monitor will tell you about every new sub / JS change / nuclei finding.

## Time-saving tips

- Run subdomain enum + httpx + naabu in parallel during hours 1-2 (background)
- Sign up for the app while subdomain enum runs (don't wait)
- Take notes in `mindmap.md` continuously
- If a finding looks immediately submittable → fork to `[[triage-validation]]` thread

## Cross-references

- All Phase 1 + 2 skills
- `[[triage-validation]]` for any quick-win
- `[[hackerone-reporting]]` for immediate submissions
- `playbooks/continuous-recon-pipeline.md` — automate the recon
