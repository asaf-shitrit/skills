---
name: retro
description: Look back over one Claude Code session, find what made it harder than it should have been, and suggest up to three changes to the setup so it doesn't happen again. Builds the one the user picks.
argument-hint: "[a session, or nothing for this one]"
disable-model-invocation: true
---

# Learn from a session

Session: $ARGUMENTS (if empty, this one)

Find what in the setup let the session go wrong, and change that. The setup is everything Claude works with: checks, docs, `CLAUDE.md`, skills, tools, access. The code from the session isn't the subject. If you notice a bug in it, give it one line at the end.

Steps 1 to 3 only look, and end with a question. If the user already said which change to build, start at step 4.

## 1. Read what happened

Work from the record, not from your impression of it. By the end of a long session the middle is easy to forget, and what fills the gap is generic advice.

For this session, use the conversation. If part of it was summarized, or the user means another session, read the log:

```bash
python3 "${CLAUDE_SKILL_DIR}/scripts/digest.py" --list          # recent sessions in this folder
python3 "${CLAUDE_SKILL_DIR}/scripts/digest.py" <session id>    # one session, shortened
```

This session's id is `${CLAUDE_SESSION_ID}`; it's in the list too, so "the last session" means the one before it. Add `--errors` for failures and user messages only, which is a good start on a long one.

Logs are private and can hold passwords. Read only the session asked about, don't copy it to a file or send it anywhere, and describe what the user said instead of quoting it. If you come across a password or key, say that it's there without repeating it.

## 2. List the moments

Note each point where the session lost time or went wrong, and what it cost: calls, minutes, a redo, or a correction from the user. Typical ones:

- the user corrected something, or asked twice
- a mistake got through and was found late
- finding a file or fact took many tries
- the same command failed several times
- something was reported as done and wasn't
- Claude needed information it couldn't reach, and guessed or asked the user to paste it

Then ask of each one: would it happen again in a new session? A network failure or a changed mind is not a setup problem. If you can't tell from one session, say so.

## 3. Suggest, then stop

For each moment that would come back, look at what the project already has before proposing anything: its check command, CI, hooks, docs and `CLAUDE.md`. Often the right check exists and nothing runs it. Then connecting it is the fix.

| What happened | First thing to try |
|---|---|
| A mistake with a fixed pattern: a banned call, a wrong import, a file in the wrong place | A check that fails: lint rule, test, type, CI step |
| A mistake that takes judgment to see | A line in the standards that reviews are done against |
| A long search | A pointer in a file Claude already reads |
| A rule was written down and ignored | Find out why: too vague, contradicted, buried. If it must always hold, a check or hook |
| A check or rule got in the way of good work | Loosen or remove it |
| Missing information | Access to it: a log written to a file, a read-only connection |
| A noisy or slow command | A quieter flag, or a small script |

Prefer a check to a sentence, because a check can fail and a sentence can be skipped. A new line in `CLAUDE.md` is the last choice: every later session pays for it. Removing something counts as an improvement too.

Suggest at most three, the most costly first. Leave out anything you can't tie to a moment in this session, however sensible it sounds. If the session went well, say that in a line or two and stop.

```markdown
**Session:** <what it was for, and how it went, one line>

### 1. <the change, as an action>
- **Moment:** <what happened, and what it cost>
- **Why it would happen again:** <the gap in the setup, with the file>
- **Change:** <what goes where, small enough to picture>
- **Test:** <the mistake to repeat, to see it caught>

**Left out:** <moments that were one-offs, or not worth a permanent fix>
**Also noticed:** <a bug or an exposed secret, one line each; skip if none>

<one question: which one should I build?>
```

Keep it under about 300 words, and change nothing yet. A check that blocks good work can cost more than the mistake it was meant to stop, so the user decides what becomes permanent.

## 4. Build the one they picked

Build only that, following the project's conventions. Ask before anything that reaches further than the project's files, such as pushing or changing settings and hooks.

Then prove it, in a scratch copy: repeat the mistake from the session and see it caught, and run the check on the code as it is now to see good work pass. For a pointer or an instruction, give a fresh session or subagent the same task without mentioning the problem.

Report what changed, what the test showed, and what you didn't test.

If the same kind of moment keeps coming back across sessions, the problem is bigger than one retro. Look at how the whole project is run instead.

---

*Adapted from the [`retro`](https://github.com/mattpocock/skills/blob/main/skills/engineering/retro/SKILL.md) skill by Matt Pocock ([AI Hero](https://www.aihero.dev/)), MIT licensed. Unofficial: not affiliated with or endorsed by him.*
