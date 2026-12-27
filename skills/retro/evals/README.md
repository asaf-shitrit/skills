# Tests

Three cases. `setup.sh` builds a small project, plus a made-up log of one past session in it. They need `bash`, `git`, `make` and `python3`.

| Case | What it checks |
|---|---|
| `finds-the-unwired-check` | Finds that a check for the repeated mistake exists but nothing runs it, and leaves a one-off network error out |
| `smooth-session` | Says the session went well and suggests nothing |
| `builds-the-pick` | Connects the check, then repeats the mistake in a copy to see it caught |

Run them from the skill's folder:

    claude plugin eval . --ablation none --scaffold --no-publish --model sonnet --judge-model sonnet --allow-tools Write Edit Bash

These are real, billed runs. Three runs per case cost about $7 at list price, most of it for grading `builds-the-pick`.
