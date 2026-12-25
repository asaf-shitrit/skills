---
name: improve-flow
description: Audit a project or a repeated way of working, find what costs the most, suggest up to three evidence-backed changes, then build the one the user picks and prove it helped. Works for shipping code, writing and publishing, running experiments, handling replies, or any other flow with a start and a finish.
argument-hint: "<project path, or a flow in plain words>"
disable-model-invocation: true
---

# Improve a flow

Target: $ARGUMENTS

Find the one change that would help this flow most, and show that it did. A long list of good practices is the easy output and the least useful one: the user has to sort it, and most of it won't matter to them.

A run has two halves. Steps 1 to 4 only look, and end with a question. Steps 5 to 7 happen after the user has picked something. If they already said exactly what to build, that is the pick: read enough of the project to do it well, and start at step 5.

## 1. Define the flow

Work out, without creating any files:

- where it starts and what "done" means
- each step, and who does it: the user, Claude, a script, or someone else
- how often it runs

A path means that project, even when you're in another folder. With no target given, use the current project's main flow, from idea to finished result. When two readings would lead to different audits, ask; otherwise pick the likelier one and say which.

Some flows leave little on disk, such as answering email or a weekly review. Then ask up to three questions before going on: what the steps are, where past examples live, and what went wrong lately. Make each one a single sentence with one thing to answer, since a question with five parts is five questions. Auditing the current folder instead would answer a question nobody asked.

## 2. Collect evidence

Only look. The user hasn't chosen anything yet, and the audit should describe the flow as it is. Reading files, history and logs is fine. Don't run builds, full test suites, or anything that costs money or touches a live service just to time it: past runs usually have the number.

Look at what happened, not only at what the docs say should happen:

- **What exists:** instructions, docs, scripts, checks, automation, templates.
- **What happened:** past versions, finished and abandoned work, timings, failures, and corrections made soon after something went out.
- **Where the user stepped in:** corrections, repeated requests, "status?" and "continue", work they did by hand.

For a flow run with Claude Code, read the first half of `references/claude-code.md` now. It says where this evidence lives.

Past prompts are private, and may hold passwords or other people's details. Filter to this flow before printing anything, so that other projects' prompts stay unread. Use them for counts and patterns in your own words. Don't quote them, don't copy them to a file, and don't send them anywhere. If you come across a password or key, tell the user it's there and roughly when it was typed, without repeating it. Sending includes other companies' models: if you ask one for a second opinion, a tool that can read this machine can read the prompts too, so give it only text you've checked and no file access.

Measure where you can, and note how you did it, because step 6 repeats the measurement. When something can't be seen from here, say so. A guess that looks like a measurement will send the user after the wrong problem.

## 3. Find the main cost

Sort what you found by the kind of cost:

- **Waiting:** nothing moves until a person, a queue or a slow step is done.
- **Rework:** something is finished, then redone.
- **Steering:** the user has to give the next instruction, or the same one again.
- **Missed errors:** a problem gets past every check and is found late, or by the audience.
- **Manual repetition:** the same steps by hand, every time.

Then read `references/principles.md` for ways to reduce each one, and for Claude Code the second half of `references/claude-code.md`. Start from the cost and look for a remedy. Starting from a remedy finds a use for it whether or not there is a problem.

Before you suggest something, check that it doesn't exist already, perhaps under another name, and look for a reason it was left out. Suggesting what the user already has costs you their trust in the rest.

## 4. Suggest, then stop

Suggest at most three changes, best first. Each one reduces the main cost, or another cost with evidence just as strong. A problem that hasn't come back for weeks belongs under "left out". A bug in the product isn't a flow problem, however real: mention it in one line under "also noticed", and suggest the check that would have caught it only if such bugs keep getting through. One good suggestion is a complete answer, and so is "nothing is worth changing", with what you checked.

Keep the whole reply under about 350 words. The user is choosing, not reviewing your research, so give the one or two facts that carry each suggestion and offer the rest if asked.

Use this format:

```markdown
**Flow:** <start → done, one line>
**Main cost:** <the kind of cost, and the evidence for it>

### 1. <the change, as an action>
- **Evidence:** <what you saw, with the file, count or date, so it can be checked>
- **Gain:** <what gets better, and roughly how much; say when it's an estimate>
- **Effort:** <small, medium or large, and what the user has to do>
- **Test:** <the measure before and after, or the mistake to plant>

**Left out:** <the two or three ideas they'd most likely ask about, with the reason>
**Couldn't check:** <only what could change the choice>
**Also noticed:** <a bug or an exposed secret, one line each; leave this out if there is none>

<one question: which one should I build? Leave it out if you suggested nothing>
```

A suggestion worth making:

> **Check links before publishing.** Evidence: 4 of the last 11 posts had a commit fixing a dead link within a day of going out. Gain: about one fix in three posts avoided. Effort: small, one script. Test: plant a dead link and see if the check stops it.

One that isn't:

> **Improve quality checks.** Evidence: there are few automated tests. Gain: fewer bugs.

The second names a missing practice, not a cost. It can't be checked, and nobody could tell afterwards whether it worked.

Then stop, even if the first choice looks obvious. The user knows things the evidence doesn't show, such as what they enjoy doing by hand.

## 5. Build the one they picked

Build only that, in the smallest form that solves it. Roughly in order of cost to keep: delete a step, edit a document, change a setting, add a script, add a skill, add a schedule. Everything you add has to be looked after by someone.

Follow the project's own conventions. If the work shows that the evidence was wrong, say so and stop rather than building it anyway.

The choice covers creating and editing files in the project. Some actions reach further or are hard to undo: pushing, merging, deploying, publishing, sending, starting a schedule, deleting, and changing settings, hooks or anything that applies to all projects. Before each of those, show exactly what would happen and ask, even when it is the change they picked. They chose an idea, and haven't seen the details yet.

## 6. Prove it

Run the test you proposed. Which kind depends on the change:

- **Something you can measure now**, such as a run time or a number of manual steps: measure it the same way as in step 2.
- **A script or automatic check:** give it one realistic mistake and confirm it's caught, then the same mistake written another way, then confirm good work passes. Report any form it misses. A check that always fails gets ignored.
- **An instruction or skill for an agent:** plant the mistake and hand the work to a fresh session or subagent, without saying there is one. You know where it is, so your own success proves little. Do the same without the change. If the mistake is caught either way, the change hasn't earned its place yet: try a harder mistake, or say so.
- **Something people follow**, such as a template: try it on a past example, and ask the user to use it on the next real one.

Plant mistakes in a scratch copy outside the project, never in the real work, where an interrupted test would leave them behind. Remove the copy afterwards, or say where it is.

Catching a planted mistake shows that the check works, not that the main cost went down. When that takes weeks to see, say what to look at and when, and don't call it proven yet. If the change didn't help, say so and offer to take it out.

## 7. Report

In a few lines: what changed and where, the result before and after, what didn't improve, and what wasn't tested.
