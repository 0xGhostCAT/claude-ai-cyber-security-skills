# nuclei — Cheatsheet

> The bug bounty workhorse. Templates for everything.

## Install

```bash
go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest

# Update templates
nuclei -update-templates
```

## Quick scans

```bash
# Single URL
nuclei -u https://target.com

# List of URLs
nuclei -list alive.txt

# By severity
nuclei -list alive.txt -severity critical,high

# By tag
nuclei -list alive.txt -tags wordpress,cve,exposure

# By template
nuclei -list alive.txt -t http/exposures/
nuclei -list alive.txt -t http/cves/2024/
nuclei -list alive.txt -t http/misconfiguration/
nuclei -list alive.txt -t http/takeovers/
nuclei -list alive.txt -t http/technologies/
```

## Output

```bash
# Text
nuclei -list alive.txt -o findings.txt

# JSON (one finding per line)
nuclei -list alive.txt -json -o findings.jsonl

# Silent (only matches)
nuclei -list alive.txt -silent

# No color (for scripts)
nuclei -list alive.txt -nc
```

## Rate limiting

```bash
# Per-target rate limit (RPS)
nuclei -list alive.txt -rate-limit 50

# Concurrency (parallel templates)
nuclei -list alive.txt -concurrency 25

# Bulk size (parallel hosts per template)
nuclei -list alive.txt -bulk-size 25
```

## Custom templates

```bash
# Local custom dir
nuclei -list alive.txt -t /path/to/my-templates/

# Specific template
nuclei -u https://target.com -t my-template.yaml

# Mix built-in + custom
nuclei -list alive.txt -t http/cves/ -t /path/to/custom/
```

## Filters

```bash
# Match specific status code
nuclei -list alive.txt -mc 200,403

# Exclude templates
nuclei -list alive.txt -et http/cves/2010-2015/

# Include specific authors
nuclei -list alive.txt -a "pdteam"
```

## Useful patterns

### Quick triage scan
```bash
nuclei -list alive.txt \
    -severity critical,high \
    -tags exposure,takeover,misconfig \
    -rate-limit 100 -silent
```

### Tech-detection only
```bash
nuclei -list alive.txt -tags tech -silent -o tech.txt
```

### CVE matching
```bash
# Latest CVEs only
nuclei -list alive.txt -tags cve -es info,low
```

### Custom workflow: fingerprint + targeted
```bash
# 1. Fingerprint
nuclei -list alive.txt -tags tech -silent -json -o tech.jsonl

# 2. For each found tech, run targeted templates
cat tech.jsonl | jq -r '."matcher-name"' | sort -u | \
    while read tech; do
        nuclei -list alive.txt -tags "$tech" -silent
    done
```

### Cron-based daily sweep
```bash
nuclei -list alive.txt \
    -severity critical,high \
    -rate-limit 50 -bulk-size 25 -concurrency 25 \
    -silent -nc \
    -o "/var/log/nuclei-$(date +%Y%m%d).txt"
```

## Integrations

```bash
# Notify on findings
nuclei -list alive.txt -severity critical | notify -id ccs-alerts

# Bulk with interactsh (OOB)
nuclei -list alive.txt -tags oast -iserver oast.fun -itoken YOUR_TOKEN

# httpx + nuclei
cat alive.txt | httpx -silent | nuclei -silent
```

## Templates org

```
~/nuclei-templates/
├── http/
│   ├── cves/
│   ├── exposures/
│   ├── misconfiguration/
│   ├── takeovers/
│   ├── technologies/
│   ├── vulnerabilities/
│   └── workflows/
├── network/
├── dns/
├── ssl/
└── claude-cybersecurity-skills/        ← our custom templates
```

## claude-cybersecurity-skills custom templates

```bash
# Use them
nuclei -list alive.txt -t ~/nuclei-templates/claude-cybersecurity-skills/

# Custom we ship:
# - ccs-actuator-env.yaml      (Spring Boot env with secret extraction)
# - ccs-graphql-introspection.yaml
# - ccs-firebase-rtdb.yaml
```

## Writing your own template (quick)

```yaml
id: my-bug

info:
  name: My Custom Check
  author: claude-cybersecurity-skills
  severity: medium
  description: Detects X
  tags: misc

http:
  - method: GET
    path:
      - "{{BaseURL}}/some-path"

    matchers-condition: and
    matchers:
      - type: status
        status: [200]
      - type: word
        part: body
        words: ["interesting string"]

    extractors:
      - type: regex
        name: leaked_secret
        regex: ['secret_[a-zA-Z0-9]{20}']
```

Save as `~/nuclei-templates/claude-cybersecurity-skills/my-bug.yaml`.

## Best practices

1. **Update templates daily.** New CVEs land constantly.
2. **Run with `-rate-limit`** — don't get banned.
3. **Use `-silent`** for clean output, then parse.
4. **Combine tags** — `-tags exposure,critical-cve` is sharper than just severity filter.
5. **Save outputs** — diff yesterday's to see what's new.
