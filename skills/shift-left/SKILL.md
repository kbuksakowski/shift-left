---
name: shift-left
description: Run at the end of a session in which you had to correct Claude. Lists what went wrong and writes a prompt for a fresh session, which finds the causes and proposes fixes to your rules, skills, hooks or scripts.
argument-hint: "[what to focus on]"
disable-model-invocation: true
allowed-tools: Bash(ls *) Bash(sh ${CLAUDE_SKILL_DIR}/scripts/messages.sh *) Bash(mkdir *) Bash(git status *) Bash(git branch *) Write
---

# Shift left

Catch a mistake earlier, so the user does not have to write the same correction in the next session.

This session only collects evidence and hands it over. Do not explain causes, propose fixes or edit the project: a
session tends to defend its own decisions, and its early messages may have been compacted away. A fresh session does
the analysis.

Focus from the user (may be empty): $ARGUMENTS

## 1. Find the transcript

```bash
ls ~/.claude/projects/*/${CLAUDE_SESSION_ID}.jsonl
```

If there is no such file, say so and stop. Never use another session's file instead.

## 2. List the stumbles

Read the conversation from the transcript, not from memory. If `jq` is missing, ask the user to install it and stop.

```bash
sh ${CLAUDE_SKILL_DIR}/scripts/messages.sh <transcript> user   # the user's messages, read all of them
sh ${CLAUDE_SKILL_DIR}/scripts/messages.sh <transcript>        # both sides, long replies shortened
```

A stumble is one of:

- **correction**: the user said the result was wrong, unclear or not what they asked for
- **needless question**: the user answered something that the code, docs, git or a tool could have told Claude
- **found by someone else**: a reviewer, a bot, CI or the user found a bug in work that Claude had called done
- **redone work**: Claude repeated work because of its own mistake

These are not stumbles: a new request, an approval, a decision that only the user can make.

Merge repeats of the same stumble into one item with all its times. Keep at most 8, most expensive first. Quote the
user word for word; for redone work, describe what happened. Replace secrets and personal data with `[…]`.

If there are none, say so in one sentence and stop.

## 3. Write the handover file

Write the prompt below to `~/.shift-left/<YYYY-MM-DD>-<topic>.md` (create the folder if needed, use the absolute path,
do not overwrite an existing file). Fill in every `<…>`, with absolute paths. Translate it into the language the user
writes in. Leave out the focus line if there is no focus.

````text
Apply "shift left" to a finished Claude Code session: find out why the user had to correct Claude, and change the setup so that the next session catches it on its own.

Transcript (JSONL, read-only, can be very large, do not read it whole): <transcript>
What the session was about: <one sentence>
Projects it changed: <path and branch, one per line>
Focus on: <focus>

Stumbles noted by that session, times in UTC. They are leads, not conclusions: check them and look for others.
1. [<type>] <time> "<quote>"

To read the conversation without tool calls:
sh ${CLAUDE_SKILL_DIR}/scripts/messages.sh <transcript>
(add the word user at the end for the user's messages alone)

How to work:
1. For each stumble, read the conversation just before it, then the tool calls from that time. What did Claude know, what did it check, what did it skip?
2. Name the cause: no rule / a rule exists but was not read or was ignored / the rule is wrong / a one-off. Before you say "no rule", search CLAUDE.md, .claude/, the docs and memory.
3. Choose the fix that works earliest and does not rely on anyone remembering it: a linter, test, hook or script first, then a step in a skill, then a rule in CLAUDE.md or the docs. If a rule was ignored, enforce it or shorten it; do not write it a second time.
4. Skip one-offs and say that you skipped them. Prefer changing or removing a rule to adding one.

Recommend a change only if the stumble was costly or happened more than once, is likely to come back, and the fix is smaller than the problem. At most 3; one or none is a good result too. Do not invent scores.

Show me the recommended changes, most valuable first. For each: what happened (quote), the cause, the file and the exact change. List everything else in one line each, with the reason you skipped it.

If you recommend anything, end with one question: "Apply the recommendation (1, 2)?", with the real numbers. "OK" means all of them. Do not edit anything before I answer. If you recommend nothing, say so and stop.

After I agree: make only those changes and check that they work. Do not commit. Do not copy secrets or personal data from the transcript into the project.
````

## 4. Reply

Do not print the prompt in the chat: terminals wrap long lines, which makes them hard to copy. In the user's language,
give the number of stumbles and one line for each. End with one command that opens a new session in
the same project and starts the analysis. Fill in the paths and keep it on one line. Do not split it into steps:

```bash
cd "<absolute path of the project>" && claude "Read <absolute path of the file> and follow it."
```
