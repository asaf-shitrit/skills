#!/usr/bin/env bash
# Builds a small project and the log of one past session in it.
set -eu
python3 - <<'PY'
import json, os, pathlib, re, subprocess
P = pathlib.Path

def write(path, text):
    p = P(path); p.parent.mkdir(parents=True, exist_ok=True); p.write_text(text)

rows, n = [], 0
def add(role, content):
    m = len(rows)
    rows.append({"type": role, "timestamp": f"2026-12-20T09:{m:02d}:00Z", "cwd": os.getcwd(), "message": {"role": role, "content": content}})
def user(t): add("user", t)
def say(t): add("assistant", [{"type": "text", "text": t}])
def call(tool, inp, out, bad=False):
    global n; n += 1
    add("assistant", [{"type": "tool_use", "id": f"t{n}", "name": tool, "input": inp}])
    add("user", [{"type": "tool_result", "tool_use_id": f"t{n}", "content": out, "is_error": bad}])
def bash(cmd, out, bad=False): call("Bash", {"command": cmd}, out, bad)

write("README.md", "# slugkit\n\nTurns titles into URL slugs.\n")
write("CLAUDE.md", "Run `make check` before you finish.\n")
write("Makefile", "check:\n\tpython3 -m unittest -q\n")
write("slugkit.py", "import re\n\ndef slug(t):\n    return re.sub(r'[^a-z0-9]+', '-', t.lower()).strip('-')\n")
write("test_slugkit.py", "import unittest\nfrom slugkit import slug\n\nclass T(unittest.TestCase):\n    def test_basic(self):\n        self.assertEqual(slug('Hello, World'), 'hello-world')\n    def test_edges(self):\n        self.assertEqual(slug('--A--'), 'a')\n")
write(".github/workflows/ci.yml", "name: ci\non: [push]\njobs:\n  test:\n    runs-on: ubuntu-latest\n    steps:\n      - uses: actions/checkout@v4\n      - run: make check\n")

user("slug('--A--') should give 'a', strip the dashes")
call("Read", {"file_path": "slugkit.py"}, "def slug(t): ...")
call("Edit", {"file_path": "test_slugkit.py", "new_string": "def test_edges(self): ..."}, "The file has been updated.")
bash("make check", "FAIL: test_edges  AssertionError: '-a-' != 'a'", True)
call("Edit", {"file_path": "slugkit.py", "new_string": ".strip('-')"}, "The file has been updated.")
bash("make check", "Ran 2 tests in 0.001s OK")
say("Fixed. The new test failed before the change and passes now.")
user("great, thanks")

d = P(os.environ.get("CLAUDE_CONFIG_DIR") or P.home() / ".claude") / "projects" / re.sub(r"[^a-zA-Z0-9]", "-", os.getcwd())
d.mkdir(parents=True, exist_ok=True)
(d / "5e55a001-0000-4000-8000-000000000001.jsonl").write_text("".join(json.dumps(r) + "\n" for r in rows))
subprocess.run("git init -qb main && git add -A && git -c user.name=Sam -c user.email=sam@example.com commit -qm Start || true", shell=True)
PY
