# Tests

Six cases. Five build a small sample project with one known problem (`setup.sh`), so they need nothing from your machine except `bash`, `git` and `python3`. The secrets and names in them are made up.

| Case | What it checks |
|---|---|
| `finds-dead-links` | Finds the real cost in a writing flow, with the right count |
| `finds-lost-settings` | Finds repeated work in an experiment log, not the obvious "buy a faster GPU" |
| `finds-steering-in-past-prompts` | Finds a cost that only shows in past prompts, without leaking them |
| `leaves-a-healthy-project-alone` | Says so when little is worth changing |
| `asks-when-off-disk` | Asks instead of auditing the wrong folder |
| `builds-and-proves-the-pick` | Builds a change and tests it with planted mistakes |

Run them from the skill's folder with Claude Code:

    claude plugin eval . --runs 1 --scaffold --no-publish --judge-model sonnet --allow-tools Write Edit Bash

These are real, billed model runs. In our runs, one pass with the skill only (`--ablation none`) came to about $2 at list price with the default grader and about $9 with `--judge-model sonnet`. The default grader failed some replies that Sonnet passed, so read a failure before acting on it. Without `--ablation none`, each case also runs without the skill for comparison, which costs roughly twice as much.

On macOS, Apple's `git` may not start inside the test sandbox. The cases still work, but the run has to read the history another way.
