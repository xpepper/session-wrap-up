# Session Wrap-Up

An [Agent Skill](https://agentskills.io) that closes out a coding session with a self-improving
loop for your agent harness. Works with Claude Code, GitHub Copilot, Antigravity, Cursor, Codex,
and other agents.

## Why

A retrospective dies with the chat unless its findings leave the conversation and guide the next
run. `session-wrap-up` runs four moves at close-out so each session improves your harness and
carries today's lessons into tomorrow's starting prompt:

1. **Retro:** reuses `/retro` or `/learn` output when already present, follows an installed `retro`
   skill if readable, or runs a built-in retro checklist grounded in the session and git state.
2. **Route:** checks existing docs, open GitHub issues, and local `TODO-retrospective.md` for
   duplicates, then routes each item to one home:
   - **GitHub issue in this repo** for missing guardrails, hooks, scripts, broader docs, or any fix
     on an approved, ready-to-merge, or merged PR.
   - **GitHub issue in an owned external repo** (discovered via `gh api user`,
     `~/.agents/.skill-lock.json`, local skill remotes, and owned config repos like `~/.claude`).
   - **Small in-scope edit** only when the change is tiny, obvious, in-scope with the current work,
     and the branch does not have an approved, ready-to-merge, or merged PR.
   - **Unversioned `TODO-retrospective.md`** (excluded via Git's local `info/exclude` file) for
     third-party tools, console quirks, tentative process tweaks, or offline issue drafts.
3. **Prioritize:** ranks findings by what changes the next session, marks repeated entries in
   `TODO-retrospective.md` as `[recurring xN]` for promotion, prunes resolved entries, and
   highlights 1-2 open harness issues worth picking up next.
4. **Next-session prompt:** outputs a copy-pasteable prompt block that embeds today's workarounds
   and constraints until the filed issues are fixed.

Before anything is filed from a private or internal repository into a different repository, the
skill anonymises the title and body and checks them for private names, identifiers and commit SHAs.

By default, the skill shows the proposed routing table and waits for confirmation before creating
issues or editing files. Say "go ahead and file them" (or equivalent) to run in a single turn. For
trivial sessions, the skill stops early and writes no files.

## Install

```bash
npx skills add xpepper/session-wrap-up
```

**Trigger phrases:**

- "let's wrap up"
- "end of session"
- "help me hand this off"
- "close out"
- "retro and wrap up"
- "capture lessons"
- "next-session prompt"
- "save what was learned"

## Requirements

- Git
- GitHub CLI (`gh`), optional: enables detecting whether a pull request is ready to merge,
  deduplicating open issues, discovering owned external repos, and filing GitHub issues. Without
  `gh`, issue drafts go to `TODO-retrospective.md`.

## Validation

See [AGENTS.md](AGENTS.md) for the required validation gate (`quick_validate.py`, the evaluation
scenarios in [evals/evals.json](evals/evals.json), and the before/after benchmark flow for workflow
changes).

## License

MIT
