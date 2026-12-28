# Tests

Two cases, each on a small sample project that `setup.sh` builds. They need `bash`, `git`, `make` and `python3`.

| Case | What it checks |
|---|---|
| `stale-docs` | Fixes wrong commands, links and defaults, adds a missing setting, leaves history alone, and reports a promise the code breaks instead of rewriting it |
| `bloated-claude-md` | Cuts a long `CLAUDE.md` to what matters, without losing the real rules |

Neither prompt names the skill, so both also show whether it loads on its own. Run them from the skill's folder:

    claude plugin eval . --scaffold --no-publish --model sonnet --judge-model sonnet --allow-tools Write Edit Bash

These are real, billed runs.
