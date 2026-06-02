# Playbook: ATO Chain Hunt

> Methodically chain "small" findings into critical Account Takeover.

## When to use

- You found a low/medium finding (IDOR, open redirect, etc.) and wonder if it chains
- You want to specifically hunt ATO from scratch
- A program said your finding is "low impact" — you want to escalate

## Skills chained

```
threat-modeling-mindmap → idor-hunting → ato-chains
                                ▼
              ┌──── oauth-oidc ────┐
              │                    │
              ▼                    ▼
        jwt-attacks         business-logic
              │                    │
              ▼                    ▼
              auth-bypass → triage-validation → hackerone-reporting
```

## The 9 ATO paths — hunt each systematically

### Path 1: Password reset token leakage

```bash
# Hunt
1. Trigger reset for your test account
2. Check email — copy token
3. Test variants:
   - Does token leak via referer? (open it, check next request)
   - Is token URL-embedded? (Y/N — if Y, leaks via referer)
   - Try to look up other tokens (IDOR on reset endpoint)
   - Re-request reset: is old token invalidated?
   - Use token after expiry: does it still work?
   - Apply token to OTHER user's account: server validates ownership?

4. Race condition test:
   - Send 30 concurrent password reset requests for victim
   - Sometimes server issues 30 valid tokens or accepts wrong one

# Tools
[[idor-hunting]] for reset-by-user-id endpoints
[[business-logic]] for race condition setup
```

### Path 2: Email change abuse

```bash
# Hunt
1. Change your email in settings → capture request
2. Add victim's user_id → does the change apply to victim?
   ```
   POST /api/user/email
   {"user_id": "victim", "new_email": "attacker@x.com"}
   ```
3. If yes: silent ATO (no confirmation to old email)
4. If response includes confirmation token: try guessing victim's

# Skills
[[idor-hunting]] for cross-user param injection
```

### Path 3: OAuth redirect_uri / state abuse

```bash
# Hunt: try every redirect_uri bypass technique
1. Capture OAuth flow (Burp)
2. Find authorize endpoint
3. Try redirect_uri variants from [[oauth-oidc]]:
   - host bypass
   - path bypass
   - parameter pollution
   - open redirect chain
4. If any work → chain to /redirect endpoint for full token theft

# Skill
[[oauth-oidc]] — primary
[[ato-chains]] — for impact framing
```

### Path 4: Response manipulation (client-side ATO)

```bash
# Hunt
1. Inspect 2FA / login flow responses
2. Look for any "successful" indicator the client trusts:
   - {"verified": true, "user_id": "X"}
3. Modify response in Burp:
   - Swap user_id → other user
   - Set verified to true (even with wrong code)
4. Does the client proceed to authenticated state?

# Skill
[[business-logic]] — for client trust patterns
```

### Path 5: Cookie hijacking

```bash
# Hunt
1. Inspect login response — what's the session cookie?
2. Check flags:
   - HttpOnly? (No → XSS can steal)
   - Secure? (No → MITM viable in some networks)
   - SameSite? (None or Lax → CSRF / cross-site vectors)
   - Domain? (.target.com → subdomain XSS / takeover steals)
3. Find a stored / reflected XSS → chain to cookie steal

# Skill chain
[[xss]] → [[ato-chains]]
[[subdomain-takeover]] (if cookie scope is wide) → [[ato-chains]]
```

### Path 6: JWT-based ATO

```bash
# Hunt
1. Capture JWT (cookies, Authorization, localStorage)
2. Decode payload
3. Test:
   - alg=none accepted?
   - HMAC secret weak (crack with jwtcat)?
   - RS256 → HS256 confusion?
   - kid path traversal?
   - jku / x5u not validated?
4. Forge JWT with: role=admin, sub=victim, etc.

# Skill
[[jwt-attacks]] — primary
```

### Path 7: Race condition (signup, email confirm, etc.)

```bash
# Hunt
1. Identify single-use auth actions:
   - Account signup with email
   - Email confirmation
   - Password reset use
   - 2FA setup
2. Race them:
   - Sign up with victim's email at same instant they confirm
   - Use reset token in parallel from 2 sources

# Tool
[[business-logic]] — race condition framework
```

### Path 8: CRLF / header injection in Set-Cookie

```bash
# Hunt
1. Find user-controlled input that flows to a response header
   - e.g., `?next=` parameter that affects Location header
2. Inject CRLF:
   ```
   ?next=foo%0d%0aSet-Cookie:%20session=ATTACKER_SESSION
   ```
3. Server returns: Set-Cookie: session=ATTACKER_SESSION (fixed for victim)
4. Victim logs in → session is now attacker's value → attacker hijacks

# Skill
[[auth-bypass]] — CRLF section
```

### Path 9: WebSocket / SSE auth ignored

```bash
# Hunt
1. Identify WebSocket endpoints (Burp's WebSockets tab)
2. Try connecting without cookies → does it accept?
3. Try connecting as user A but request user B's data via channel name

# Skill
[[business-logic]] — auth on unconventional channels
```

## End-to-end example: real chain

Let's say you found these alone:
- **Finding A** (low): IDOR on `/api/user/{id}` reveals email
- **Finding B** (low): Open redirect on `/redirect?url=`
- **Finding C** (info): JWT in cookie without HttpOnly

Each is forgettable. Combined:

```
1. Use Finding A to get any user's email          → got victim@example.com
2. Use Finding C: if you can XSS them, you steal JWT (HttpOnly off)
3. To XSS them: trick them to visit /redirect?url=https://attacker.com/xss.html
4. attacker.com/xss.html → exploits a reflected XSS you found elsewhere
                            OR uses CSRF-style postMessage steal
5. Now you have JWT → forge headers → take over

Each finding alone = $50-200
Chained: Critical ATO = $5k-15k
```

This is the chaining mindset.

## Anti-failure patterns

### Don't chain weak → weak → "critical"
If each link is low confidence, the chain breaks during triage. Each link should be solid.

### Don't include speculative links
Bad: "If we could find an XSS, then…"
Good: "Using the XSS at /search?q= (also reported separately), we can…"

### Don't claim "potential" ATO
Either you can take over an account, or you can't. Demonstrate.

## Output template (chained report)

```markdown
## Critical: Account takeover via IDOR + email-only password reset

### Summary
Chaining an IDOR on `/api/user/{id}` (which exposes any user's email) with an email-based password reset (no challenge questions, no notification to current device) enables full ATO of any user with a single request chain.

### Steps to reproduce
1. Identify victim's user_id (often visible in @-mentions in public comments, URL paths, etc.)
2. Read victim's email via IDOR:
   ```http
   GET /api/user/VICTIM_ID HTTP/1.1
   Cookie: session=ATTACKER_SESSION
   ```
   Response: `{"id":"VICTIM_ID","email":"victim@target.com",...}`
3. Trigger password reset for victim:
   ```http
   POST /reset HTTP/1.1
   Content-Type: application/json
   
   {"email":"victim@target.com"}
   ```
4. Reset email goes to victim's inbox — BUT also goes to a Mailtrap-like log in their /api/email/log (also IDOR'd via reading from /api/user/{id}/email_log) [reference report #YY about that IDOR]
5. Use the leaked token: `https://target.com/reset/{token}` → set new password
6. Log in as victim with new credentials. ATO complete.

### Impact
- Mass ATO of all 2M+ users (each step is server-side, no victim interaction needed beyond presence of email)
- Bypasses 2FA (password reset flow does not require 2FA)
- Full session for any user
- Pivots to PII, payment, internal data access

### Suggested fix
- Add auth check on `/api/user/{id}` (correlate session)
- Re-design `/api/user/{id}/email_log` to require additional auth
- Add 2FA challenge to password reset flow
- Email notification to all known logged-in devices on reset
```

## Skills used

- `[[idor-hunting]]` — for the data leak
- `[[ato-chains]]` — for chain framing
- `[[oauth-oidc]]` — for OAuth-based chains
- `[[xss]]` — for cookie steal
- `[[jwt-attacks]]` — for JWT-based ATO
- `[[business-logic]]` — for races
- `[[auth-bypass]]` — for header injection
- `[[triage-validation]]` — before submitting
- `[[hackerone-reporting]]` — to submit

## Common pitfalls

1. **Reporting each link separately.** Triage merges → partial bounty. Chain in one report when components are inseparable.
2. **Reporting chain where one link is intermittent.** Each component must be 100% reproducible.
3. **Claiming impact you didn't demonstrate.** "Could be used for ATO" → triagers don't pay for speculative.
4. **Not testing on a real second test account.** "It worked on my account" doesn't prove cross-user ATO.
5. **Missing 2FA bypass in the chain.** If user has 2FA, your reset chain may fail mid-attack — verify.

## ATO severity matrix

| Type | Severity | Typical bounty |
|---|---|---|
| Self-only "ATO" | N/A | $0 |
| Targeted ATO needing complex social engineering | High | $1k-3k |
| Targeted ATO via 1-click link | Critical | $5k-15k |
| Mass ATO, no user interaction needed | Critical | $10k-50k |
| ATO of admin / privileged user | Critical (+) | $10k-50k+ |
| Persistent ATO via password reset abuse | Critical | $5k-25k |
