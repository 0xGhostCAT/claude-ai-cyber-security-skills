# Contributing to claude-cybersecurity-skills

Thanks for considering a contribution. Bug bounty arsenals improve via community knowledge.

## What we welcome

| Type | Where | Notes |
|---|---|---|
| New skill | `skills/XX-<name>/SKILL.md` | Follow existing structure |
| Payload addition | `arsenal/<class>-payloads/` | Tested + sourced |
| Custom nuclei template | `arsenal/nuclei-templates/bb-<name>.yaml` | Severity-justified |
| Custom sqlmap tamper | `arsenal/sqlmap-tampers/bb_<name>.py` | With WAF rationale |
| Custom semgrep rule | `arsenal/semgrep-rules/` | With false-positive notes |
| Tool cheatsheet | `docs/tool-cheatsheets/<tool>.md` | Practical examples |
| Playbook | `playbooks/<name>.md` | Multi-skill chain |
| Report template (new platform) | `templates/<platform>-template.md` | Document platform quirks |
| Wordlist | `arsenal/wordlists/<name>.txt` | Curated, not bulk dumps |
| Bug fix in scripts | `scripts/` | With reproduction |
| Documentation | `docs/` | FAQ entries always welcome |

## What we DON'T accept

- **Exploit binaries** (malware, encoded shellcode) — link to other repos if necessary
- **Stolen content** (lifted wordlists without credit, ripped SKILL content)
- **Misuse-focused content** (instructions specifically for unauthorized access)
- **Bulky dependencies** (no large binaries; reference them via INSTALL.sh)
- **PII or confidential examples** in payloads / wordlists

## Process

1. **Open an issue first** for non-trivial changes — discuss before writing.
2. **Fork + branch** from `main`.
3. **Follow existing structure** — check a neighboring SKILL.md for the format.
4. **Test what you submit** — payloads should be verified working.
5. **Add the source / credit** if borrowing from external work.
6. **Submit PR** with:
   - Clear title
   - Description of what + why
   - Any tests / verification you did

## Style

### Skill files

- YAML frontmatter required (`name`, `description`, `metadata`)
- Sections: When to invoke, Methodology, Examples, Cross-references, Common pitfalls
- Use markdown tables for cheatsheets
- Cross-reference other skills with `[[name]]`

### Payload files

- Comments explain context, not just code
- Group by attack purpose (WAF bypass, encoding, etc.)
- Note source if from public disclosure / well-known list

### Nuclei templates

- Severity must match real impact (no inflated CVSS)
- Add `tags: claude-cybersecurity-skills` for filtering
- Description must explain what it detects + why severity is justified
- Include extractors for actionable data (don't just say "vulnerable")

### Scripts

- Bash: `set -euo pipefail` at top
- Python: format with `black`; type hints encouraged
- All scripts: include usage example in header comment

## Code of conduct

- **Be respectful.** Disagreements are fine; insults are not.
- **Credit contributors.** Reference original authors of payloads / techniques.
- **Don't doxx or attack.** Even bad-faith maintainers of bug bounty programs.
- **Don't share NDA'd information.** Even in fictional examples.
- **Don't promote unauthorized testing.** All content must be for authorized targets.

## License

By contributing, you agree your contribution is under the MIT License (see `LICENSE`).

## Where to start

If you're new to contributing, easy wins:

- Add an entry to `docs/faq.md`
- Add a tool cheatsheet (`docs/tool-cheatsheets/`)
- Add payload variants to existing arsenal files
- Fix a typo / improve unclear documentation
- Add a "real-world example" disclosed report link to a skill

## Need help?

- GitHub Discussions for general questions
- Issues for specific problems / requests
- Discord (if exists) for chat

Thanks for making claude-cybersecurity-skills better.
