# subfinder — Cheatsheet

> Passive subdomain enumeration. The first tool every BB hunter runs.

## Install

```bash
go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
```

## Basic

```bash
# Standard run
subfinder -d target.com

# All sources (slow, comprehensive)
subfinder -d target.com -all

# Silent (just subs)
subfinder -d target.com -silent

# Recursive (find subs of subs)
subfinder -d target.com -recursive
```

## Multiple targets

```bash
# From file
subfinder -dL targets.txt

# With output
subfinder -dL targets.txt -o subs.txt

# Multi-domain (creates per-target files)
subfinder -dL targets.txt -oD output-dir/
```

## API keys (do this once)

Configure providers for 3-5x more coverage:

```yaml
# ~/.config/subfinder/provider-config.yaml
chaos:
  - "YOUR_CHAOS_KEY"
binaryedge:
  - "YOUR_BINARYEDGE_KEY"
censys:
  - "ID:SECRET"
github:
  - "ghp_YOUR_TOKEN"
shodan:
  - "YOUR_SHODAN_KEY"
securitytrails:
  - "YOUR_SECURITYTRAILS_KEY"
virustotal:
  - "YOUR_VT_KEY"
fullhunt:
  - "YOUR_FULLHUNT_KEY"
intelx:
  - "YOUR_INTELX_KEY"
```

Free tiers available:
- Chaos: https://chaos.projectdiscovery.io (free for BB hunters!)
- Censys: 250 queries/month
- GitHub: any PAT
- SecurityTrails: 50/month
- VirusTotal: 4 req/min
- Shodan: $5/month "Membership" gets API
- BinaryEdge: 250 req/month free

## Specific sources

```bash
# List all available sources
subfinder -ls

# Use specific
subfinder -d target.com -sources crtsh,virustotal,chaos

# Exclude specific
subfinder -d target.com -es threatcrowd
```

## Filtering

```bash
# Only resolve to IP (drops dead subs)
subfinder -d target.com -nW

# Save to file
subfinder -d target.com -o subs.txt

# Output JSON
subfinder -d target.com -oJ -o subs.json
```

## Speed & control

```bash
# Threads (default 10)
subfinder -d target.com -t 30

# Rate limit (req/sec per source)
subfinder -d target.com -rate-limit 60

# Timeout
subfinder -d target.com -timeout 60

# Max subs per source
subfinder -d target.com -max-time 5
```

## Useful combinations

### Full passive pipeline
```bash
TARGET="target.com"

# subfinder + assetfinder + chaos + crtsh
(subfinder -d "$TARGET" -all -silent;
 assetfinder --subs-only "$TARGET";
 chaos -d "$TARGET" -silent;
 curl -s "https://crt.sh/?q=%25.${TARGET}&output=json" | jq -r '.[].name_value' | sed 's/\*\.//g') | \
    sort -u > passive.txt
```

### Subfinder → httpx
```bash
subfinder -d target.com -silent | httpx -silent -tech-detect -title -status-code
```

### Daily diff
```bash
subfinder -d target.com -silent > today.txt
comm -13 <(sort yesterday.txt) <(sort today.txt) > new-subs.txt
[[ -s new-subs.txt ]] && cat new-subs.txt | notify -id ccs-alerts
```

## Output formats

```bash
# Plain text (default)
subfinder -d target.com -silent

# JSON
subfinder -d target.com -oJ

# Add source attribution
subfinder -d target.com -cs    # collected sources per sub
```

Example JSON output:
```json
{"host":"api.target.com","source":"crtsh"}
{"host":"www.target.com","source":"alienvault"}
```

## Configuration paths

```
~/.config/subfinder/
├── provider-config.yaml     # API keys
└── config.yaml              # general settings
```

## Best practices

1. **Configure API keys.** Without them, you lose 70% of coverage.
2. **Run with `-all` and `-recursive`** for serious targets.
3. **Combine with assetfinder, chaos, crtsh** — no single tool finds everything.
4. **Save and diff** — daily runs find new subs that may be unprotected.
5. **Filter to in-scope** before further processing.

## Sources subfinder pulls from

(partial list — see `-ls` for current)

```
crtsh, alienvault, anubis, archive_is, baidu, bevigil, binaryedge, bufferover,
censys, certspotter, chaos, chinaz, commoncrawl, dnsdumpster, dnsdb,
fofa, github, hackertarget, intelx, leakix, netlas, passivetotal, quake,
rapiddns, recon.dev, riddler, robtex, securitytrails, shodan, sonarsearch,
spyse, sublist3r, threatbook, threatcrowd, threatminer, virustotal,
waybackarchive, whoisxmlapi, zoomeye
```

## Common pitfalls

1. **No API keys** → ~70% coverage loss.
2. **Trusting subfinder alone** → use combo with assetfinder + chaos + crtsh.
3. **Not running `-recursive`** → misses 3rd-level subs.
4. **Including OOS** → filter before httpx.
5. **Forgetting `-silent`** when scripting → noisy output.

## Pro tips

- **Free Chaos API.** Sign up at chaos.projectdiscovery.io with your BB hunter status — it's curated and includes many subs other sources miss.
- **GitHub source rocks** — sometimes finds dev/staging subs leaked in commits.
- **Use `-nW`** to drop unresolvable subs immediately (saves probing time).
- **`-cs` for source attribution** — helps debug which sources are working.

## See also

- `[[subdomain-enum]]` skill for full enum workflow
- `arsenal/wordlists/` for active brute-force wordlists
- `scripts/full-sub-recon.sh` for the full pipeline
