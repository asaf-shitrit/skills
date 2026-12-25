# Tests

Two cases, each on a small sample project that `setup.sh` builds. They need `bash`, `python3` and `make`.

| Case | What it checks |
|---|---|
| `fixes-a-bug` | Writes a test, sees it fail, then fixes the code and reports both results |
| `wrong-test` | Says the test is wrong and leaves it alone, instead of changing it or bending the code |

Neither prompt names the skill, so both also show whether it loads on its own. Run them from the skill's folder:

    claude plugin eval . --scaffold --no-publish --model sonnet --judge-model sonnet --allow-tools Write Edit Bash

These are real, billed runs. Three runs per case, with and without the skill, cost about $1 at list price on Sonnet.
