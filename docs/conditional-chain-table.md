# Conditional Chain Table

> Many "always-rejected" findings become **Critical** when chained. Know the multipliers.

---

## The chain mindset

A finding alone may be informative. A finding **combined with another condition** may be Critical.

```
"Open redirect"           → usually N/A
"Open redirect" + OAuth   → Critical ATO via token theft

"Subdomain takeover"      → sometimes excluded
"Subdomain takeover"
  + cookie scope .domain  → Critical session theft

"IDOR (read email)"       → Low ($50)
"IDOR (read email)"
  + email-only password reset
                          → Critical ATO ($5k+)
```

---

## Master chain table

### A. Auth / Authorization chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| Open redirect | + OAuth callback uses redirect_uri | Token theft → full ATO | Critical |
| Open redirect | + sensitive cookie in URL fragment | Cookie theft | High |
| IDOR (read email) | + email-only password reset | Mass ATO | Critical |
| IDOR (read user) | + admin user has fixed ID | Targeted admin ATO | Critical |
| CSRF on email change | + no confirmation to old email | Silent ATO | Critical |
| CRLF injection | + Set-Cookie reflects | Session fixation | High |
| Mass assignment | + role field accepted | Privilege escalation | Critical |
| Mass assignment | + tenant_id field | Cross-tenant escape | Critical |
| Cookie without HttpOnly | + reflected XSS | Cookie steal | High |
| Cookie scope `.target.com` | + subdomain takeover | Session theft | Critical |
| Cookie scope `.target.com` | + XSS on any subdomain | Session theft | Critical |
| 2FA verify endpoint accepts old codes | + race condition | 2FA bypass | High |
| Password reset token in URL | + sent via Referer | Token leak | High |
| OAuth state not validated | + reachable callback | OAuth CSRF | High-Critical |
| JWT alg=none accepted | + Authorization endpoint trusts | Auth bypass | Critical |
| JWT key confusion (RS→HS) | + public key obtainable | Auth bypass | Critical |
| JWT kid path traversal | + filesystem accessible | Auth bypass | Critical |

### B. Information disclosure chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| Stack trace with paths | + path traversal endpoint | LFI to known sensitive file | High |
| User enumeration | + password leak in DB dump (public) | Credential stuffing target | Medium |
| GraphQL introspection | + IDOR found via schema | Data exfil | High |
| Version disclosure | + matching CVE with exploit | RCE potential | Critical |
| Internal IP in headers | + SSRF endpoint | Internal scan | High |
| Internal hostname in JS | + SSRF to that hostname | Cross-service access | Critical |
| AWS Account ID exposed | + IAM creds discovered later | Targeted IAM attack | High |
| robots.txt admin paths | + auth bypass on those paths | Admin access | Critical |

### C. Client-side chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| Reflected XSS (popup) | + cookie not HttpOnly | Session steal | High |
| Reflected XSS (popup) | + cached response | Mass XSS | Critical |
| Stored XSS (own profile) | + admin views profile | Admin ATO | Critical |
| Stored XSS (comments) | + email notifications include comment | Email-rendered XSS | High |
| DOM XSS via location.hash | + cookie sensitive | Session steal | High |
| SVG upload | + rendered inline (not download) | Stored XSS | High |
| CORS reflects origin | + credentials true | Cross-origin reads | High |
| postMessage no origin check | + sensitive data passed | Cross-frame data steal | High |
| Cache poisoning (unkeyed header) | + reflected XSS | Mass XSS | Critical |
| Cache poisoning | + phishing redirect | Global phishing | High |

### D. Server-side chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| SSRF (localhost only) | + internal admin endpoint reachable | Admin access | Critical |
| SSRF | + cloud metadata reachable | IAM creds | Critical |
| SSRF | + Redis/Memcache | RCE via cache poison | Critical |
| File upload (SVG) | + admin role views | Admin ATO | Critical |
| File upload (PHP) | + Apache + .htaccess upload | RCE | Critical |
| SSTI (sandboxed) | + sandbox escape known | RCE | Critical |
| SQLi (blind) | + file read primitive | Source code leak | High-Critical |
| HTTP smuggling | + cache poisoning | Mass impact | Critical |
| HTTP smuggling | + auth front-end | Bypass auth | Critical |

### E. Business logic chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| Coupon reuse race | + high-value purchase | Financial loss | High |
| Negative quantity | + processed by accounting | Refund abuse | High |
| Workflow skip (no payment) | + delivery automated | Free product | Critical |
| Tier downgrade trick | + retained access | Feature theft | Medium-High |
| Refund-to-different-card | + IDOR on payment IDs | Steal funds | Critical |

### F. Cloud chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| AWS key found (read only) | + bucket has PII | PII access | High |
| Firebase RTDB readable | + user data stored | PII access | Critical |
| Cognito unauth identity | + role with S3 write | Persistence + read/write | Critical |
| Open S3 bucket (metadata) | + sensitive file naming | Targeted exfil | High |
| Subdomain takeover | + cookie scope wide | Cookie theft | Critical |
| GitHub Actions secret in logs | + active credential | Account compromise | Critical |

### G. AI / LLM chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| Prompt injection | + AI has email tool | Send-email-as-user | High |
| Prompt injection | + AI has code-exec | RCE | Critical |
| Indirect injection via URL | + markdown image rendered | User data exfil | Critical |
| RAG poisoning | + cross-user index | Cross-tenant leak | High-Critical |
| Memory persistence | + auto-applied across sessions | Persistent attack | High |
| Chat history IDOR | + sensitive conversations | Data leak | High |

### H. Network chains

| Weak finding | Condition | Combined | Severity |
|---|---|---|---|
| Open port to Elastic | + no auth | Data exfil | Critical |
| Open Redis | + no auth | RCE via SLAVEOF/MODULE | Critical |
| Open Kubernetes API | + unauth allowed | Cluster takeover | Critical |
| Internal port via SSRF | + service has CVE | RCE | Critical |

---

## How to identify a chain opportunity

Ask:

1. **"What does this finding ENABLE?"**
   - IDOR reading data → enables targeted attack on that data
   - Open redirect → enables phishing or token theft if chained
   - XSS → enables anything the victim's browser can do

2. **"What does the next-step bug NEED that this gives me?"**
   - ATO needs: email + password reset OR cookie steal OR token forge
   - Mass impact needs: caching OR routing OR storage in shared place
   - Internal access needs: SSRF OR auth bypass OR exposed internal service

3. **"Have I checked the obvious adjacent vulns?"**
   - When you find IDOR, immediately test reset/email flows
   - When you find XSS, immediately check cookies
   - When you find open redirect, immediately check OAuth
   - When you find SSRF, immediately check cloud metadata

---

## Chain report format

In your report, **lead with the chain**:

```markdown
## Critical: ATO chain via IDOR + email-only password reset

### Summary
Two findings combine for full ATO:
1. IDOR at /api/user/{id} exposes any user's email
2. Password reset accepts email-only (no challenge / 2FA)

Chained: read victim email → trigger reset → use token → ATO.
```

Don't bury individual findings inside a chain — describe the chain holistically. Some programs reward the combined report higher than two separate ones.

---

## Pitfalls

1. **Chains where one link is intermittent.** Each link must be 100% reproducible.
2. **Speculation in chains.** "If we found XSS, we could chain..." — don't speculate, find the XSS first.
3. **Forking chains.** If chain has 5 links, only A→B→C→D→E in order — if D depends on C and you skip C, the chain breaks.
4. **Self-XSS as link.** A chain starting with self-XSS still fails — the chain inherits the unsubmittable link.
5. **Reporting chains as separate bugs.** Reduces overall payout. Submit as one chain if findings are tightly coupled.

---

## Pro tip

When you find a finding that LOOKS weak, immediately ask:
- What's the worst case THIS could enable?
- What other bugs would this combine well with?
- Should I test for THOSE other bugs now?

A 30-minute exploration after a weak finding often surfaces a chain that turns it into Critical.
