---
name: write-hooks
description: Turn a rule for Claude Code into something enforced, with a permission rule or a hook. Use when a rule must hold every time, when Claude keeps ignoring a written convention, when protecting files or commands, when an action needs a person's approval, or when writing, reviewing or debugging a hook in settings.json. Covers choosing between the two, blocking correctly, and testing that the guard really stops something.
---

# Make a rule hold

Written instructions make a mistake less likely. A permission rule or hook acts each time, whether or not Claude remembers the instruction. Keep both: the guard enforces, the instruction explains.

Check the [hooks reference](https://code.claude.com/docs/en/hooks) before you rely on a detail. It changes often.

## Pick the smallest thing that works

| The rule | Use |
|---|---|
| A fixed path or command is off limits, or always needs a yes | A permission rule, with no script |
| It depends on something you have to look up or work out | A `PreToolUse` hook |
| Something should happen after each edit, such as formatting | A `PostToolUse` hook |
| It's a preference, or needs judgment | A line in `CLAUDE.md` |

Permission rules go in `.claude/settings.json`:

```json
{
  "permissions": {
    "deny": ["Edit(/db/generated/**)"],
    "ask": ["Bash(terraform apply *)"]
  }
}
```

`Edit(...)` covers all the file-editing tools. Deny is checked first, then ask, then allow.

## A hook that blocks

This rule needs a script: migrations already in git can't be edited, new ones can. The full script is in [`scripts/guard-migrations.sh`](scripts/guard-migrations.sh). Copy it to `.claude/hooks/`, make it executable, and add this:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "\"${CLAUDE_PROJECT_DIR}\"/.claude/hooks/guard-migrations.sh",
            "onFailure": "block"
          }
        ]
      }
    ]
  }
}
```

What decides whether it blocks:

- **Exit 2 blocks**, and stderr goes to Claude as the reason. **Exit 1 doesn't:** it counts as a broken hook and the action goes ahead.
- **`"onFailure": "block"`** covers a script that is missing, crashes or times out. Without it those let everything through. It needs Claude Code 2.1.295 or later.
- **Exit 0 with no output** means no opinion, so the normal permissions apply.
- If the script can't read its input, exit 2.

## A hook that asks

To hold an action for a person, exit 0 and print:

```json
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "ask",
    "permissionDecisionReason": "This deploys to production."
  }
}
```

In a `claude -p` run with nobody to answer, the action is denied. That is usually what you want in CI, but plan for it.

Don't accept approval through something Claude can write itself, such as a flag in the command. An environment variable set inside the command doesn't reach the hook either, because the hook runs before it, as a separate process.

Ask rarely. A prompt people see all day gets approved without reading, so keep it for releases, deleting data and changes to live systems.

## Say how to proceed

The message is the only thing Claude sees, so give the reason and the allowed way forward. "Blocked" alone leads to a retry or a workaround.

> Blocked: 0007_orders.sql is already committed, and may have run elsewhere. Add a new migration that makes the change instead.

## Know what it doesn't cover

- A guard on `Edit|Write` doesn't see a shell command that changes the same file. Permission rules catch some of these, such as `sed` and redirects, but not a Python script that opens the file.
- Matching command text is easy to miss: the same program can run from a script, another path or `sh -c`.
- Anyone who can edit the project's settings can remove its hooks.

So put the real limit where the damage would happen: branch protection, a read-only credential, a deploy approval in CI. Tell the user what's still open.

## Prove it works

1. **Run the script directly** with sample input that should be blocked, input that should pass, and broken input. Check the exit codes.

   ```bash
   echo '{"tool_input":{"file_path":"/path/to/migrations/0001_init.sql"}}' | .claude/hooks/guard-migrations.sh; echo "exit $?"
   ```

2. **Try it in a real session** on a scratch copy: ask Claude to do the forbidden thing, then check that the file didn't change. This catches a wrong path or matcher, which step 1 can't.
3. **Do ordinary work** and check that nothing else gets blocked. Hooks run on every match, so keep them fast.

`/hooks` lists what's loaded. A `hook failed` notice means the hook broke and, without `onFailure`, stopped nothing.

---

*Adapted from the practices in Anthropic's [The AI-Native SDLC playbook](https://claude.com/blog/the-ai-native-sdlc-playbook) (Louis Claxton, August 2026). Unofficial: not affiliated with or endorsed by Anthropic. The wording and examples here are original.*
