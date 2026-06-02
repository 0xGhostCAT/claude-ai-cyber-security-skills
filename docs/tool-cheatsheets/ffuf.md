# ffuf — Cheatsheet

> The fast fuzzer. Faster than dirsearch, more flexible than gobuster.

## Install

```bash
go install github.com/ffuf/ffuf/v2@latest
```

## Quick paths

```bash
# Standard directory fuzz
ffuf -u "https://target.com/FUZZ" -w wordlist.txt

# With extensions
ffuf -u "https://target.com/FUZZ" -w wordlist.txt -e .php,.bak,.env,.json,.zip

# Multiple wordlists (combination)
ffuf -u "https://target.com/FUZZ/W2" -w paths.txt:FUZZ -w extensions.txt:W2

# Filter status codes (default: filter 404)
ffuf -u "URL/FUZZ" -w wl.txt -mc 200,204,301,302,307,401,403

# Or filter what you don't want
ffuf -u "URL/FUZZ" -w wl.txt -fc 404
```

## Filtering by response

```bash
# By size (helps when WAF returns 200 for everything)
ffuf -u "URL/FUZZ" -w wl.txt -fs 1234

# Multiple sizes
ffuf -u "URL/FUZZ" -w wl.txt -fs 1234,5678

# By words
ffuf -u "URL/FUZZ" -w wl.txt -fw 100

# By lines
ffuf -u "URL/FUZZ" -w wl.txt -fl 50

# By regex
ffuf -u "URL/FUZZ" -w wl.txt -fr "Not Found"
```

## Parameter discovery

```bash
# GET param fuzz
ffuf -u "https://target.com/api?FUZZ=test" -w params.txt -fs 1234

# POST body
ffuf -u "https://target.com/api" -X POST -d "FUZZ=test" -w params.txt

# JSON body
ffuf -u "https://target.com/api" -X POST \
    -H "Content-Type: application/json" \
    -d '{"FUZZ":"test"}' \
    -w params.txt
```

## Subdomain / VHost fuzzing

```bash
# Virtual host fuzzing (different Host header on same IP)
ffuf -u "https://target.com/" \
    -H "Host: FUZZ.target.com" \
    -w subs.txt \
    -fs 1234

# Subdomain fuzzing (DNS-based, slow — prefer subfinder)
ffuf -u "https://FUZZ.target.com/" -w subs.txt
```

## Header fuzzing

```bash
# Fuzz a specific header
ffuf -u "URL" -H "FUZZ: test" -w headers.txt

# Fuzz value
ffuf -u "URL" -H "X-Forwarded-For: FUZZ" -w ips.txt
```

## Custom wordlists

```bash
# Tech-specific
ffuf -u "URL/FUZZ" -w ~/tools/SecLists/Discovery/Web-Content/CMS/wordpress.txt

# Massive (Assetnote)
ffuf -u "URL/FUZZ" -w ~/tools/assetnote-wordlists/data/manual/httparchive_directories_1m.txt

# claude-cybersecurity-skills API paths
ffuf -u "URL/FUZZ" -w arsenal/wordlists/api-paths.txt
```

## Recursion

```bash
# Recurse into found dirs
ffuf -u "URL/FUZZ" -w wl.txt -recursion -recursion-depth 3

# Recurse with different wordlist per level
ffuf -u "URL/FUZZ" -w wl.txt -recursion -recursion-strategy default
```

## Output

```bash
# JSON
ffuf -u "URL/FUZZ" -w wl.txt -o results.json -of json

# Markdown
ffuf -u "URL/FUZZ" -w wl.txt -o results.md -of md

# All formats
ffuf -u "URL/FUZZ" -w wl.txt -o results -of all

# Silent (only results)
ffuf -u "URL/FUZZ" -w wl.txt -s
```

## Speed control

```bash
# Threads (default 40)
ffuf -u "URL/FUZZ" -w wl.txt -t 100

# Rate limit (per second)
ffuf -u "URL/FUZZ" -w wl.txt -rate 50

# Delay between requests
ffuf -u "URL/FUZZ" -w wl.txt -p 1

# Random delay (avoid rate-limit detection)
ffuf -u "URL/FUZZ" -w wl.txt -p 0.5-2
```

## Authentication

```bash
# Cookie
ffuf -u "URL/FUZZ" -w wl.txt -H "Cookie: session=ABC"

# Bearer
ffuf -u "URL/FUZZ" -w wl.txt -H "Authorization: Bearer eyJhbGci..."

# Basic auth
ffuf -u "URL/FUZZ" -w wl.txt -u "user:pass"
```

## Proxy / debug

```bash
# Through Burp
ffuf -u "URL/FUZZ" -w wl.txt -x "http://127.0.0.1:8080"

# Verbose
ffuf -u "URL/FUZZ" -w wl.txt -v

# Debug log
ffuf -u "URL/FUZZ" -w wl.txt -debug-log ffuf.log
```

## Resume

```bash
# Save state for resume
ffuf -u "URL/FUZZ" -w wl.txt -o results.json -of json

# Resume from interrupted scan
ffuf -resume -res-input results.json
```

## Useful patterns

### Find hidden admin paths
```bash
ffuf -u "https://target.com/FUZZ" \
    -w ~/tools/SecLists/Discovery/Web-Content/raft-large-directories.txt \
    -e .php,.html,.bak \
    -mc 200,301,302,401,403 \
    -fc 404 \
    -t 50 \
    -o admin-fuzz.json -of json
```

### Test all routes with custom params
```bash
ffuf -u "https://target.com/PATH?ID=1" \
    -w paths.txt:PATH \
    -w ids.txt:ID \
    -mode pitchfork
```

### Fuzz with size filter (clean WAF noise)
```bash
# Step 1: probe to see "normal" response size
curl -sI "https://target.com/foobar" | head -5

# Step 2: filter against that size
ffuf -u "URL/FUZZ" -w wl.txt -fs 8765
```

### High-value paths (manual probe set)
```bash
echo "/.env
/.git/HEAD
/swagger.json
/actuator
/actuator/env
/admin
/console
/debug" | ffuf -u "https://target.com/FUZZ" -w - -mc 200,401,403
```

### Subdomain takeover candidates
```bash
# Used for sub recon (less common with ffuf since subfinder exists)
ffuf -u "https://FUZZ.target.com/" \
    -w ~/tools/SecLists/Discovery/DNS/subdomains-top1million-110000.txt \
    -fc 404
```

## Bug bounty workflow

```bash
# Stage 1: Quick discovery
ffuf -u "URL/FUZZ" -w raft-medium-directories.txt -t 50 -mc 200,301,302,401,403 -o stage1.json -of json

# Stage 2: Recurse into interesting dirs
cat stage1.json | jq -r '.results[] | select(.status==200) | .url' | \
    while read dir; do
        ffuf -u "${dir}/FUZZ" -w raft-medium-directories.txt -recursion -t 30 -o "stage2-$(basename $dir).json" -of json
    done

# Stage 3: Find files in dirs with extensions
ffuf -u "URL/FUZZ" -w raft-medium-files.txt -e .bak,.old,.zip,.env -fc 404
```

## Common pitfalls

1. **No size filter.** WAF returns same-size 200 for everything → false positives.
2. **Too aggressive threads.** Get banned or 429s.
3. **Default wordlist only.** Misses tech-specific paths.
4. **Not following redirects.** Add `-r` to follow 30x.
5. **Forgetting recursion.** Top-level scan misses depth.

## Cheat-cheats

```bash
# Negative grep within a domain (Bash)
ffuf -u "URL/FUZZ" -w wl.txt | grep -v "404" | grep -E "200|403"

# Convert ffuf output to URL list
cat results.json | jq -r '.results[] | .url' > urls.txt

# Find unique status codes encountered
cat results.json | jq -r '.results[] | .status' | sort -u

# Group by content-length
cat results.json | jq -r '"\(.results[].length) \(.results[].url)"' | sort -n
```
