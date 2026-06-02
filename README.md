# 🎯 Claude CyberSecurity Skills

> **Claude Code Skills + real tools for HackerOne & Bugcrowd hunters.**
> Recon → Hunt → Validate → Report. End-to-end.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-Skills-blue)](https://docs.claude.com/en/docs/claude-code)
[![Bug Bounty](https://img.shields.io/badge/Bug%20Bounty-H1%20%7C%20BC-red)](https://hackerone.com)

---

## What is this?

**Claude CyberSecurity Skills** transforms Claude Code into a bug bounty hunting partner that knows the workflow, the tools, the payloads, and the platforms.

Most security repos give you a tool list or a methodology PDF. This gives you **30 production-grade Skills** that Claude auto-loads when you describe a task — each one wired to real tools (`subfinder`, `nuclei`, `sqlmap`, `ffuf`, `dalfox`, etc.), with custom payloads, validation gates, and HackerOne/Bugcrowd-specific report templates.

**Tell Claude:** *"hunt this new H1 program at target.com"*
**Claude:** chains program-selection → scope-analysis → subdomain-enum → asset-discovery → fingerprinting → suggested vuln vectors → ready-to-fire commands.

📖 **For the full deep-dive:** see [PROJECT_REPORT.md](PROJECT_REPORT.md) — comprehensive 22-section report covering architecture, all 30 skills, playbooks, arsenal, ROI analysis, and roadmap.

---

## 🧭 The Workflow

```
                  ┌─────────────────┐
                  │  1. PRE-HUNT    │  pick program • parse scope • mind-map
                  └────────┬────────┘
                           │
                  ┌────────▼────────┐
                  │   2. RECON      │  subdomains • assets • JS • params
                  └────────┬────────┘  (continuous monitoring optional)
                           │
                  ┌────────▼────────┐
                  │   3. HUNT       │  15 vuln classes • chained playbooks
                  └────────┬────────┘
                           │
                  ┌────────▼────────┐
                  │  4. VALIDATE    │  7-Question Gate • 4 pre-submit gates
                  └────────┬────────┘
                           │
                  ┌────────▼────────┐
                  │   5. REPORT     │  H1 / Bugcrowd / Intigriti templates
                  └─────────────────┘
```

---

## 📚 The 30 Skills

### Phase 1 — Pre-Hunt (3)
| # | Skill | Trigger phrases |
|---|---|---|
| 01 | [program-selection](skills/01-program-selection/SKILL.md) | "should I hunt this program", "pick H1 target" |
| 02 | [scope-analysis](skills/02-scope-analysis/SKILL.md) | "parse this scope", "what's in scope" |
| 03 | [threat-modeling-mindmap](skills/03-threat-modeling-mindmap/SKILL.md) | "threat model this app", "mind map target" |

### Phase 2 — Recon (6)
| # | Skill | Trigger phrases |
|---|---|---|
| 04 | [subdomain-enum](skills/04-subdomain-enum/SKILL.md) | "enumerate subdomains", "subfinder run" |
| 05 | [asset-discovery](skills/05-asset-discovery/SKILL.md) | "find live hosts", "probe with httpx" |
| 06 | [fingerprinting](skills/06-fingerprinting/SKILL.md) | "tech stack", "what's running" |
| 07 | [js-analysis](skills/07-js-analysis/SKILL.md) | "analyze JS", "find endpoints in JS" |
| 08 | [content-discovery](skills/08-content-discovery/SKILL.md) | "fuzz directories", "find parameters" |
| 09 | [continuous-monitoring](skills/09-continuous-monitoring/SKILL.md) | "monitor target", "alert on new subdomain" |

### Phase 3 — Vuln Hunting (15)
| # | Skill | Trigger phrases |
|---|---|---|
| 10 | [idor-hunting](skills/10-idor-hunting/SKILL.md) | "test IDOR", "find IDOR" |
| 11 | [auth-bypass](skills/11-auth-bypass/SKILL.md) | "bypass auth", "forced browsing" |
| 12 | [ato-chains](skills/12-ato-chains/SKILL.md) | "account takeover", "ATO chain" |
| 13 | [xss](skills/13-xss/SKILL.md) | "test XSS", "CSP bypass" |
| 14 | [sqli](skills/14-sqli/SKILL.md) | "SQL injection", "sqlmap" |
| 15 | [ssrf](skills/15-ssrf/SKILL.md) | "test SSRF", "cloud metadata" |
| 16 | [ssti](skills/16-ssti/SKILL.md) | "template injection", "Jinja2 SSTI" |
| 17 | [file-upload](skills/17-file-upload/SKILL.md) | "upload bypass", "file upload" |
| 18 | [graphql](skills/18-graphql/SKILL.md) | "test GraphQL", "introspection" |
| 19 | [jwt-attacks](skills/19-jwt-attacks/SKILL.md) | "JWT bypass", "alg=none" |
| 20 | [oauth-oidc](skills/20-oauth-oidc/SKILL.md) | "OAuth flaw", "redirect_uri" |
| 21 | [business-logic](skills/21-business-logic/SKILL.md) | "race condition", "logic flaw" |
| 22 | [subdomain-takeover](skills/22-subdomain-takeover/SKILL.md) | "subdomain takeover", "dangling DNS" |
| 23 | [cache-poisoning](skills/23-cache-poisoning/SKILL.md) | "cache poisoning", "web cache" |
| 24 | [http-smuggling](skills/24-http-smuggling/SKILL.md) | "request smuggling", "CL.TE" |

### Phase 4 — Frontier (3)
| # | Skill | Trigger phrases |
|---|---|---|
| 25 | [llm-ai-security](skills/25-llm-ai-security/SKILL.md) | "prompt injection", "test LLM", "AI app" |
| 26 | [mobile-recon-android](skills/26-mobile-recon-android/SKILL.md) | "decompile APK", "mobile app" |
| 27 | [cloud-misconfig](skills/27-cloud-misconfig/SKILL.md) | "S3 bucket", "exposed cloud" |

### Phase 5 — Output (3)
| # | Skill | Trigger phrases |
|---|---|---|
| 28 | [triage-validation](skills/28-triage-validation/SKILL.md) | "validate finding", "is this reportable" |
| 29 | [hackerone-reporting](skills/29-hackerone-reporting/SKILL.md) | "write H1 report", "HackerOne template" |
| 30 | [bugcrowd-reporting](skills/30-bugcrowd-reporting/SKILL.md) | "Bugcrowd report", "VRT mapping" |

---

## 🚀 Installation

### Linux / WSL (recommended)
```bash
git clone https://github.com/0xGhostCAT/claude-cybersecurity-skills.git
cd claude-cybersecurity-skills
chmod +x INSTALL.sh
./INSTALL.sh
```

### Windows (native)
```powershell
git clone https://github.com/0xGhostCAT/claude-cybersecurity-skills.git
cd claude-cybersecurity-skills
.\INSTALL.ps1
```

### Docker (everything pre-installed)
```bash
docker build -t claude-cybersecurity-skills -f docker/claude-cybersecurity-skills.Dockerfile .
docker run -it -v $(pwd)/loot:/loot claude-cybersecurity-skills
```

### Install skills into Claude Code
```bash
# Global (all projects)
mkdir -p ~/.claude/skills
cp -r skills/* ~/.claude/skills/

# Project-specific
mkdir -p ./.claude/skills
cp -r skills/* ./.claude/skills/
```

---

## 🎬 Quick Start — First Hunt in 5 Minutes

```bash
# 1. Pick a target from H1
claude "I got invited to a private H1 program for *.example.com. Help me decide if it's worth hunting."

# 2. Recon
claude "run full recon on example.com using the subdomain-enum and asset-discovery skills"

# 3. Hunt
claude "the JS file at app.example.com/static/main.js exposes /api/v3/user/{id}/orders. Hunt IDOR."

# 4. Validate before reporting
claude "run the 7-Question Gate on my IDOR finding"

# 5. Report
claude "write a HackerOne report for this IDOR. CVSS Critical scope. Frame impact around PII access."
```

---

## 📦 What's Inside

```
claude-cybersecurity-skills/
├── README.md                   ← you are here
├── INSTALL.sh / INSTALL.ps1    ← install all tools
├── docker/                     ← all-in-one Docker image
├── skills/                     ← 30 SKILL.md files
├── playbooks/                  ← multi-skill workflows
│   ├── new-target-day1.md
│   ├── continuous-recon-pipeline.md
│   ├── ato-chain-hunt.md
│   ├── ssrf-to-rce-aws.md
│   └── llm-app-fullhunt.md
├── arsenal/                    ← shared payloads & resources
│   ├── wordlists/
│   ├── nuclei-templates/       ← custom (not in nuclei-templates repo)
│   ├── sqlmap-tampers/         ← custom WAF bypass tampers
│   ├── xss-payloads/
│   ├── ssrf-payloads/
│   ├── ssti-payloads/
│   ├── file-upload-polyglots/
│   ├── prompt-injection-payloads/
│   └── semgrep-rules/
├── templates/                  ← report templates per platform
│   ├── hackerone-template.md
│   ├── bugcrowd-template.md
│   ├── intigriti-template.md
│   └── cvss-calculator.md
└── docs/
    ├── 7-question-gate.md
    ├── always-rejected-list.md
    ├── conditional-chain-table.md
    └── tool-cheatsheets/
```

---

## 🧰 Tools Installed by INSTALL.sh

<details>
<summary><b>Click to expand full tool list (60+ tools)</b></summary>

**Subdomain enumeration:** `subfinder`, `amass`, `assetfinder`, `chaos`, `findomain`, `sublist3r`
**Probing & discovery:** `httpx`, `dnsx`, `naabu`, `masscan`, `nmap`
**Crawling:** `katana`, `waybackurls`, `gau`, `hakrawler`, `gospider`
**Fuzzing:** `ffuf`, `feroxbuster`, `dirsearch`, `gobuster`
**Parameter discovery:** `arjun`, `paramspider`, `x8`
**JS analysis:** `LinkFinder`, `SecretFinder`, `JSluice`, `mantra`, `getJS`
**Scanning:** `nuclei`, `nikto`, `wapiti`
**Injection:** `sqlmap`, `ghauri`, `NoSQLMap`, `dalfox`, `XSStrike`, `kxss`, `gxss`, `SSRFmap`, `Gopherus`, `tplmap`, `commix`
**Auth:** `jwt_tool`, `jwtcat`, `hydra`
**API/GraphQL:** `kiterunner`, `graphw00f`, `clairvoyance`, `inql`
**Secrets/SAST:** `trufflehog`, `gitleaks`, `semgrep`, `noseyparker`
**Cloud:** `prowler`, `ScoutSuite`, `cloudsplaining`
**Mobile:** `apktool`, `jadx`, `MobSF`
**LLM testing:** `garak`, `promptfoo`
**Utilities:** `interactsh-client`, `anew`, `qsreplace`, `unfurl`, `gron`, `httpx-toolkit`

</details>

---

## 🎓 Learn the Workflow

1. **[The 7-Question Gate](docs/7-question-gate.md)** — answer all 7 before writing any report.
2. **[Always-Rejected List](docs/always-rejected-list.md)** — what NOT to submit. Save your N/A ratio.
3. **[Conditional Chain Table](docs/conditional-chain-table.md)** — when a "low" becomes a "critical" by chaining.
4. **[Tool Cheatsheets](docs/tool-cheatsheets/)** — one-pager per tool.

---

## ⚖️ Legal & Authorization

> **This arsenal is for authorized testing only.** Use exclusively on:
> - HackerOne / Bugcrowd / Intigriti / Immunefi programs you're enrolled in
> - Your own systems
> - Lab environments (HTB, PortSwigger Academy, etc.)
> - CTF competitions
>
> Unauthorized scanning, exploitation, or data access is **illegal in most jurisdictions**.
> Offensive skills include explicit authorization gates that confirm scope before running.

You are responsible for legal compliance. The authors accept no liability for misuse.

---

## 📜 License

MIT — see [LICENSE](LICENSE).

---

## 🙏 Credits & Inspiration

- The bug bounty community (Disclosed reports, conference talks, payouts shared)
- [SecLists](https://github.com/danielmiessler/SecLists) — the universal wordlist standard
- [PayloadsAllTheThings](https://github.com/swisskyrepo/PayloadsAllTheThings) — payload reference
- [nuclei-templates](https://github.com/projectdiscovery/nuclei-templates) — template engine
- [HackTricks](https://book.hacktricks.xyz) — the offensive encyclopedia

---

## 🤝 Contributing

PRs welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for how to add a skill, payload, or playbook.

---

**Star ⭐ if useful. Hunt ethically. Get paid.**
