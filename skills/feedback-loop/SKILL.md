---
name: feedback-loop
description: Load before fixing a bug or a failing test, even a small one. Sets the order (a failing test first, then the fix), what to do when the test itself is wrong, and what evidence to report. Also use when setting up a repo so agents can check their own work, when work gets reported as done without evidence, or when building UI to match a design.
---

# Let the work check itself

If Claude can't tell whether its change works, a person has to check all of it. Give each task a check that Claude can run, read and act on, then finish only when it passes.

## For any task

1. **Name the finish line first**, as something you can run or look at: "the three cases in `persistence.test.ts` pass", "the endpoint returns 409 for a duplicate", "the page matches the design at 375px". "Make it work" has no end, so you'd be guessing at done.
2. **Find the project's own check** in its docs, scripts or CI, and run it before changing anything. Failures that were there already aren't yours, but the user should hear about them.
3. **Work, run the check, read the output, repeat.**
4. **Report the evidence:** the command, its result, and anything you didn't check. If a check couldn't run, say that instead of implying it passed.

## For a bug

The order matters, because a test written after the fix tends to describe the fix.

1. Reproduce the bug as a test.
2. Run it. Check that it fails, and for the reason you expect. A test that fails because of a typo or a missing import proves nothing.
3. Fix the code without touching that test.
4. Run it again, then the rest of the suite.

Report both results: how the test failed before, and that it passes now. If the bug can't be reproduced in a test, say why and what you checked instead.

## For UI

Look at the result, since passing tests don't show a broken layout. Take a screenshot, compare it with the design, adjust, and repeat. Check the sizes and themes the user cares about.

## Keep the check honest

"Make the tests pass" has a wrong answer: weaken the test. While fixing code, don't delete, skip or loosen the test that covers it. If the test itself is wrong, say so and ask before you change it.

For a rule that must hold every time, use a hook or a required review of test changes. Instructions like these make it likely, not certain.

For larger or riskier work, finish with a fresh session or subagent that is told what the change should do and asked to try it, without fixing anything. The session that wrote the code shares its own blind spots.

## Setting up a repo

- **One command** that runs everything needed before a change is done, such as `make check`. It must exit non-zero on failure. Keep it fast enough to run many times, and leave slow suites to a second command or CI.
- **A short section in `CLAUDE.md`**, using the repo's real commands:

```markdown
## Before you say it's done
Run `make check` and show the result. A skipped test counts as not checked.
If something fails, fix the code, not the test.
If the test is wrong, say so and stop.
```

- **Proof that it works:** break something on purpose in a scratch copy and confirm the command fails.

---

*Adapted from the practices in Anthropic's [The AI-Native SDLC playbook](https://claude.com/blog/the-ai-native-sdlc-playbook) (Louis Claxton, August 2026). Unofficial: not affiliated with or endorsed by Anthropic. The wording and examples here are original.*
