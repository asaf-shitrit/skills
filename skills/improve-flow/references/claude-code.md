# Flows run with Claude Code

## Where the evidence is
If `CLAUDE_CONFIG_DIR` is set, look there as well as in `~/.claude/`.

- **Instructions:** `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, and in `.claude/`: `rules/`, `skills/`, `commands/`, `agents/`, `settings.json` and `settings.local.json`. The same names under `~/.claude/` apply to every project. Connected tools are in `.mcp.json` and `~/.claude.json`; the second can hold secrets, so read only the server names.
- **Past prompts:** `~/.claude/history.jsonl` has one line per prompt, with its project path. Filter by project first. Count nudges ("continue", "status?", the same request again) apart from approvals ("yes", "go ahead"): only the first kind is steering. A deleted or moved checkout leaves its history under the old path.
- **Checks:** the project's own CI and test setup. On GitHub, `gh run list` and `gh run view <id>` for CI times and failures; `gh pr list --state all` for how long work stays open and what gets abandoned.
- **Leftovers:** `git worktree list`, stale branches, old drafts.

Full transcripts are in `~/.claude/projects/`, one folder per path. List the folders to find the right one. They're large, and seldom needed. In them, `"type":"user"` also covers tool results and automatic messages, so counting those lines overstates how often the user stepped in. Leave out sessions that were tests or audits.

## What could help
- **Verification skill** (`.claude/skills/verify/SKILL.md`): which checks to run for which change, and how to see the result as a user would. Useful when checks exist but sessions choose badly or skip them.
- **Finish line in the prompt, or `/goal`:** for work the user keeps nudging along.
- **Auto mode and `/permissions`:** when approvals are what the user waits on. Check that the settings mention this project, not only old ones. User-level settings cover every project, so entries for others may still be needed.
- **Cloud sessions:** for long or parallel work that doesn't need this machine.
- **`/schedule`:** regular upkeep such as flaky tests, dead code or a weekly summary. It runs in the cloud with nobody there to answer, so the task has to be safe to do alone. `/loop` is for repeating something within a session.
- **`/code-review`:** a routine second look. Keep heavier review for risky changes.
- **Hooks:** something that must happen every time. Instructions are followed with judgment; a hook runs each time its event happens, unless hooks are turned off.
- **Connected tools:** when the user copies information in by hand.

Features change. Before you suggest one, check the official docs. `claude --help` lists command-line options only, so a slash command missing there may still exist.
