# Session Wrap-Up Agent Skill

An [Agent Skill](https://agentskills.io) for closing out coding sessions with knowledge transfer.
Compatible with Claude Code, GitHub Copilot, Cursor, Windsurf, and other agents.

## Skills

### Session Wrap-Up

Reviews what changed during a session, scans the conversation for correction moments, updates
project documentation and agent instructions, and persists lessons learned — so future sessions
start with better context and fewer repeated mistakes. It is also a good fit before handoff or
whenever the user wants to preserve decisions, gotchas, or recurring mistakes from the work.

Works with any agent instruction convention: `AGENTS.md`, `CLAUDE.md`, copilot custom
instructions, `.cursorrules`, or whatever your project uses.

**Install:**
```bash
npx skills add xpepper/session-wrap-up-agent-skill
```

**Trigger phrases:**
- "let's wrap up"
- "end of session"
- "help me hand this off"
- "save what we learned"
- "capture lessons"
- "document the gotchas from today"
- "update the docs before we close"

**What it does:**

1. Gathers context from recent git history and uncommitted changes
2. Scans the conversation for moments where the user had to correct or redirect the agent — these are the highest-value lessons
3. Identifies agent instruction files in the project and reads them to understand current content and style
4. Asks the user to confirm proposed captures and surface any recurring issues from past sessions
5. Updates project docs and agent instructions with accurate, actionable entries matching the project's existing style
6. Saves personal/workflow lessons to `docs/agent/memories/lessons-learned.md` if they don't fit in agent instruction files

---

## Requirements

- Git

## License

MIT
