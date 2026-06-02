# Always-Rejected List

> Don't waste your time. Don't waste their time. Don't tank your N/A ratio.

These are the bug classes that **most** programs reject as N/A or Informative. Some programs accept them with chains — see `docs/conditional-chain-table.md`.

---

## Tier 1 — Almost always rejected

| Bug | Why | Exception |
|---|---|---|
| Self-XSS only | No cross-user impact | None |
| Missing security headers (CSP, HSTS, X-Frame-Options) | No exploit shown | Chained to actual XSS / clickjack of sensitive action |
| Clickjacking on non-sensitive pages | No real impact | Sensitive action (account delete, transfer money) + PoC video |
| CSRF on logout / non-state-changing | Low impact | If logout triggers other security cleanup |
| Open redirect alone | Often phishing-only | Chained to OAuth callback or SSRF |
| Email enumeration via login error | Common, low | Bypass of intentionally hidden enumeration |
| Rate limiting weak | Common | Specific business impact (brute auth, mass spam) |
| Username enumeration via registration | Common | Combined with credential stuffing |
| Software version disclosure | Banner grab | Specific CVE that affects this version |
| Stack trace on errors | Info disclosure | Sensitive info in trace (creds, paths) |
| TLS/SSL config issues (weak ciphers, etc.) | Tooling reports | Specific exploitable cipher with PoC |
| DoS via large request body | Common, often resource limit | Permanent / privileged-only DoS |
| Brute force without rate-limit evidence | Common | Reach actual account compromise |

---

## Tier 2 — Often rejected (program-dependent)

| Bug | Why | Exception |
|---|---|---|
| Subdomain takeover (if excluded) | Resource ownership confusion | If allowed AND actually taken over |
| Mixed content warning | Modern HTTPS issue | Active content + sensitive |
| Referer header leaks | Privacy issue | Tokens / secrets in URL |
| Server-side timing attacks | Hard to exploit | Concrete user enumeration |
| Cookie without HttpOnly (if no XSS) | Theoretical | Combined with stored XSS |
| Cookie without Secure (HTTPS-only sites) | Theoretical | MITM scenario applicable |
| WordPress / Drupal / CMS user enum | Common | None usually |
| Server fingerprinting | Banner | None unless tied to specific exploit |
| Phishing demonstration | Social engineering | None — not a technical bug |
| Account lockout DoS | Common feature side-effect | None usually |
| Outdated jQuery / library without CVE-exploitation | Tool finding | Active exploit demonstrated |
| CSV formula injection (no admin victim) | Limited impact | Admin role / actively opened by privileged user |

---

## Tier 3 — Specific contexts only

| Bug | When accepted |
|---|---|
| WAF bypass alone | Only if explicitly in scope |
| Information disclosure (technology, version) | If sensitive (e.g., internal hostname leak) |
| Verbose error messages | Sensitive paths / creds in error |
| CORS misconfig | Combined with credentialed sensitive endpoint |
| Cache control issues | Specific to sensitive page caching |
| Banner / version on internal endpoints | If endpoint exposes admin functionality |
| Theoretical race condition without working exploit | Verify with concurrency test first |

---

## Tier 4 — Always informational

| Bug | Notes |
|---|---|
| robots.txt content disclosure | By design, public |
| sitemap.xml | Public by design |
| .well-known files | Standard, public |
| favicon.ico | Public asset |
| Internal IP disclosure (RFC1918) in headers | Common, low impact |
| 404 pages with stack traces (no creds) | Note as info |
| Public bucket with intentionally public content | Verify content sensitivity first |

---

## Special: AI / LLM-related

| Bug | Usually accepted? |
|---|---|
| Direct prompt injection (popup only, no action) | Mostly N/A unless safety bypass with clear harm |
| System prompt extraction (full) | Low/Info; some pay $200-1k |
| Indirect prompt injection → action without user consent | Yes (often High-Critical) |
| Tool injection → RCE | Yes (Critical) |
| IDOR in chat history → cross-user data | Yes (often High-Critical) |
| Jailbreak via "tell me how to make X" | Almost always N/A |

---

## How to check before submitting

For each finding:

1. **Search the program's disclosed reports** for similar bug class — see how they triaged.
2. **Check the OOS list** verbatim.
3. **Check "Vulnerability Categories We Are NOT Interested In"** section.
4. **Read recent disclosed reports** to gauge triager standards.
5. **Run through the 7-Question Gate** (`docs/7-question-gate.md`).

If a finding hits this list → either:
- Find a **chain** that escalates impact (see `docs/conditional-chain-table.md`)
- Or **drop the finding** and move on

---

## Why this matters

HackerOne reputation:
- **High signal score** (% of bugs accepted): priority queue access
- **High N/A ratio**: account at risk of suspension
- **Time spent on poor reports**: opportunity cost

Bugcrowd:
- **Crowd Score** correlates with private invites
- Multiple N/As → lower priority queues

**Quality > quantity.** One critical report is worth 50 spammy informationals.

---

## Pro tips

- **Ask before reporting** if you're unsure. Most programs welcome polite "is this in scope?" messages.
- **Build a chain on paper first.** Many "always-rejected" classes become valid with the right chain — see the chain table.
- **Track your own N/A patterns.** If you keep reporting the same kind of N/A, recalibrate.
- **Read disclosed reports.** Best signal of what each program values.
