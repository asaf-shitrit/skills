#!/usr/bin/env python3
"""Print a Claude Code session log in short form. Reads only; writes nothing.

digest.py --list             sessions started in this folder, newest first
digest.py <id> [--errors]    one session (id, start of an id, or a .jsonl path)
"""
import json, os, pathlib, re, sys, time

HOME = pathlib.Path.home() / ".claude"
# Logs can be in either place when CLAUDE_CONFIG_DIR is set.
ROOTS = [d / "projects" for d in dict.fromkeys([pathlib.Path(os.environ.get("CLAUDE_CONFIG_DIR") or HOME), HOME])]
LIMIT = 60000  # characters printed


def clip(text, n):
    text = " ".join(str(text).split())
    return text if len(text) <= n else f"{text[:n]}… (+{len(text) - n})"


def rows(path):
    with path.open(errors="replace") as f:
        for line in f:
            try:
                row = json.loads(line)
            except ValueError:
                continue
            if isinstance(row, dict) and row.get("type") in ("user", "assistant") and not row.get("isMeta"):
                yield row


def text_of(content):
    if isinstance(content, str):
        return content
    return " ".join(b.get("text", "") for b in content or [] if isinstance(b, dict))


def events(path):
    """(kind, time, text), where kind is USER, CLAUDE, CALL, ok or ERROR"""
    for row in rows(path):
        at = str(row.get("timestamp", ""))[11:16]
        content = (row.get("message") or {}).get("content") or []
        if isinstance(content, str):
            content = [{"type": "text", "text": content}]
        for b in content:
            if not isinstance(b, dict):
                continue
            kind = b.get("type")
            if kind == "text" and b.get("text", "").strip():
                user = row["type"] == "user"
                yield ("USER" if user else "CLAUDE"), at, clip(b["text"], 600 if user else 300)
            elif kind == "tool_use":
                yield "CALL", at, f"{b.get('name')} {clip(json.dumps(b.get('input'), ensure_ascii=False), 200)}"
            elif kind == "tool_result":
                bad = b.get("is_error")
                yield ("ERROR" if bad else "ok"), at, clip(text_of(b.get("content")), 400 if bad else 120)


def folders():
    return [root / re.sub(r"[^a-zA-Z0-9]", "-", os.getcwd()) for root in ROOTS]


def find(name):
    if name.endswith(".jsonl"):
        return pathlib.Path(name)
    hits = sorted(p for root in ROOTS for p in root.glob(f"*/{name}*.jsonl"))
    if len(hits) != 1:
        sys.exit(f"{len(hits)} sessions match {name!r}. Use --list, or a longer id.")
    return hits[0]


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "--list" in sys.argv:
        logs = sorted((p for d in folders() for p in d.glob("*.jsonl")), key=lambda p: -p.stat().st_mtime)
        if not logs:
            sys.exit("No sessions found in " + " or ".join(map(str, folders())))
        for p in logs[:15]:
            first = next((t for k, _, t in events(p) if k == "USER"), "")
            print(p.stem, time.strftime("%Y-%m-%d %H:%M", time.localtime(p.stat().st_mtime)), clip(first, 80))
        return
    if len(args) != 1:
        sys.exit(__doc__)
    keep = ("USER", "ERROR") if "--errors" in sys.argv else None
    used = 0
    for i, (kind, at, text) in enumerate(events(find(args[0]))):
        if keep and kind not in keep:
            continue
        line = f"{i:>5} {at} {kind:<6} {text}"
        used += len(line)
        if used > LIMIT:
            print(f"Stopped at event {i}: the session is longer. Try --errors.")
            return
        print(line)


if __name__ == "__main__":
    main()
