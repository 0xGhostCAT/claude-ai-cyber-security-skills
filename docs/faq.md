# FAQ — claude-cybersecurity-skills

> Common questions about using the arsenal.

---

## Q: I'm new to bug bounty. Where do I start?

**A:** Don't start by running tools. Start by **reading**.

1. Read 5 disclosed reports on HackerOne for your skill level (Medium → High).
2. Read `[[program-selection]]` and `[[scope-analysis]]` skills.
3. Sign up for **PortSwigger Web Security Academy** (free) and do at least 10 labs.
4. **Then** start with a private program (less competition).

The arsenal accelerates an experienced hunter. It doesn't replace fundamentals.

---

## Q: Why does my report keep getting marked N/A?

**A:** Run through `docs/7-question-gate.md` BEFORE submitting.

Common N/A causes:
1. Out of scope (didn't read scope carefully)
2. Vuln class excluded (didn't check OOS list)
3. Self-impact only (chain to cross-user / persistent)
4. Theoretical impact ("could be used for...")
5. Already known (duplicate)
6. Inflated severity (triager downgrades to Info)

---

## Q: How do I avoid getting banned by WAFs?

**A:**
- Rate limit your tools: `nuclei -rate-limit 50`, `ffuf -t 50`, `naabu -rate 1000`
- Use `--random-agent` on sqlmap
- Throttle subdomain enum to avoid DNS provider rate limits
- **For private programs:** ask the program manager if your IP can be allowlisted
- If banned, change IP (VPN / VPS) before continuing

---

## Q: Do I need a VPS for continuous monitoring?

**A:** No — you can use **GitHub Actions** for free. See `playbooks/continuous-recon-pipeline.md` option B.

But a $5/month VPS is more flexible (cron, certstream service, custom scripts).

---

## Q: Which programs should I hunt?

**A:** Run `[[program-selection]]` skill. Generally:
- Private invites > public
- < 1-year-old > > older programs (less competition)
- Specific scope > "*.target.com" only (less competition, more careful triage)
- Has VRT/CVSS table > unclear bounty range

Avoid:
- 4+ year public programs (hunted dry)
- Programs with high N/A rates (visible on disclosed)
- Programs that downgrade aggressively

---

## Q: How long until I find my first bug?

**A:** Varies wildly. Some find on day 1, some take 3 months.

Typical realistic:
- Beginner (web basics solid): 2-6 weeks
- Intermediate: 1-2 weeks per program
- Experienced: same-day to first week

The arsenal compresses this — but the **decision-making** (what to test, when to stop, what to report) takes practice.

---

## Q: I have $0. Is bug bounty for me?

**A:** Yes — but you need:
- A laptop (yours)
- Internet
- Time (10-20 hrs/week)
- VPS optional ($5/month after first bounty)

You can start completely free with GitHub Actions + free API tiers.

---

## Q: How much do hunters earn?

**A:** Very wide range. Public numbers:
- Beginner (irregular): $100-1k/month
- Part-time consistent: $1k-5k/month
- Full-time professional: $5k-50k/month
- Top earners: $100k+/year

Don't quit your day job until you're consistently earning 12+ months at your salary level.

---

## Q: Do I need to know multiple programming languages?

**A:** Helpful, not required. Priorities:
- HTTP / web basics (essential)
- JavaScript (web bugs need this)
- Python or Bash (scripting)
- One backend lang familiarly (PHP / Node / Java / Ruby)

You don't need to write systems code. You need to read code well enough to spot the bug.

---

## Q: Burp vs ZAP vs Caido?

**A:**
- **Burp Suite Community** (free): adequate for most BB work
- **Burp Suite Professional** ($475/year): worth it for high-volume hunters (intruder, repeater workspaces, scanner)
- **ZAP** (free): solid alternative; slightly less ergonomic
- **Caido** (paid/free): newer, smaller community but growing

Start with Burp Community → upgrade to Pro after first $1k bounty.

---

## Q: Am I allowed to share findings on Twitter / Discord?

**A:** **NOT before disclosure.** Most programs require waiting until:
- Bug is fixed
- Bug is publicly disclosed by the program OR a coordinated date

Premature sharing → ban from the program. Possibly legal action.

After disclosure, sharing is great for your reputation.

---

## Q: What if I find something but the program is paused or removed me?

**A:**
- **Stop testing immediately.**
- If you have findings already documented: contact the program manager through their support / disclosed channel.
- Don't escalate to public disclosure without coordinating.
- If unfair: contact platform support (HackerOne / Bugcrowd support).

---

## Q: How do I handle "Self-XSS" when the program rejects it?

**A:** Most Self-XSS is N/A. Exceptions:
- Self-XSS in a feature that affects others (e.g., custom email templates other users see → not really self-XSS)
- Chained to ATO via mass distribution (rare)
- Combined with clickjacking to make victims trigger it (rare)

Generally: if it's purely self-XSS, move on.

---

## Q: Should I use AI / LLM to help with bug hunting?

**A:** Yes, with caveats:
- AI is great for **explaining concepts**, suggesting **payloads**, writing **PoC code**
- AI is bad at **judgement** (impact framing, severity)
- Don't paste **real PoC of real bugs** to public AI services (data leak risk)
- Don't paste **target's actual code or responses** to public AI (NDA / scope violation)
- claude-cybersecurity-skills is **designed for Claude Code** (private, local) — safer than ChatGPT/web for BB work

---

## Q: What's the difference between claude-cybersecurity-skills and Masriyan's repo?

**A:**
- Masriyan: broad cybersecurity (15 domains: recon, exploit, RE, malware, IR, etc.)
- claude-cybersecurity-skills: bug bounty focused (30 skills for H1/BC workflow)
- Masriyan: methodology + scripts
- claude-cybersecurity-skills: tools + payloads + custom templates + report templates + continuous monitoring

Different audiences. claude-cybersecurity-skills is sharper for hunters; Masriyan is broader for security generalists.

---

## Q: Can I contribute?

**A:** Yes. See `docs/contributing.md` (if exists) or open a PR.

Most valuable contributions:
- New custom nuclei templates
- New sqlmap tampers
- Payload additions
- Skill improvements (e.g., new vuln classes)
- Report templates for new platforms

---

## Q: Where do I report bugs IN claude-cybersecurity-skills itself?

**A:** GitHub issues. We use responsible disclosure for any tool that could be misused.

---

## Q: What's next?

**A:** Two paths:

1. **Hunt:** Pick a program, run `[[program-selection]]`, follow `playbooks/new-target-day1.md`.
2. **Learn:** Read all the SKILL.md files. Build mental models. Then hunt.

Most people benefit from **doing while learning** — pick a target, start hunting, learn from bugs/non-bugs as you go.

Good hunting.
