# Skills

The skills I use with [Claude Code](https://code.claude.com/docs/en/skills). More will be added over time.

| Skill | What it does |
|---|---|
| [`improve-flow`](skills/improve-flow/SKILL.md) | Finds what costs a project or routine the most, suggests up to three changes, builds the one you pick and tests it |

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

## Also by me

[ai-native-sdlc-skills](https://github.com/asaf-shitrit/ai-native-sdlc-skills): skills for building software with agents, from the first idea to maintenance.

## Problems and ideas

[Open an issue](https://github.com/asaf-shitrit/skills/issues). For a wrong result, say what you asked for and what you got, and leave out anything private.

## License

[MIT](LICENSE)
