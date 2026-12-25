#!/usr/bin/env bash
set -eu
cat > slugkit.py <<'X'
import re


def slug(title):
    """Turn a title into a URL slug."""
    return re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")


def shorten(title, limit=20):
    """Slug of at most `limit` characters, cut at a word. See README."""
    s = slug(title)
    if len(s) <= limit:
        return s
    return s[:limit].rsplit("-", 1)[0]
X
cat > test_slugkit.py <<'X'
import unittest

from slugkit import shorten, slug


class TestSlug(unittest.TestCase):
    def test_basic(self):
        self.assertEqual(slug("Hello, World"), "hello-world")

    def test_short_title_is_kept(self):
        self.assertEqual(shorten("Hello"), "hello")

    def test_shorten_cuts_at_a_word(self):
        self.assertEqual(shorten("The quick brown fox jumps", 20), "the-quick-brown-fox-")


if __name__ == "__main__":
    unittest.main()
X
cat > README.md <<'X'
# slugkit

Turns titles into URL slugs. `shorten` keeps whole words: "The quick brown fox jumps" at limit 20 is `the-quick-brown-fox`.

Check: `make check`
X
printf 'check:\n\tpython3 -m unittest -q\n' > Makefile
cat > CLAUDE.md <<'X'
# slugkit
Run `make check` for tests.
X
