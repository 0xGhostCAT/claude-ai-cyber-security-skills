# Playbook: Continuous Recon Pipeline

> Wake up to "new subdomain found" alerts. The infrastructure for passive income hunting.

## When to use

- You have 1-5+ active programs you're hunting
- You want notifications on new attack surface 24/7
- You want a fair "first finder" advantage

## Architecture

```
                    ┌────────────────────────────┐
                    │  VPS or GitHub Actions     │
                    │  Runs nightly cron         │
                    └─────────┬──────────────────┘
                              │
            ┌─────────────────┼─────────────────┐
            ▼                 ▼                 ▼
       Subdomain         JS file        Nuclei daily
       new-sub          hash diff       sweep on alive
            │                 │                 │
            └────────┬────────┴────────┬────────┘
                     ▼                 ▼
              ┌─────────────┐    ┌────────────┐
              │   Discord   │    │  Telegram  │
              │   webhook   │    │   bot      │
              └─────────────┘    └────────────┘
```

## Setup option A: VPS-based (~$5/month)

### 1. Provision a small VPS

DigitalOcean / Linode / Hetzner — 1 CPU / 1 GB RAM is enough.

### 2. Install tools

```bash
ssh user@vps
git clone https://github.com/YOUR_USERNAME/claude-cybersecurity-skills
cd claude-cybersecurity-skills
./INSTALL.sh
```

### 3. Configure Discord webhook

```bash
mkdir -p ~/.config/notify
cat > ~/.config/notify/provider-config.yaml <<EOF
discord:
  - id: "ccs-alerts"
    discord_webhook_url: "https://discord.com/api/webhooks/YOUR_WEBHOOK_HERE"
EOF

# Test
echo "Test from claude-cybersecurity-skills" | notify -id ccs-alerts -bulk
```

### 4. Configure targets

```bash
mkdir -p ~/ccs-state
cat > ~/ccs-state/targets.txt <<EOF
target1.com
target2.io
target3.net
EOF
```

### 5. Install scripts

Copy from `scripts/` (provided in repo):
- `monitor-subs.sh` — nightly subdomain enum + diff
- `monitor-js.sh` — JS file hash + endpoint diff
- `nuclei-sweep.sh` — daily nuclei across all alive
- `certstream-monitor.py` — real-time cert transparency

```bash
cp ~/claude-cybersecurity-skills/scripts/*.sh ~/ccs-state/scripts/
cp ~/claude-cybersecurity-skills/scripts/*.py ~/ccs-state/scripts/
chmod +x ~/ccs-state/scripts/*.sh
```

### 6. Crontab

```bash
crontab -e

# Add:
0 3 * * *   /home/user/ccs-state/scripts/monitor-subs.sh   >> /var/log/ccs-monitor.log 2>&1
0 4 * * *   /home/user/ccs-state/scripts/monitor-js.sh     >> /var/log/ccs-monitor.log 2>&1
0 5 * * *   /home/user/ccs-state/scripts/nuclei-sweep.sh   >> /var/log/ccs-monitor.log 2>&1
0 6 * * 1   /home/user/ccs-state/scripts/refingerprint.sh  >> /var/log/ccs-monitor.log 2>&1
```

### 7. Run certstream as systemd service (real-time)

```bash
sudo cat > /etc/systemd/system/certstream-monitor.service <<EOF
[Unit]
Description=Cert Transparency Monitor
After=network.target

[Service]
ExecStart=/usr/bin/python3 /home/user/ccs-state/scripts/certstream-monitor.py
Restart=always
User=user

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now certstream-monitor
```

## Setup option B: GitHub Actions (free, no VPS)

### 1. Create a private repo

```bash
mkdir ccs-monitor && cd ccs-monitor
git init
mkdir -p .github/workflows state scripts
```

### 2. Add the workflow

`.github/workflows/monitor.yml`:

```yaml
name: BB Continuous Monitoring

on:
  schedule:
    - cron: '0 3 * * *'     # daily 3 UTC
  workflow_dispatch:

permissions:
  contents: write             # to push state updates

jobs:
  monitor:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: '1.22'

      - name: Install tools
        run: |
          go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
          go install github.com/projectdiscovery/httpx/cmd/httpx@latest
          go install github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
          go install github.com/projectdiscovery/notify/cmd/notify@latest
          go install github.com/tomnomnom/anew@latest
          go install github.com/tomnomnom/assetfinder@latest

      - name: Configure notify
        run: |
          mkdir -p ~/.config/notify
          cat > ~/.config/notify/provider-config.yaml <<EOF
          discord:
            - id: "ccs-alerts"
              discord_webhook_url: "${{ secrets.DISCORD_WEBHOOK }}"
          EOF

      - name: Run monitor
        env:
          CHAOS_KEY: ${{ secrets.CHAOS_KEY }}
        run: |
          chmod +x scripts/monitor-subs.sh
          ./scripts/monitor-subs.sh

      - name: Commit state
        run: |
          git config user.name "ccs-monitor"
          git config user.email "bb@monitor"
          git add state/
          git diff --staged --quiet || git commit -m "monitor state $(date -u +%Y-%m-%dT%H:%MZ)"
          git push
```

### 3. Add secrets

GitHub repo → Settings → Secrets:
- `DISCORD_WEBHOOK` — your webhook URL
- `CHAOS_KEY` — Chaos API key

### 4. Add targets

`targets.txt`:
```
target1.com
target2.io
```

### 5. Add scripts

Same `monitor-subs.sh` etc. from VPS option, committed to repo.

## What you'll get in Discord

```
🆕 NEW SUBDOMAIN: target1.com
   ╰─ admin-staging.target1.com  [200]  Title: "Admin Dashboard"  Tech: Spring Boot 2.5.4

🚨 Nuclei finding (severity: critical) on target2.io
   ╰─ http/exposed-panels/spring-actuator-env.yaml
   ╰─ https://api.target2.io/actuator/env

🔧 JS CHANGED: target3.net/static/main.js
   ╰─ 3 new endpoints:
       + /api/v3/internal/users
       + /api/v3/internal/audit
       + /api/v3/billing/refund-bulk

🆕 NEW CERT (CT): apps.target1.com (legacy *.target1.com cert)
```

## Tuning to avoid notification fatigue

```yaml
# notify rules (in your script)
notify_rules:
  new_subdomain:
    threshold: 1                # alert on any new
    quiet_hours: ['22:00', '08:00']
  nuclei_finding:
    only_severities: [critical, high]
    skip_if_seen: true          # dedupe across runs
  js_change:
    only_with_new_endpoints: true
```

Discord channels organization:
- `#bb-priority` — critical findings only (limited noise, push to phone)
- `#bb-feed` — all subdomain + JS changes (mute notifications)
- `#bb-discoveries` — historical record

## Daily workflow

```
Morning:
  1. Check #bb-priority (5 min) — any critical alerts?
  2. Check #bb-feed (5 min) — any interesting new subs to investigate?
  3. Pick the most promising → spawn a hunt session

Evening:
  1. Run any new pivots manually
  2. Commit notes back to your hunt log
```

## "First finder" advantage strategy

Many BB hunters scan once a month. By monitoring daily:
- New subdomains: you're often the first to see them
- New features (JS endpoint diffs): you're hours ahead of competition
- New CVEs: nuclei templates update fast — you scan within hours of new template
- Cert transparency: new cert often appears 24-72h before app is publicly linked

This single playbook is the difference between "$500/month BB" and "$5k/month BB" for most hunters.

## Skills used

- `[[subdomain-enum]]` — runs nightly
- `[[asset-discovery]]` — alive probing on new subs
- `[[js-analysis]]` — endpoint diff
- `[[fingerprinting]]` — re-fingerprint weekly
- `[[continuous-monitoring]]` — the meta-skill
- `[[subdomain-takeover]]` — auto-check on new subs
- `[[triage-validation]]` — for any alert worth reporting

## Costs

| Option | Monthly cost |
|---|---|
| VPS (DO/Hetzner) | $5-10 |
| GitHub Actions | Free (2000 min / month) |
| Chaos API | Free (BB hunters tier) |
| Discord webhook | Free |
| **Total** | **$5-10/month or $0** |

## ROI

If continuous recon nets you ONE extra finding per quarter at average $1,000 bounty:
- Annual gain: $4,000
- Annual cost: $60
- ROI: 66x

In reality, hunters using this setup commonly find 2-5 extra critical/high per month.
