---
name: claude-md
description: Write, trim or fix a CLAUDE.md or AGENTS.md, and decide where a piece of project knowledge belongs. Use when creating or shortening one of these files, after running /init, when Claude repeats a mistake or ignores a written convention, or when choosing between CLAUDE.md, a path-scoped rule, a skill, a hook and the prompt.
---

# Write down what Claude needs to know

`CLAUDE.md` is read at the start of every session, so each line costs attention in all of them. Keep what changes how Claude works here, and move or delete the rest.

## Where it belongs

| What it is | Where |
|---|---|
| Needed in most sessions in this repo: commands, conventions, layout, traps | `CLAUDE.md` |
| Only matters for some files | A rule in `.claude/rules/` with `paths` |
| A procedure, or a standard shared by several repos | A skill |
| Must hold every time | A hook or permission rule, plus a line saying why |
| Only for this task | The prompt |
| Personal, not for the team | `CLAUDE.local.md`, kept out of git, or `~/.claude/CLAUDE.md` for all projects |

If the repo has an `AGENTS.md`, Claude Code reads it only when there is no `CLAUDE.md` or `CLAUDE.local.md` in that folder or above it, unless a setting says otherwise. To use both, put `@AGENTS.md` in `CLAUDE.md`. Don't keep two copies.

## Writing it

Work from evidence, not from a template. Read the scripts, CI and existing docs, look for corrections that keep coming back, and ask the user about anything you can't find out. Then include:

- **Commands** to build, test and check, with anything they need first. Run the safe ones to confirm they work.
- **Conventions** that a competent newcomer would get wrong.
- **Layout**, where the folder names don't explain it.
- **Traps:** what breaks, costs money or can't be undone.

Be specific enough to check. "Store money as integer cents" works; "write clean code" doesn't. Give the reason when it isn't obvious, since that helps with cases the rule didn't foresee.

```markdown
# orders-service

## Commands
- Test: `bun test`. End-to-end: `bun test:e2e`, after `docker compose up -d`
- Before you finish: `bun run check` (types and lint, same as CI)

## Conventions
- Money is integer cents. Floats caused a rounding bug in refunds.
- Times are UTC until they're displayed.

## Layout
- `domain/` has no imports from `routes/` or `db/`
- `db/gen/` is generated. Change the schema and run `bun run gen`

## Traps
- `webhooks/stripe.ts` must be safe to run twice: Stripe retries.
- The seed script wipes the database in `DATABASE_URL`. Check it first.
```

## Trimming it

Aim well under 200 lines, which is the documented limit to target. Longer files are followed less reliably. Splitting one into `@` imports doesn't help, because those load too.

For each line, ask what would go wrong without it. Cut:

- what Claude can see from the code or already knows about the language
- what a linter or formatter enforces
- history, and rules for problems that no longer exist
- anything that contradicts another line

Before you delete a rule you don't understand, ask: it may be there because of something that went wrong. Show the user what you removed and why.

## Keeping it useful

- **The same mistake twice** earns a line. Once may be chance.
- **A line that gets ignored** needs a different fix, not capital letters. Check that the file loads (`/context all`), that nothing contradicts it, and that it's specific. If it must always hold, use a hook.
- **When a change makes a line wrong**, fix the line in the same change.

To see whether an edit helped, give the same task to a fresh session with and without it.

---

*Adapted from the practices in Anthropic's [The AI-Native SDLC playbook](https://claude.com/blog/the-ai-native-sdlc-playbook) (Louis Claxton, August 2026). Unofficial: not affiliated with or endorsed by Anthropic. The wording and examples here are original.*
