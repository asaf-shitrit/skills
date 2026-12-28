---
name: groom-docs
description: Bring a repo's documentation up to date - README, docs folder, setup and contributing guides, CLAUDE.md and AGENTS.md. Checks what the docs say against the code, fixes what's wrong, adds what's missing and cuts what's dead. Use when docs are stale, incomplete, duplicated or scattered, after a change that made them wrong, or when writing, trimming or fixing a CLAUDE.md, including when Claude ignores it or repeats a mistake.
argument-hint: "[a file, a folder, or nothing for the whole repo]"
---

# Groom the docs

Argument: "$ARGUMENTS". That is the scope. If it's empty, take the scope from what the user asked, or else the whole repo.

Leave the docs true, complete enough to work from, and no longer than they need to be. Rewording a page that was already right makes a bigger diff and helps nobody, so spend the effort on what's wrong or missing.

Edit the files directly. The user can read the diff. Don't commit unless they ask.

## 1. Find the docs

List what git tracks, so dependencies and build output stay out: `git ls-files | grep -iE '\.(md|mdx|rst|adoc|txt)$'`. Add example config such as `.env.example`. Skip symlinks to a page you already have. Then sort them, because they don't all get the same treatment:

| Kind | What to do |
|---|---|
| **Living:** README, setup, how-to, reference, architecture, contributing, `CLAUDE.md`, and the project's own docs site | Groom |
| **In the source:** doc comments, help text | Fix a comment that repeats a page you're fixing. Report wrong help text, since changing it changes the program |
| **History:** changelogs, decision records, postmortems, dated notes, migration guides for old versions | Leave the text alone. It was true when it was written |
| **Product:** blog posts, site content, prompts, skills, test fixtures, templates | Leave alone, unless the user means these |
| **Plans and proposals** | Leave alone. Report the ones that look finished or abandoned |
| **Not yours to edit:** generated files, licences, vendored copies | Leave alone. If generated docs are stale, fix the source and run the generator. If you can't run it, report it |

In a large repo you can't check every sentence. Start with a script that compares lists in the docs with lists in the code: links, file paths, commands and flags, settings, package extras, module indexes. Look at each hit before you edit, because simple scripts give false alarms. Then read what a newcomer reads first. Say which pages, or parts of a long page, you didn't reach.

## 2. Check what they say

Read each page against the code, not for how it sounds. Check every:

- command, script, flag and make target: does it exist, and does it do that? Run the safe ones, but only in a repo the user trusts: building or testing runs its code. Don't run anything that deploys, deletes, spends money or touches a live service
- path, link, file name and heading link
- setting, environment variable, port, default and version
- code example: if someone pasted it, would it run and do what the text says? Right names aren't enough
- claim about behaviour: find the code that does it
- "not supported yet", "known bug", "unreleased" and dates: these go stale fastest

**When the docs and the code disagree, the code isn't always right.** Fix the page when something shows the code is meant to be that way: a rename, a comment, a test, a commit. If nothing does, or the page gives a reason or a promise ("we retry three times, the provider requires it"), it may be a bug. Leave both as they are and tell the user.

What the repo can't settle, such as an outside service or an issue's status, goes in the report too.

## 3. Look for what's missing

Follow the docs as someone new would: install, configure, run, test, change something, release. Note each place where you had to read the code to go on. Usual gaps:

- a required setting or service that no page mentions
- a command everyone needs, known only from CI or a script
- a part of the project no page explains
- a trap that has already bitten someone, visible in a fix or a comment

Write only what you can back up from the repo. If the code shows what but not why, ask, or leave the why out. A made-up reason is worse than a gap, because the next reader will believe it. If a gap is too big to fill along the way, such as dozens of missing entries, report its size and offer to do it.

## 4. Fix it

- **Smallest edit that makes it true.** Keep the author's voice, structure and language.
- **One home for each fact.** When two pages say the same thing, keep it in the page people would look in and link from the other. If the project keeps copies on purpose, fix all of them.
- **Add to a page that exists** before you start a new one. Link any new page from somewhere people already read.
- **Cut** what describes things that are gone.
- **Ask before you delete or move a whole file**, or remove a warning or rule you don't understand. It may be there for a reason.
- **Never copy a real value** from a `.env` file, a log or a config into a doc. Use a placeholder. If a doc already holds a real key, tell the user it needs replacing, since removing the line doesn't remove it from git history.

For `CLAUDE.md`, `AGENTS.md` or `.claude/rules/`, read `references/claude-md.md` first. They're loaded into every session, so length costs more there. In a general pass, fix what's wrong and add what's missing, but only suggest a trim. Trim when the user asked about that file.

## 5. Check your own edits

Run the commands you wrote and open the links and paths you added. If the project has a docs build or a Markdown linter, run it. Read the diff once as a newcomer.

Then report, briefly:

- **Fixed:** what was wrong, by file
- **Added:** what was missing
- **For you to decide:** where docs and code disagree, files that look dead, questions only the user can answer
- **Not checked:** commands you didn't run, pages you didn't reach

If the docs were fine, say so and change nothing.

If the same page keeps going stale, a check will hold better than another cleanup: a link checker in CI, or reference pages generated from the code. Suggest it, don't add it.

---

*The `CLAUDE.md` part is adapted from the practices in Anthropic's [The AI-Native SDLC playbook](https://claude.com/blog/the-ai-native-sdlc-playbook) (Louis Claxton, August 2026). Unofficial: not affiliated with or endorsed by Anthropic. The wording and examples here are original.*
