# Bugcrowd Report Template

> Bugcrowd uses VRT (Vulnerability Rating Taxonomy) + P1-P5 severity.

---

## Title
`P<1-5> — <vuln-class> in <endpoint> enables <impact>`

Examples:
- P1 — SSRF in document import URL → AWS IAM credential disclosure
- P2 — Stored XSS via SVG avatar enables session theft of profile viewers
- P3 — IDOR in GraphQL user query exposes PII of any user

---

## Summary

<1-2 sentences. The bug + its real-world impact.>

---

## VRT

**Category:** `<exact VRT path from https://bugcrowd.com/vulnerability-rating-taxonomy>`

Examples:
- Server-Side Request Forgery > Internal > Cloud Metadata
- Cross-Site Scripting (XSS) > Stored
- Broken Access Control > Insecure Direct Object Reference

**Suggested Priority:** `P<1-5>` — `<Critical / High / Medium / Low / Info>`

**Priority Justification (if proposing upgrade above VRT default):**
> Example: VRT default for "OAuth Misconfiguration > Redirect URI Bypass" is P3, but in this implementation it enables one-click ATO of any user. I'm proposing P1 because:
> - Zero credentials required
> - Affects all 2M+ users
> - Full session token capture

---

## Description

<3-5 sentences. Affected feature, root cause hypothesis.>

---

## Steps to Reproduce

1. <step 1>

2. <step 2>

3. Send:
```http
<exact HTTP request>
```

4. Response:
```json
<exact response>
```

5. <verification>

---

## Proof of Concept

- Attached: `screenshot-1.png`, `video-repro.mp4`, `repro.har`
- Verified on: `<browser, time, environment>`

---

## Impact

<Concrete. Specific. Business-grade.>

- Users affected: `<number / class>`
- Data exposed: `<type>`
- Attack precondition: `<unauth / authenticated / specific role>`
- Persistence: `<one-shot / persistent>`
- Chain potential: `<yes/no, link to chain report>`

---

## Suggested Fix

<Actionable. Specific.>

---

## CVSS (Supplementary)

`CVSS:3.1/AV:N/AC:L/PR:N/UI:N/S:U/C:H/I:N/A:N` = `7.5 / High`

---

## Notes

- Test accounts only; no real user data accessed
- Available for verification questions

