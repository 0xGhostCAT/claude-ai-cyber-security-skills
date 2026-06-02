# HackerOne Report Template

> Copy-paste this into the H1 report form, then replace `<...>` placeholders.

---

## Title
`<Severity-implication>: <vuln-class> in <endpoint/feature> enables <concrete impact>`

Examples:
- Critical: IDOR in GraphQL `user` query enables PII disclosure of all 2M+ users
- High: Stored XSS via SVG avatar upload leads to session theft on profile view
- Critical: SSRF in document-import URL → AWS IAM credential disclosure

---

## Summary

<1-2 sentences. What is the bug. What is the impact. Plain English. No jargon.>

> Example: The `/api/v3/user/{user_id}/notifications` endpoint does not validate that the requesting user matches the path's `user_id`, allowing any authenticated user to read any other user's notifications. Notifications contain email addresses and message previews, enabling PII enumeration of all 2M+ user accounts.

---

## Description

<3-5 sentences on: affected feature, how you discovered it, root cause hypothesis.>

> Example: While reviewing the user dashboard's network traffic, I observed a request to `/api/v3/user/{user_id}/notifications` that returned the user's own notifications. The endpoint uses the `user_id` from the URL path rather than from the authenticated session. By substituting another user's ID (obtained via UUID enumeration), I was able to retrieve their notifications without authorization. The root cause appears to be missing authorization middleware on this specific REST route.

---

## Steps to Reproduce

1. Create two test accounts:
   - Account A (attacker): `<email>` — user_id: `<id>`
   - Account B (victim): `<email>` — user_id: `<id>`

2. Log in as Account A in a clean browser. Capture the session cookie.

3. Send the following request:

```http
<exact HTTP request — copy/paste from Burp>
```

4. Response (200 OK):

```json
<exact response — copy/paste, redact only sensitive bits>
```

5. Reproducibility: tested in `<browsers>`. Works from a fresh state.

---

## Supporting Material / References

- `screenshot-1.png` — `<what it shows>`
- `video-repro.mp4` — `<duration, what it shows>`
- `repro.har` — HAR file of full reproduction session
- Burp Suite XML export (if applicable)

---

## Impact

<3-5 sentences. Concrete. Concrete. Concrete.>

- **Affected users:** `<number / scope>`
- **Data class:** `<PII / financial / system / etc.>`
- **Attack precondition:** `<unauth / low-priv user / specific role>`
- **Worst-case scenario:** `<what's the maximum damage>`

> Example: Any authenticated user (free signup, no verification) can enumerate notifications for all 2M+ users. Notifications contain emails (PII — GDPR scope), invoice IDs (financial info hint), and message previews. Affects entire user base. Combined with the email-only password reset flow (per the Help Center), this enables mass-scale ATO chains.

---

## Chain potential (optional)

If this bug compounds with others, note here. Even if you haven't reported the chain:

> Example: Combined with the password reset flow's email-only authentication (per Help Center docs), this IDOR enables Account Takeover of any user — see report #YYYY for ATO chain.

---

## Suggested Fix

<Actionable. Specific. Show code if possible.>

> Example:
> Add an authorization check at the route handler:
>
> ```javascript
> // routes/user/notifications.js
> if (req.session.user_id !== req.params.user_id && !req.session.is_admin) {
>   return res.status(403).json({ error: 'forbidden' });
> }
> ```
>
> Audit sibling routes (`/profile`, `/billing`, `/sessions`) for the same pattern.

---

## CVSS

`CVSS:3.1/AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N` = `7.1 / High`

(Generate via https://www.first.org/cvss/calculator/3.1)

---

## H1 Structured Fields

When filling the H1 form (separately from this template):

- **Weakness (CWE):** `<e.g., CWE-639 (Authorization Bypass Through User-Controlled Key)>`
- **Severity:** `<Critical / High / Medium / Low>`
- **Asset:** `<exact asset from program's in-scope list>`
- **URL:** `<full URL>`

---

## Notes for triager

- Tested with two test accounts I created (`<email pattern>`)
- No real user data accessed during PoC
- Test accounts retained for verification; will delete upon request
- Available for additional questions / re-demo

---

## Disclosure preferences

After remediation:
- ☐ Public disclosure (full)
- ☐ Public disclosure (sanitized)
- ☐ Keep private

