# Session Wrap Analysis Patterns

Use this reference only when the session is large enough that splitting the analysis will save
time or improve coverage.

## Decide Between Single-Pass And Fan-Out

Stay single-pass when:

- The session was small or mostly exploratory
- There are only one or two obvious files to update
- The user already gave a precise capture list

Use fan-out when:

- The session touched several files or workflows
- There are distinct questions that can be analyzed independently
- You want separate passes for docs, lessons, follow-up, and automation ideas

## Recommended Read-Only Roles

### Doc / instruction updater

Focus:

- Which project docs or instruction files need changes
- What concrete text should be added or updated

Output:

- File targets
- Proposed additions
- Reason each addition matters

### Lesson extractor

Focus:

- Corrections, gotchas, and new discoveries from the session
- Durable guidance that changes future behavior

Output:

- High-signal lesson bullets
- Best destination for each lesson

### Follow-up suggester

Focus:

- Incomplete work
- Next-session priorities
- Risks or deferred cleanup

Output:

- Short prioritized next-step list
- Anything that should be surfaced in handoff

### Automation scout

Focus:

- Repeated manual steps
- Candidate scripts, commands, or skills

Output:

- Concrete automation opportunities
- Whether each idea should be captured only or implemented later

## Integration Rules

- Keep all fan-out passes read-only.
- Use one coordinator to merge the results.
- Deduplicate before editing files.
- Prefer structured summaries over long prose.
- Drop weak, obvious, or redundant proposals.
