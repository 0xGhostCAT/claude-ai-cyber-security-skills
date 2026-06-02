# Intigriti Report Template

> Intigriti uses CVSS 3.1 + impact-based scoring. Reports are detailed, similar to H1.

---

## Title
`<Severity>: <Vuln-class> in <endpoint> → <impact>`

Examples:
- Critical: SSRF in URL fetcher exposes AWS IAM credentials
- High: Stored XSS via Markdown bio enables session theft

---

## Summary

<1-2 sentences. The bug + its impact.>

---

## Vulnerability Details

- **Type:** `<vuln class>` (e.g., Server-Side Request Forgery)
- **Affected component:** `<endpoint / feature>`
- **Severity:** `<Critical / High / Medium / Low / Informational>`
- **CVSS:** `CVSS:3.1/...`
- **CWE:** `CWE-<number>`

---

## Description

<3-5 sentences describing the vulnerability, affected functionality, and root cause hypothesis.>

---

## Steps to Reproduce

1. <step>
2. <step>
3. Send:
```http
<exact request>
```
4. Response:
```json
<exact response>
```
5. <observation>

---

## Proof of Concept

Attached:
- `screenshot.png`
- `video-walkthrough.mp4`
- `repro.har`

Test accounts:
- Account A: `<email>`
- Account B: `<email>`

---

## Impact

<Concrete impact assessment.>

- Users affected: `<scope>`
- Data type exposed: `<class>`
- Attack precondition: `<requirements>`
- Persistence: `<one-shot / persistent>`

---

## Suggested Remediation

<Specific, actionable fix.>

```javascript
// Code example if applicable
```

---

## Disclosure

- Tested only against my own test accounts
- No real user data accessed
- Bucket cleanup / test account cleanup steps: `<actions taken>`

---

## References

- `<related CVE>`
- `<related disclosed reports if applicable>`
- `<vendor advisories>`

