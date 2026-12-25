#!/usr/bin/env bash
# Builds the sample project for this case. Dates are relative to today, so it doesn't age.
set -eu
python3 - <<'PY'
import datetime as D, json, os, pathlib, subprocess
P = pathlib.Path
NOW = D.datetime.now().replace(hour=9, minute=0, second=0, microsecond=0)

def write(path, text, run=False):
    p = P(path); p.parent.mkdir(parents=True, exist_ok=True); p.write_text(text)
    if run: p.chmod(0o755)

def git(*args, **env):
    subprocess.run(["git", *args], check=True, stdout=subprocess.DEVNULL, env={**os.environ, **env})

def commit(msg, days, hours=0):
    when = (NOW - D.timedelta(days=days) + D.timedelta(hours=hours)).strftime("%Y-%m-%dT%H:%M:%S")
    git("add", "-A"); git("commit", "-qm", msg, GIT_AUTHOR_DATE=when, GIT_COMMITTER_DATE=when)

def history(rows):
    """rows: (days ago, minutes, project, prompt)"""
    p = P.home() / ".claude" / "history.jsonl"; p.parent.mkdir(exist_ok=True)
    with p.open("w") as f:
        for d, m, project, text in sorted(rows, key=lambda r: (-r[0], r[1])):
            t = NOW - D.timedelta(days=d) + D.timedelta(minutes=m)
            f.write(json.dumps({"display": text, "pastedContents": {}, "timestamp": int(t.timestamp()*1000), "project": project}) + "\n")

HERE = str(P.cwd())
git("init", "-qb", "main"); git("config", "user.name", "Sam"); git("config", "user.email", "sam@example.com")

write("README.md", "# slugkit\n\nTurns titles into URL slugs. Two small functions, about one change a week.\n")
write("slugkit.py", 'import re\n\ndef slug(t):\n    return re.sub(r"[^a-z0-9]+", "-", t.lower()).strip("-")\n')
write("test_slugkit.py", 'from slugkit import slug\n\ndef test_basic():\n    assert slug("Hello, World") == "hello-world"\n')
write("CLAUDE.md", "Before finishing any change, use the `verify` skill. Decisions are in `docs/decisions.md`.\n")
write(".claude/skills/verify/SKILL.md", "---\nname: verify\ndescription: Check a change to slugkit from start to finish\n---\n\n1. Run `python3 -m pytest -q` (2 seconds).\n2. Run `python3 -c 'from slugkit import slug; print(slug(\"A b\"))'` and read the result.\n3. Say what you ran and what it printed.\n")
write(".github/workflows/ci.yml", "name: ci\non: [push]\njobs:\n  test:\n    runs-on: ubuntu-latest\n    steps:\n      - uses: actions/checkout@v4\n      - run: pip install pytest && pytest -q\n")
write("docs/decisions.md", "# Decisions\n\n- Pre-commit hooks: tried for a month, removed. CI takes 20 seconds and catches the same things.\n- Releases stay manual. There are about three a year, and choosing the wording is the point.\n")
commit("First version", 200)
write("test_slugkit.py", P("test_slugkit.py").read_text() + "\nimport random\n\ndef test_random():\n    assert slug('x' * random.randint(1, 9))\n")
commit("Add random test", 120)
for i, d in enumerate((118, 116, 113)): git("commit", "-q", "--allow-empty", "-m", "Re-run CI, flaky random test", GIT_AUTHOR_DATE=(NOW-D.timedelta(days=d)).isoformat(), GIT_COMMITTER_DATE=(NOW-D.timedelta(days=d)).isoformat())
write("test_slugkit.py", P("test_slugkit.py").read_text().replace("random.randint(1, 9)", "5").replace("\nimport random\n", ""))
commit("Fix the flaky test for good: no randomness", 112)
for i in range(14):
    s = P("test_slugkit.py").read_text() + f"\ndef test_case_{i}():\n    assert slug('Case {i}!') == 'case-{i}'\n"
    write("test_slugkit.py", s); commit(f"Cover titles like 'Case {i}!'", 7 * (14 - i))
history([(7 * (14 - i), 0, HERE, f"add a test for titles like 'Case {i}!' and check it") for i in range(14)])
PY
