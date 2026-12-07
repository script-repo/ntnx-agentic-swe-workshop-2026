"""Tiny HTTP helper for the acceptance checks. Standard library only.

Usage: BASE_URL=http://localhost:8080 pytest acceptance -q
"""
import json
import os
import urllib.error
import urllib.request
import uuid

BASE_URL = os.environ.get("BASE_URL", "").rstrip("/")


def uniq():
    """Short unique string so checks do not collide on shared data."""
    return uuid.uuid4().hex[:8]


def call(method, path, body=None, timeout=10):
    """Send a request. Returns (status_code, parsed_json_or_text_or_None)."""
    if not BASE_URL:
        raise RuntimeError("Set BASE_URL first, e.g. BASE_URL=http://localhost:8080")
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(BASE_URL + path, data=data, method=method,
                                 headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            raw = resp.read().decode()
            status = resp.status
    except urllib.error.HTTPError as err:
        raw = err.read().decode()
        status = err.code
    if not raw:
        return status, None
    try:
        return status, json.loads(raw)
    except ValueError:
        return status, raw
