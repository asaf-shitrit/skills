---
name: agent-evals
description: Test whether a change to what steers Claude made it better or worse. Use after editing a skill, plugin, CLAUDE.md, hook, subagent or prompt, before switching models, when asked to set up evals or measure agent quality, or after an agent mistake that must not come back. Covers picking tasks, comparing with and without the change, and reading results honestly.
---

# Test the instructions, not just the code

Edits to a skill or `CLAUDE.md` change behaviour in ways you can't see by reading them. Run the same tasks with and without the change, and compare.

These are real, billed runs. Before a large batch, tell the user roughly how many runs it is and set a cost cap.

## 1. Pick the tasks

- **Take them from real work**, with the result that was accepted. Invented tasks tend to be easier, because you know the answer while writing them.
- **Start with three to five.** Add more when they've shown they can catch something.
- **Turn each serious mistake into a task**, so it can't come back unnoticed.
- **Include one where the change should do nothing**, such as a request a skill shouldn't respond to.

Write the prompt the way the user would type it. Don't hint at what's being tested.

## 2. Decide what passing means

Before you run anything, write checks someone else could apply: a test passes, a file is unchanged, the reply gives the right count. Use a command where you can. For the rest, use a separate model with a specific question, and don't tell it which version it's reading.

Check the checks: a correct result should pass and a wrong one should fail.

## 3. Run both versions

Run each task at least three times per version, because the same prompt can pass once and fail the next time. Keep the model and everything else the same.

**A skill or plugin:** use Claude Code's own command. It runs each case in isolation and, by default, without the plugin too.

```bash
claude plugin eval init --bare my-case   # creates a blank case to fill in
claude plugin eval . --runs 3 --max-cost-usd 10 --no-publish
```

Check first that the skill loads at all when the prompt doesn't name it. If it doesn't, the comparison says nothing about its content, and the description is what needs work. A `tool_used` check on `Skill` shows this.

Leave out `--no-publish` only if the report may go to the user's claude.ai account. See the [eval docs](https://code.claude.com/docs/en/plugin-evals) for checks and options.

**A project's `CLAUDE.md`, rules, settings or hooks:** that command doesn't load them, so run plain sessions on scratch copies. With one copy of the project per version:

```bash
# usage: try.sh <project copy> <file with the prompt> <check command>
[ -d "$1" ] && [ -f "$2" ] && [ -n "$3" ] || { echo "see usage"; exit 1; }
for i in 1 2 3; do
  dir=$(mktemp -d)
  cp -R "$1/." "$dir"
  (cd "$dir" && claude -p "$(cat "$2")" --model sonnet --setting-sources project \
    --permission-mode acceptEdits --max-budget-usd 1 --output-format json) > "$dir.json"
  (cd "$dir" && bash -c "$3") >/dev/null 2>&1 && echo "run $i pass" || echo "run $i FAIL"
done
```

Pass both files as absolute paths. `--setting-sources project` keeps personal settings out of the comparison. If the task needs commands, allow just those with `--allowedTools`. Only do this with projects you trust, because `-p` runs a project's hooks without asking.

## 4. Read the result

- **Compare the two versions**, not the score alone. If both pass everything, the change hasn't shown that it helps: try a harder task, or drop the change.
- **Read the transcripts of failures** before you act. The check is sometimes what's wrong.
- **Be careful with small differences.** Three out of three against two out of three may be chance. Run more before you call it an improvement.
- **Look at cost and time too.** A small gain may not be worth slower runs.

Report the number of runs, both scores, the cost, and what you didn't test.

## Keeping a suite

Run it when the instructions or the model change. In CI, trigger it only on changes to those files, and set a cost cap.

A suite that never fails may have stopped measuring anything. Now and then, remove a line it should depend on and confirm that something fails. Replace tasks that every version passes.

---

*Adapted from the practices in Anthropic's [The AI-Native SDLC playbook](https://claude.com/blog/the-ai-native-sdlc-playbook) (Louis Claxton, August 2026). Unofficial: not affiliated with or endorsed by Anthropic. The wording and examples here are original.*
