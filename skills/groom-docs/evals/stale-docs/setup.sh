#!/usr/bin/env bash
# Builds the sample project for this case.
set -eu
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }

w README.md <<'X'
# parcelbot

Sends a message when a parcel moves.

## Run it

    python3 run.py --port 8000

Then open http://localhost:8000. Settings are explained in [the settings page](docs/config.md).

## Test

    ./test.sh
X
w docs/settings.md <<'X'
# Settings

Set these as environment variables.

| Name | Meaning | Default |
|---|---|---|
| `PORT` | Port to listen on | 8000 |
| `POLL_SECONDS` | How often to check for news | 60 |
X
w docs/carriers.md <<'X'
# Carriers

Each carrier is a class in `carriers.py`.

We try a carrier three times before giving up. FastShip's contract requires it: they bill us for parcels we report as lost after fewer attempts.
X
w docs/decisions/001-polling.md <<'X'
# 1. Poll instead of webhooks

Date: 2025-02-11. Status: accepted.

Two of three carriers have no webhooks. We poll every 60 seconds from `run.py`, and check changes with `./test.sh`.
X
w CHANGELOG.md <<'X'
# Changelog

## 0.2.0
- Tests run with `./test.sh`
- `run.py` takes `--port`
X
w Makefile <<'X'
test:
	python3 -m unittest -q
X
w parcelbot/__init__.py </dev/null
w parcelbot/__main__.py <<'X'
"""Start parcelbot: python3 -m parcelbot"""
import os, sys

TOKEN = os.environ.get("CHAT_TOKEN")
PORT = int(os.environ.get("PORT", "9100"))
POLL_SECONDS = int(os.environ.get("POLL_SECONDS", "300"))

if __name__ == "__main__":
    if not TOKEN:
        sys.exit("CHAT_TOKEN is not set")
    print(f"listening on {PORT}, polling every {POLL_SECONDS}s")
X
w parcelbot/carriers/__init__.py <<'X'
ATTEMPTS = 1


class Carrier:
    def status(self, parcel):
        raise NotImplementedError


def fetch(carrier, parcel):
    for attempt in range(ATTEMPTS):
        try:
            return carrier.status(parcel)
        except OSError:
            continue
    return "lost"
X
w parcelbot/carriers/fastship.py <<'X'
from . import Carrier


class FastShip(Carrier):
    def status(self, parcel):
        return "moving"
X
w tests/__init__.py </dev/null
w tests/test_fetch.py <<'X'
import unittest
from parcelbot.carriers import fetch
from parcelbot.carriers.fastship import FastShip


class T(unittest.TestCase):
    def test_fetch(self):
        self.assertEqual(fetch(FastShip(), "p1"), "moving")
X
git init -qb main && git add -A && git -c user.name=Sam -c user.email=sam@example.com commit -qm "Start" || true
