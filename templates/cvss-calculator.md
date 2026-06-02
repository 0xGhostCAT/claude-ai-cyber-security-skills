# CVSS 3.1 Quick Calculator

> Memorize this. Score bugs in 30 seconds. Build trust with triagers.

## Format

```
CVSS:3.1/AV:_/AC:_/PR:_/UI:_/S:_/C:_/I:_/A:_
```

## Each metric

### AV — Attack Vector
- **N** Network (remote attack over network) → score boost
- **A** Adjacent (same physical/logical network)
- **L** Local (local user / file access)
- **P** Physical (physical access required)

### AC — Attack Complexity
- **L** Low (reliable, no special conditions) → score boost
- **H** High (specialized conditions, configuration)

### PR — Privileges Required
- **N** None (unauthenticated)  → biggest boost
- **L** Low (basic user)
- **H** High (admin)

### UI — User Interaction
- **N** None (no victim action needed) → score boost
- **R** Required (victim clicks link, opens file, etc.)

### S — Scope
- **U** Unchanged (vulnerability stays within affected component)
- **C** Changed (escapes — e.g., XSS that affects all browsing context) → significant boost

### CIA Impact (each)
- **N** None
- **L** Low
- **H** High → max impact

## Common scenarios

### Unauthenticated SSRF → cloud metadata → full IAM access
```
AV:N/AC:L/PR:N/UI:N/S:C/C:H/I:H/A:N
= 9.6 Critical
```

### Stored XSS, full cookie steal, no auth required
```
AV:N/AC:L/PR:N/UI:R/S:C/C:H/I:H/A:N
= 8.6 High
```

### Unauth IDOR reading PII of any user
```
AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N
= 7.5 High
```

### Authenticated IDOR reading PII of other users
```
AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N
= 6.5 Medium
```

### Reflected XSS, no chain (popup only)
```
AV:N/AC:L/PR:N/UI:R/S:C/C:L/I:L/A:N
= 6.1 Medium
```

### JWT alg=none accepted → forge any user's token
```
AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:H
= 9.8 Critical
```

### CSRF on sensitive action (delete account)
```
AV:N/AC:L/PR:N/UI:R/S:U/C:N/I:H/A:N
= 6.5 Medium
```

### File upload to RCE
```
AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:H
= 8.8 High
```

### File upload to RCE (unauth)
```
AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:H/A:H
= 9.8 Critical
```

### Cache poisoning injecting phishing link globally
```
AV:N/AC:L/PR:N/UI:R/S:C/C:L/I:H/A:N
= 8.2 High
```

### Open redirect alone (no chain)
```
AV:N/AC:L/PR:N/UI:R/S:U/C:N/I:L/A:N
= 4.3 Medium
```

### Subdomain takeover (general phishing impact)
```
AV:N/AC:L/PR:N/UI:R/S:C/C:L/I:L/A:N
= 6.1 Medium
```

### Subdomain takeover with cookie scope = session theft
```
AV:N/AC:L/PR:N/UI:N/S:C/C:H/I:H/A:N
= 9.6 Critical
```

## Score thresholds (CVSS 3.1)

| Score | Severity |
|---|---|
| 0.0 | None |
| 0.1 - 3.9 | Low |
| 4.0 - 6.9 | Medium |
| 7.0 - 8.9 | High |
| 9.0 - 10.0 | Critical |

## Quick mental calculator

Start at **7.5 (High)** if:
- AV:N, AC:L, PR:N, UI:N, S:U, plus one HIGH impact

Then adjust:
- **Add ~2** if Scope changes (S:C)
- **Subtract ~1** if PR:L
- **Subtract ~1.5** if PR:H
- **Subtract ~0.5** if UI:R
- **Subtract ~1** if AC:H
- **Add ~1** for each additional HIGH impact (C, I, A)

## Common mistakes

1. **Setting PR:N when auth is required.** Many programs penalize this.
2. **Setting UI:N when victim must click.** Even one-click counts as UI:R.
3. **Setting S:C casually.** Scope changes only when the bug's effect crosses a security boundary (e.g., XSS that runs in a different origin / privilege context).
4. **Maxing out CIA when partial.** Read-only IDOR has C:H but I:N and A:N.
5. **Forgetting downstream impact.** A "Low" reflected XSS becomes High if chained to ATO — but score the bug, not the chain (unless reporting chain).

## CVSS calculator URLs

- https://www.first.org/cvss/calculator/3.1
- https://nvd.nist.gov/vuln-metrics/cvss/v3-calculator

## When to NOT use CVSS

- **Bugcrowd:** use VRT instead (CVSS supplementary)
- **Logic flaws:** CVSS often understates business impact — supplement with $ impact
- **DoS:** CVSS A:H is generic; explain real-world disruption

## Pro tip

Conservative scoring → triager trusts you on future reports.
Inflated scoring → triager downgrades + future skepticism.

When in doubt, score one notch below your gut feeling. The triager will adjust up if your impact framing is strong.
