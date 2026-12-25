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

write("README.md", "# Prompt experiments\n\nEdit `prompt.txt`, then run `python3 run.py \"what I changed\"`. Each run takes about three hours on the shared GPU, usually overnight. Results go to `runs.csv`. The best one goes in the monthly report.\n")
write("run.py", "import csv, datetime, sys\nfrom model import evaluate\n\nscore = evaluate(open('prompt.txt').read())\nwith open('runs.csv', 'a') as f:\n    csv.writer(f).writerow([datetime.date.today(), 3.0, score, sys.argv[1]])\n")
write("model.py", "import hashlib\n\ndef evaluate(prompt):\n    # stands in for the three-hour GPU job\n    return round(0.6 + int(hashlib.sha256(prompt.encode()).hexdigest(), 16) % 200 / 1000, 3)\n")
write("IDEAS.md", "- buy a faster GPU\n- try a nicer dashboard\n")
notes = ["shorter intro", "two examples", "three examples", "stricter format", "new wording"]
redo = {6, 11, 15, 19, 24, 28, 31, 35, 38}
out = ["date,hours,score,note"]
for i in range(1, 41):
    d = (NOW - D.timedelta(days=2 * (41 - i))).date()
    note = f"rerun of {i-3}: can't tell which prompt that was" if i in redo else notes[i % 5]
    out.append(f"{d},3.0,{0.6 + (i * 37 % 100) / 500:.3f},{note}")
write("prompt.txt", "Answer the question in one sentence.\n")
write("runs.csv", "\n".join(out[:2]) + "\n"); commit("Start experiments", 80)
write("runs.csv", "\n".join(out) + "\n"); commit("Runs so far", 1)
PY
