# The 7-Question Gate

> Answer all 7 before writing any report. Saves your N/A ratio.

This is the **single most important document** in claude-cybersecurity-skills. Run every finding through this gate.

---

## Q1: Is this in scope?

- [ ] Vulnerable asset is **explicitly listed** in program scope OR matches a wildcard (`*.target.com`)
- [ ] Asset is **NOT in the out-of-scope list**
- [ ] Asset is **NOT an acquisition < 6 months old** (often excluded)
- [ ] Vulnerability class is **NOT in the excluded list**

**If any "No" → don't submit. Re-read program scope.**

---

## Q2: Is the vuln class accepted by this program?

Each program has its own "What we DO accept" and "What we DO NOT accept" sections. Common always-rejected:

- Self-XSS only
- Missing security headers
- CSRF on logout / non-sensitive
- Subdomain takeover (some programs exclude)
- Open redirect (often excluded or "with chain only")
- Email enumeration without bypass
- Rate limiting alone
- TLS/SSL config without exploit
- Clickjacking without sensitive action
- Outdated software without exploit
- Stack trace / version disclosure alone
- DoS / DDoS

→ See `docs/always-rejected-list.md` for the full table.

---

## Q3: Do I have a working PoC?

- [ ] Step-by-step reproduces the bug
- [ ] Works with **fresh test accounts** (not just my long-lived account with weird state)
- [ ] Works in a **clean browser** (no extensions modifying behavior)
- [ ] Reproduces **consistently** (3+ attempts, different times)
- [ ] Includes **exact** request/response, not just description

**If not bulletproof → don't submit yet. Make it bulletproof.**

---

## Q4: What is the real-world impact?

The bug must impact ONE of:

- **Confidentiality:** unauthorized data access (PII, financials, internal data)
- **Integrity:** unauthorized data modification (write/delete)
- **Availability:** affecting other users
- **Auth bypass:** privilege escalation, ATO
- **Cost:** measurable financial impact (refund abuse, coupon stacking)

If you can't write a single sentence describing the **business impact**, the bug is not a bug.

**Bad impact statements:**
- "An attacker could potentially..."
- "Theoretically, this might..."
- "If an attacker had X, they could..."

**Good impact statements:**
- "Any unauthenticated user can read all 2M+ users' email addresses by iterating IDs."
- "An attacker can refund a $5,000 purchase to their own account."
- "Logged-in users can elevate to admin via a single PATCH request."

---

## Q5: Is this a duplicate?

Check before submitting:
- Program's **disclosed reports** for similar issues
- Recent **security blog posts** mentioning fixes
- Your own **browser cache** — have YOU seen this elsewhere?
- **Public databases** (WPScan vuln DB, etc.) for known issues

If the same bug was **disclosed 6 months ago** and still works → may be regression (report it, note the prior).
If **just fixed** → don't submit. Look for variants instead.

---

## Q6: What severity will the program assign?

Match CVSS 3.1 to the program's bounty table:

```
                    C       I       A
Network attack    +
Low complexity    +
No privs needed   +
No user interact  +
Changed scope     +
                     +H       +H       +H
                  = ~Critical (9.0+)
```

→ See `templates/cvss-calculator.md` for fast scoring.

**Don't inflate.** Conservative scoring → better triager relationship.

---

## Q7: Does it pass the "would I pay for this" test?

Pretend you're the program manager with a $50k/year bug bounty budget.
- Would YOU pay $X for this bug?
- Is the impact worth the time you're asking triage to spend?

If the answer is "barely" → consider **chaining** with another finding for better severity.

→ See `docs/conditional-chain-table.md` for chain potentials.

---

## After all 7 — the 4 pre-submission gates

### Gate 1: PoC reproducibility
- Test on a fresh account
- Test from a different browser
- Test from a different IP if possible
- Time the reproduction (target: < 5 min for triager)

### Gate 2: Report quality
- Title is **specific and impact-led**
- Steps are **numbered and self-contained**
- Request/response examples are **precise**
- Impact section is **concrete**, not theoretical
- "Suggested fix" is **present and actionable**

### Gate 3: Affected scope clarity
- **Single user vs all users** — clear
- **Affected versions / endpoints** listed
- **What this does NOT affect** noted (limits chest-thumping)

### Gate 4: Ethical disclosure
- Did you **cause harm** during testing?
- Did you **access more data** than necessary?
- Did you **delete what you accessed** during PoC?
- Are you **compliant with the program's rules**?

---

## When all 11 checks pass

→ Proceed to `[[hackerone-reporting]]` or `[[bugcrowd-reporting]]`.

---

## Common failure modes

| Failure | Why it kills the report |
|---|---|
| Skipped Q1 (scope) | Out-of-scope → auto-N/A |
| Skipped Q5 (duplicate) | 30% of N/A is duplicates |
| Self-only impact | "Self-X" is always N/A |
| Theoretical impact | "Could be used for..." = informative |
| Single-account test | No proof of cross-user impact |
| Q7 fail | Triager doesn't see business value |

---

## When to ditch a finding

- Fails 7Q
- Already disclosed within last 6 months
- Impact is theoretical only
- Severity would be at most Informative
- Effort to write report > expected payout

**Move on.** Tomorrow is another target. Don't burn relationship capital on weak reports.
