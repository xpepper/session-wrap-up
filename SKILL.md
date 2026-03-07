---
name: session-wrap-up-agent-skill
description: >
  Run at the end of a coding session, before handoff, or any time the user wants to capture what
  was learned. Review recent git changes and the conversation itself, identify corrections,
  decisions, new workflows, and non-obvious gotchas, then update the right project docs and agent
  instruction files (AGENTS.md, CLAUDE.md, Copilot instructions, Cursor rules, or the project's
  equivalent) and persist durable lessons for future sessions.

  Use this skill whenever the user wants to wrap up, hand off work, save what was learned, update
  docs or agent instructions based on the session, capture lessons, record gotchas, preserve
  decisions, or document recurring mistakes to avoid next time, even if they do not explicitly say
  "session wrap-up."
license: MIT
compatibility: Requires git. Works with any project regardless of stack or agent instruction convention.
metadata:
  author: Pietro Di Bello
  version: "1.0.0"
---

# Session Wrap-Up

Help close out a coding session by reviewing what changed, updating project docs and agent
instructions, and persisting any lessons learned so future sessions start with better context.

## The Goal

Two things matter here:

1. **Keep project docs accurate** — if APIs, conventions, or tooling changed during the session,
   the project's documentation should reflect that.
2. **Transfer knowledge to future sessions** — if something was discovered that would prevent
   mistakes or save time next session, capture it where future agent instances will read it.

## Operating Stance

- Start from evidence, not from memory. Use the conversation, git state, and the files themselves.
- Prioritize durable guidance over narration. Capture rules, gotchas, and decisions that will
  change future behavior.
- Do not make the user restate the session. If they already named what matters, treat that as the
  starting point and fill in gaps yourself.
- Avoid duplicating the same lesson across multiple files unless duplication is genuinely useful.

## Step 1: Review The Session First

Before asking the user anything, build a picture of what happened this session from the
conversation itself.

Look for:

- Explicit things the user asked to capture
- Moments where the user corrected, redirected, or constrained the agent
- Decisions that changed the right future workflow
- Repeated confusion that a short instruction could have prevented

These are usually higher value than generic summaries of what changed in git.

## Step 2: Gather Repo Context

Now build a picture of what changed in the repository.

Run these to understand recent changes:

```bash
git log --oneline -20          # recent commits — focus on this session's work
git status --short             # any uncommitted changes
git diff --stat HEAD~5..HEAD   # which files changed across recent commits
```

If the repo is very new, shallow, or `HEAD~5` is unavailable, fall back to whatever history is
available instead of failing the wrap-up.

Use git to answer:

- Which files changed in ways that affect future contributors or agents?
- Were new commands, scripts, conventions, or workflows introduced?
- Is there anything the user did not mention that looks worth documenting?

## Step 3: Identify The Update Targets

Different projects use different conventions. Scan for whichever exist:

- `AGENTS.md` (Codex/OpenAI convention)
- `CLAUDE.md` (Claude Code convention)
- `.github/copilot-instructions.md` (GitHub Copilot)
- `.github/copilot-instructions-*.md` (scoped copilot instructions)
- `.cursorrules` or `cursor.rules` (Cursor)
- Any file explicitly mentioned in the user's message

Read the ones that exist so you understand their current content and style before proposing
additions.

## Step 4: Identify What's Worth Capturing

Review both the git changes and your conversation notes with this lens — look for things that
would meaningfully change how a future session approaches the project:

Prioritize candidates in this order:

1. Explicit user requests about what to preserve
2. Corrections or redirects that exposed a missing instruction
3. New workflows, commands, or conventions introduced during the session
4. Repo changes that affect setup, APIs, or team expectations
5. Recurring issues the user mentions from earlier sessions

**Worth capturing in agent instructions:**
- New required steps in a workflow (e.g., "always run linting before committing")
- Gotchas or non-obvious constraints discovered (e.g., "this API requires X before calling Y")
- New commands, tasks, or scripts added to the project
- Conventions established during the session (naming, structure, patterns)
- Things that caused mistakes or confusion that instructions could prevent

**Worth capturing in project docs (README, etc.):**
- New public APIs or changed interfaces
- New setup steps or dependencies
- Changed deployment or build processes

**Not worth capturing:**
- Implementation details that are obvious from reading the code
- One-off debugging steps specific to a single incident
- Things already documented accurately
- Speculation about future problems that did not actually surface

## Step 5: Ask the User

Present a brief summary combining what you found from git and from the conversation review:

> "Here's what I think is worth capturing from this session: [bullet list — include both
> git-derived changes and any correction moments you spotted]. Is there anything else you
> want to capture, or anything from this list you'd rather skip?"

Keep it conversational. The user may add things you missed, correct your read of what matters,
or say "looks good, go ahead."

If the user already gave a clear capture list, present your additions as a short supplement
instead of asking them to re-approve everything from scratch.

Also ask: **"Are there any recurring issues or mistakes from past sessions you'd like to
capture while we're here?"** — this is the opportunity to document known patterns that never
got written down, even if they didn't surface in this specific session.

## Step 6: Make the Updates

For each thing to capture, decide where it goes:

### Agent instruction files
Add concise entries to the appropriate file(s). Match the existing style and tone — if the
file uses bullet points, use bullet points; if it uses headers, use headers. Don't rewrite
sections that don't need changing. Prefer adding to existing relevant sections over creating
new ones.

Write for a future agent instance that has no memory of this session. Make entries actionable:
- **Good**: "Run `npm run lint` before every commit — the CI gate will fail otherwise."
- **Bad**: "We figured out that linting matters."

### Project documentation
Update READMEs or other docs only if something genuinely changed that users/developers need
to know. Don't add documentation for things that were already documented correctly.

Use project docs for facts a human contributor needs even without knowing this session happened:
- Setup steps
- Public APIs or interfaces
- Supported workflows
- Tooling expectations

### Deciding between docs and instructions
Use this rule of thumb:

- If the lesson changes how an agent should behave in future sessions, it belongs in agent
  instructions.
- If the lesson changes what a human needs to know about the project itself, it belongs in docs.
- If it is project-specific context or a durable nuance that does not cleanly fit either, put it
  in the lessons log.

### Personal / cross-session lessons
If a lesson is specific to this project but not a fit for the agent instruction files (e.g.,
a nuance about how the team works, a personal workflow note), save it to:

```
docs/agent/memories/lessons-learned.md
```

Create the `docs/agent/memories/` directory and the file if they don't exist yet. Use a simple
dated log format:

```markdown
## YYYY-MM-DD

- [Lesson 1]
- [Lesson 2]
```

Append to the file; don't overwrite previous entries.

When adding multiple lessons from one session, prefer a short, high-signal list over a narrative
retelling.

## Step 7: Report What You Did

Give the user a short summary of what was updated:

- Which files were modified and what was added
- Anything you decided to skip and why

Keep it brief — one or two sentences per file is enough.

## Principles

**Be selective.** A bloated AGENTS.md or CLAUDE.md that documents everything is worse than a focused one
that documents the things that actually prevent mistakes. Ask yourself: "Would a capable
developer miss this without being told?" If not, skip it.

**Match the project's voice.** If the existing instructions are terse and technical, be terse
and technical. If they're friendly and explanatory, match that.

**Prefer edits over rewrites.** Add to the right existing section when possible instead of
restructuring the whole file.

**Capture the lesson, not the drama.** Convert frustration, backtracking, or correction moments
into calm, actionable guidance for the next session.

**Don't pad.** If there's nothing meaningful to capture from the session, say so. "Nothing
significant to update — the session didn't surface new patterns or gotchas." is a perfectly
valid outcome.
