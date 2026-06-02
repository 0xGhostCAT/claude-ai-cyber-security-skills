#!/usr/bin/env python3
"""
claude-cybersecurity-skills: real-time Certificate Transparency monitor

Listens to CertStream (https://certstream.calidog.io) and alerts when
new certs are issued for in-scope target domains.

Usage:
    pip install certstream requests
    python3 certstream-monitor.py

Set environment variables:
    BB_TARGETS         comma-separated root domains (e.g., "target1.com,target2.io")
    BB_WEBHOOK         Discord webhook URL
    BB_TARGETS_FILE    path to file with one root domain per line (alternative to BB_TARGETS)
"""

import os
import sys
import re
import logging

try:
    import certstream
    import requests
except ImportError:
    print("Run: pip install certstream requests", file=sys.stderr)
    sys.exit(1)

logging.basicConfig(level=logging.INFO, format='%(asctime)s %(levelname)s %(message)s')
log = logging.getLogger('bb-certstream')


# Load targets
def load_targets():
    targets = set()

    env_targets = os.environ.get('BB_TARGETS', '').strip()
    if env_targets:
        for t in env_targets.split(','):
            t = t.strip().lower()
            if t:
                targets.add(t)

    targets_file = os.environ.get(
        'BB_TARGETS_FILE',
        os.path.expanduser('~/ccs-state/targets.txt')
    )
    if os.path.exists(targets_file):
        with open(targets_file) as f:
            for line in f:
                line = line.strip().lower()
                if line and not line.startswith('#'):
                    targets.add(line)

    return targets


WEBHOOK = os.environ.get('BB_WEBHOOK', '').strip()
TARGETS = load_targets()

if not TARGETS:
    log.error("No targets configured. Set BB_TARGETS or create ~/ccs-state/targets.txt")
    sys.exit(1)

if not WEBHOOK:
    log.warning("BB_WEBHOOK not set — will log to stdout only, no Discord alerts.")

log.info(f"Monitoring CT logs for {len(TARGETS)} root targets")
log.info(f"Targets: {sorted(TARGETS)}")


def notify(message):
    """Send to Discord webhook or stdout fallback."""
    if WEBHOOK:
        try:
            requests.post(WEBHOOK, json={'content': message}, timeout=5)
        except Exception as e:
            log.error(f"Webhook failed: {e}")
            print(message)
    else:
        print(message)


def matches_target(domain):
    """Return matching target if domain is in-scope, else None."""
    d = domain.lower().lstrip('*.')
    for t in TARGETS:
        if d == t or d.endswith('.' + t):
            return t
    return None


def callback(message, context):
    """Called by certstream lib on each CT update."""
    if message.get('message_type') != 'certificate_update':
        return

    try:
        domains = message['data']['leaf_cert']['all_domains']
    except (KeyError, TypeError):
        return

    seen_targets = set()
    matches = []
    for d in domains:
        target = matches_target(d)
        if target and target not in seen_targets:
            matches.append((d, target))
            seen_targets.add(target)

    if not matches:
        return

    # Build alert
    issuer = message['data']['leaf_cert'].get('issuer', {}).get('O', 'unknown')
    not_before = message['data']['leaf_cert'].get('not_before', 0)

    msg = "🆕 **New cert** (CT log):\n"
    for domain, target in matches:
        msg += f"  • `{domain}` (target: `{target}`)\n"
    msg += f"  Issuer: {issuer}\n"

    notify(msg)
    log.info(f"Cert alert: {[d for d,_ in matches]}")


def on_open():
    log.info("Connected to CertStream")


def on_error(exception):
    log.error(f"CertStream error: {exception}")


if __name__ == "__main__":
    log.info("Listening...")
    certstream.listen_for_events(
        callback,
        url='wss://certstream.calidog.io/',
        on_open=on_open,
        on_error=on_error,
    )
