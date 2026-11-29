# Session Wrap-Up

An [Agent Skill](https://agentskills.io) that turns the end of a coding session into a
self-improving loop for your agent harness. Works with Claude Code, GitHub Copilot, Antigravity,
Cursor, Codex, and other agents.

## Why

A session retrospective dies with the chat unless its findings leave the conversation and shape the
next run. `session-wrap-up` runs four moves at close-out so each session leaves your harness cleaner
and feeds today's lessons straight into tomorrow's starting prompt:

1. **Retro (sensor):** reuses `/retro` or `/learn` output when already present, follows an
   installed `retro` skill if readable, or runs a built-in retro checklist grounded in the session
   and git state.
2. **Route (nothing stays in the chat):** checks existing docs, open GitHub issues, and local
   `TODO-retrospective.md` for duplicates, then routes each item to one home:
   - **GitHub issue in this repo** for guardrails, hooks, scripts, broader docs, or any fix on a
     ready-to-merge PR.
   - **GitHub issue in an owned external repo** (discovered via `gh api user`,
     `~/.agents/.skill-lock.json`, local skill remotes, and owned config repos like `~/.claude`).
   - **Small in-scope edit** only when the change is tiny, obvious, in-scope with the current work,
     and the branch is not already a finished PR.
   - **Unversioned `TODO-retrospective.md`** (excluded via `.git/info/exclude`) for third-party
     tools, console quirks, tentative process tweaks, or offline issue drafts.
3. **Prioritize (Boy Scout rule + recurrence):** ranks findings by what changes the next session,
   tags repeated entries in `TODO-retrospective.md` as `[recurring]` for promotion, prunes resolved
   entries, and highlights 1-2 open harness issues worth picking up next.
4. **Hand-off (feed-forward):** outputs a copy-pasteable `Next-session prompt` block that embeds
   today's workarounds and constraints until the filed issues are fixed.

By default, it shows the proposed routing table and waits for confirmation before creating issues
or editing files. Say "go ahead and file them" (or equivalent) to run in a single turn. Trivial
sessions stop early with no file writes.

## Install

```bash
npx skills add xpepper/session-wrap-up
```

**Trigger phrases:**

- "let's wrap up"
- "end of session"
- "help me hand this off"
- "retro and wrap up"
- "capture lessons"
- "next-session prompt"
- "save what we learned"

## Requirements

- Git
- GitHub CLI (`gh`), optional: enables PR status detection, issue deduplication, owned-repo
  discovery, and filing GitHub issues. Without `gh`, issue drafts go to `TODO-retrospective.md`.

## Validation

Run these checks after changing the skill:

1. Run the Anthropic `skill-creator` `quick_validate.py` check.
2. Run the 5-scenario behavioral eval set in `evals/evals.json`:
   - meaningful wrap-ups apply small in-scope doc and instruction updates
   - existing guidance is deduplicated instead of re-added
   - trivial sessions stay a no-op
   - sessions with a ready-to-merge PR route findings to issues (or drafts) and unversioned
     `TODO-retrospective.md` without mutating tracked files, and draft a `Next-session prompt`
   - recurring friction in `TODO-retrospective.md` is tagged `[recurring]` and proposed for
     promotion while resolved entries are pruned

For larger workflow changes, also run the deeper `skill-creator` benchmark comparing the current
skill against the previous committed version.

## License

MIT
