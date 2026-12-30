# shift-left

A Claude Code skill for the end of a session in which you had to correct Claude. It helps you change your setup so that you don't write the same correction again.

Inspired by [this post by lauren (@poteto)](https://x.com/poteto/status/2134680206749352047):

> whenever you find yourself correcting your agent, tell it to "shift left"

## How it works

1. At the end of the session, type `/shift-left`. You can add a focus: `/shift-left the tests`.
2. Claude reads the session transcript and lists the stumbles: your corrections, questions it could have answered itself, bugs others found in "done" work, and work it had to redo.
3. It saves a prompt to `~/.shift-left/` and gives you one command that opens a new session and starts the analysis.
4. The new session looks for the causes and recommends up to 3 changes worth making: a hook, a script, a step in a skill, or a rule. Sometimes that is none. It edits nothing until you say OK.

Why a new session? The old one tends to defend its own decisions, and may have lost its beginning to compaction.

## Install

You need [jq](https://jqlang.org/download/).

```bash
npx skills add kbuksakowski/shift-left
```

Or copy the folder yourself:

```bash
git clone https://github.com/kbuksakowski/shift-left.git
mkdir -p ~/.claude/skills
cp -R shift-left/skills/shift-left ~/.claude/skills/
```

Transcripts and `~/.shift-left/` are outside your project, so Claude Code may ask for permission to read and write there.

## Privacy

The skill has no network code of its own. Claude reads your local transcript, so its content goes to the model like the rest of your session. The saved prompt contains quotes from your conversation: check it before you share it.

## License

MIT
