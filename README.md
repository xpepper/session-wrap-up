# session-wrap-up-agent-skill

A Claude Code skill for closing out coding sessions with knowledge transfer.

## What it does

At the end of a session (or any time), the skill:

1. **Gathers context** from recent git history and uncommitted changes
2. **Scans the conversation** for moments where the user had to correct or redirect the agent — these are the highest-value lessons
3. **Identifies agent instruction files** in the project (AGENTS.md, CLAUDE.md, copilot instructions, .cursorrules, etc.) and reads them to understand current content and style
4. **Asks the user** to confirm the proposed captures and add anything missed, including recurring issues from past sessions
5. **Updates project docs and agent instructions** with accurate, actionable entries — matching the project's existing style
6. **Saves personal/workflow lessons** to `docs/agent/memories/lessons-learned.md` if they don't fit in agent instruction files

## When to use it

Say things like:
- "let's wrap up"
- "end of session"
- "save what we learned"
- "capture lessons"
- "update the docs before we close"

## Installation

Install via any agent that supports the [Agent Skills](https://agentskills.io) format. The skill is agent-agnostic — it works with whatever documentation convention your project uses.
