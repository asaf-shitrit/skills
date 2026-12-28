#!/usr/bin/env bash
# Builds the sample project for this case.
set -eu
w() { mkdir -p "$(dirname "$1")"; cat > "$1"; }

w CLAUDE.md <<'X'
# Project instructions

- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.
- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.
- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.

## History
- March: moved from Flask to FastAPI. Do not use Flask.
- April: renamed `core/` to `billing/`.

- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.
- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.
- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.

## Rules
- Amounts are integer cents. A float caused a refund bug in May.
- Run `npm test` before you finish.
- Never call `sync_ledger()` twice in one request.

- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.
- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.
- Write clean, readable code.
- Follow best practices.
- Use meaningful variable names.
- Python uses indentation for blocks.
- Keep functions small.
- Handle errors properly.
- IMPORTANT: ALWAYS think carefully before acting.
- Prefer composition over inheritance.
- Don't repeat yourself.
- Use 4 spaces, never tabs.
- Lines are at most 88 characters.
- Sort imports.
- Be concise.
- Write good commit messages.
- Consider edge cases.
- Avoid magic numbers.
X
w Makefile <<'X'
check:
	python3 -m unittest -q
X
w ruff.toml <<'X'
line-length = 88
[lint]
select = ["E", "F", "I"]
X
w billing/__init__.py <<'X'
def refund(cents, percent):
    return cents * percent // 100


def sync_ledger():
    pass
X
w tests/__init__.py </dev/null
w tests/test_refund.py <<'X'
import unittest
from billing import refund


class T(unittest.TestCase):
    def test_refund(self):
        self.assertEqual(refund(999, 50), 499)
X
git init -qb main && git add -A && git -c user.name=Sam -c user.email=sam@example.com commit -qm "Start" || true
