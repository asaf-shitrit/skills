# Skills

The skills I use with [Claude Code](https://code.claude.com/docs/en/skills). More will be added over time.

| Skill | What it does |
|---|---|
| [`improve-flow`](skills/improve-flow/SKILL.md) | Finds what costs a project or routine the most, suggests up to three changes, builds the one you pick and tests it |
| [`retro`](skills/retro/SKILL.md) | Looks back over one session, suggests up to three changes to the setup so the same trouble doesn't return, and builds the one you pick |
| [`feedback-loop`](skills/feedback-loop/SKILL.md) | Has Claude check its own work: a failing test before each bug fix, and no weakening tests to get a pass |
| [`write-hooks`](skills/write-hooks/SKILL.md) | Turns a rule that must always hold into a permission rule or hook, and proves it blocks |
| [`claude-md`](skills/claude-md/SKILL.md) | Writes or trims a `CLAUDE.md`, and decides what belongs there and what doesn't |
| [`agent-evals`](skills/agent-evals/SKILL.md) | Tests whether a change to a skill, `CLAUDE.md` or model made Claude better or worse |

`improve-flow` and `retro` only run when you call them. The other four can also load on their own when they fit what you're doing.

## Install

In Claude Code:

```
/plugin marketplace add asaf-shitrit/skills
/plugin install asaf-skills@asaf-shitrit-skills
```

Skills installed this way start with the plugin's name, for example `/asaf-skills:improve-flow`.

To get updates later, in a terminal:

```bash
claude plugin marketplace update asaf-shitrit-skills
claude plugin update asaf-skills@asaf-shitrit-skills
```

If you want one skill with the short name `/improve-flow`, copy its folder instead:

```bash
git clone https://github.com/asaf-shitrit/skills
mkdir -p ~/.claude/skills
cp -r skills/skills/improve-flow ~/.claude/skills/
```

## improve-flow

Point it at a project, or describe a routine in plain words:

```
/asaf-skills:improve-flow ~/projects/my-app
/asaf-skills:improve-flow my newsletter, from draft to published
```

1. It looks at what actually happened: files, git history, CI runs and your past Claude Code prompts for that project.
2. It names the main cost and suggests up to three changes, each with evidence and a way to test it. Then it stops and asks which one to build.
3. It builds the one you pick, tests it, and tells you what is still unproven.

It only runs when you call it. It asks before anything that is hard to undo, such as pushing, deploying or changing settings.

**Privacy:** past prompts can hold private things. The skill tells Claude to read only the prompts of the project you asked about, and not to quote them or copy them to a file. These are instructions to a model, not a technical lock. What Claude reads is sent to your model provider, like anything else in a session.

### Does it help?

Six test cases were run three times each, with and without the skill. A separate model graded the replies without knowing which was which.

| | Checks passed |
|---|---|
| Claude without the skill | 69 of 96 |
| Claude with the skill | 93 of 96 |

The skill was improved after that. The current version passed 105 of 108 on a slightly changed set of checks, without a new comparison run.

- It helps most when the cost is not visible in the files, such as having to keep telling Claude to continue.
- It adds nothing when you already know what you want built. Just ask Claude for it.
- The sample projects are small and made for the tests, so expect less tidy results on real ones.

The tests are in [`skills/improve-flow/evals`](skills/improve-flow/evals), with instructions to run them yourself.

Many of the ideas are adapted from Boris Cherny's public notes on how he uses Claude Code.

## retro

Run it at the end of a session that was harder than it should have been, or point it at an earlier one:

```
/asaf-skills:retro
/asaf-skills:retro the last session in this project
```

It changes the setup, not the code: checks, docs, `CLAUDE.md`, tools. Every suggestion has to come from a moment in that session. It looks for a check you already have before proposing a new one, and prefers a check that fails to another line in `CLAUDE.md`. If the session went well, it says so and stops. Use `improve-flow` when you want to look at a whole project instead.

It reads the session log with a small Python script that only reads. The privacy note above applies here too.

**Does it help?** A little, on what I tested: three small cases on Sonnet, three runs each.

- With the skill, all runs passed. It connected an existing check that nothing ran, left a smooth session alone, and proved the change it built by repeating the mistake.
- Claude without the skill, asked for a retro in plain words, found the same main fix every time and also left the smooth session alone. Its replies were longer, with four to six suggestions, and some were about one-offs.
- Not tested: long real sessions, a retro on the session you're in, and the build step without the skill.

The tests are in [`skills/retro/evals`](skills/retro/evals).

## The other four

`feedback-loop`, `write-hooks`, `claude-md` and `agent-evals` come from my earlier pack, `ai-native-sdlc-skills`. I shortened them, made each one work on its own and corrected them against the current Claude Code docs.

What was tested, on Sonnet:

| Skill | Tested | Not tested |
|---|---|---|
| `feedback-loop` | Two sample tasks, three runs each. Claude saw a test fail before fixing the bug in 3 of 3 runs, against 0 of 3 without the skill. It said a wrong test was wrong and left it alone in 3 of 3, where Claude without the skill changed it every time. | Larger projects, UI work, setting up a repo |
| `write-hooks` | The example hook blocked an edit in a real session, and stopped edits when its script was missing. | Whether Claude writes better hooks with the skill |
| `claude-md` | It loads when it should. | Whether the files it writes are better |
| `agent-evals` | It loads when it should, and its example script runs. | Whether it leads to better decisions |

The [`feedback-loop` tests](skills/feedback-loop/evals) are in the repo.

## Credit

`retro` is adapted from the [`retro`](https://github.com/mattpocock/skills/blob/main/skills/engineering/retro/SKILL.md) skill by Matt Pocock of [AI Hero](https://www.aihero.dev/), MIT licensed.

`feedback-loop`, `write-hooks`, `claude-md` and `agent-evals` are adapted from Anthropic's [The AI-Native SDLC playbook](https://claude.com/blog/the-ai-native-sdlc-playbook) by Louis Claxton. All five are unofficial, and not affiliated with or endorsed by their sources. See [NOTICE](NOTICE.md).

## Problems and ideas

[Open an issue](https://github.com/asaf-shitrit/skills/issues). For a wrong result, say what you asked for and what you got, and leave out anything private.

## License

[MIT](LICENSE). It covers the wording and examples in this repo, not the methods described in the playbook.
