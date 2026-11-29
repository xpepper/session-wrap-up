---
name: session-wrap-up
description: >
  Close out a coding session with a retro, route improvements to GitHub issues, small in-scope
  edits, or unversioned local notes, and draft the next-session prompt so lessons feed forward.
  Trigger phrases: wrap up, end of session, hand off, close out, retro and wrap up, capture
  lessons, next-session prompt, save what was learned.
---

# Session Wrap-Up

Close out a coding session so the next session starts smarter than this one: diagnose harness
friction, route every finding to an actionable home, and feed today's lessons into the next-session
prompt.

## Step 1: Check Depth

Inspect the conversation and recent git state before deciding whether to run the full loop:

```bash
git status --short
git log --oneline -20
git diff --stat HEAD~5..HEAD   # fall back to available history on shallow or new repos
```

Stop immediately if the session was trivial (quick Q&A, tiny typo or comment edit, no workflow
friction, no durable changes, and no non-obvious next steps). Tell the user plainly that nothing
meaningful needs capturing, leave all files untouched, and skip the remaining steps.

## Step 2: Run The Retro (Sensor)

Collect improvement candidates grounded in evidence from the conversation (especially user
corrections, backtracking, and workflow decisions) and git state:

1. If `/retro` or `/learn` already ran in this session, reuse its findings directly.
2. Otherwise, if a `retro` skill file is readable locally (for example
   `~/.agents/skills/retro/SKILL.md`), follow its categories on this session.
3. Otherwise, scan the session with this built-in retro lens:
   - **Automated checks**: mistakes a linter, typecheck, test, pre-commit hook, or CI job could
     catch. Prefer a deterministic guardrail over prose rules.
   - **Navigation**: files, commands, or hidden dependencies that took multiple lookups to find;
     fix with a terse navigation pointer.
   - **Coding standards**: judgment calls a reviewer missed (reserve prose rules for non-mechanical
     standards).
   - **Tool economy**: expensive or noisy tool calls, CLI/MCP friction, or repeated manual steps.
   - **Information access**: missing logs, read-only visibility, or environment context that slowed
     the session.
   - **Steering no-ops**: bloated or stale lines in `AGENTS.md` or `CLAUDE.md` that no longer steer
     behavior.
4. Include any explicit capture requests the user made during the session (for example documenting
   a newly added script or convention).

Completion check: every candidate cites concrete evidence from this session or git diff.

## Step 3: Check Context, Prior Friction, And Ownership

Gather the baseline state before proposing any route so nothing is duplicated or misrouted:

- **PR and branch state**: when `gh` is available, run
  `gh pr view --json state,isDraft,url 2>/dev/null` (and consider the conversation) to detect
  whether the current branch is an open, ready-to-merge, or merged PR.
- **Existing instructions and docs**: scan and read whichever exist in the repo: `AGENTS.md`,
  `CLAUDE.md`, `.github/copilot-instructions.md`, `.github/copilot-instructions-*.md`,
  `.github/agents/*.md`, `.cursorrules`, `README.md`, and any file mentioned in the session.
- **Local scratch (`TODO-retrospective.md`)**: if `TODO-retrospective.md` exists at the repo root,
  read it completely. Match new findings against existing entries:
  - Mark matches as `[recurring]` instead of adding duplicates, and propose promoting recurring
    entries to a GitHub issue.
  - Mark unseen findings as `[new]`.
  - Flag existing entries that look resolved or stale for pruning.
- **GitHub state and owned external repos**: when `gh` is installed and authenticated:
  1. Identify the authenticated GitHub user with `gh api user --jq .login` (`<owner>`).
  2. Fetch open issues in the current repo
     (`gh issue list --state open --limit 50 --json number,title,labels,url`) to deduplicate
     candidates and feed the Boy Scout pick.
  3. Discover owned harness repos dynamically:
     - Installed skills in `~/.agents/.skill-lock.json` whose `source` begins with `<owner>/`, or
       local skill directories whose git remote belongs to `<owner>`.
     - Owned global config repos (such as `~/.claude` if its git remote belongs to `<owner>`).
  4. For any owned external repo targeted by a candidate, inspect its open issues
     (`gh issue list -R <owner>/<repo> --state open --limit 50`) to prevent duplicates.

When `gh` is unavailable or unauthenticated, the repo has no GitHub remote, or a finding belongs to
a third-party skill or tool outside `<owner>`, route it to `TODO-retrospective.md`.

## Step 4: Rank And Build The Routing Table

Order kept candidates by **next-session leverage** (recurring friction and immediate impact on the
next run), rather than abstract severity. Assign every candidate one destination:

- **`Edit now`**: only when BOTH hold: (a) the change is small, obvious, and in-scope with this
  session's work (such as documenting a script just added or adding a 1-2 line pointer or rule),
  and (b) the branch is not an already-finished or ready-to-merge PR. Prefer merging into an
  existing section, match the file's voice, and state why the rule matters for a future agent with
  no memory of this session.
- **`Issue: <this-repo>`**: everything else for the current repo (automated checks, hooks, scripts,
  refactors, broader docs, off-scope fixes, or any repo fix on a ready-to-merge PR).
- **`Issue: <owner>/<repo>`**: improvements to an owned skill or global config repo.
- **`TODO-retrospective.md`**: findings with no owned repo (console quirks, tentative process
  tweaks, third-party tools, personal decisions, or offline/no-`gh` issue drafts).
- **`Promote` / `Prune`**: existing `TODO-retrospective.md` entries that recurred (promote to an
  issue) or were resolved (remove).
- **`Drop`**: already documented accurately, already tracked in an open issue, or one-off noise.

**Boy Scout pick**: using the open repo issues already fetched (and `TODO-retrospective.md`),
select 1-2 highest-leverage open harness items worth tackling next so each session leaves the
campground cleaner.

## Step 5: Confirm Or Run Fast Path

- **Default (two-step)**: present the ranked routing table (`#`, `Finding`, `Status`
  `[new]`/`[recurring]`, `Destination`, `Next-session impact`) plus the 1-2 Boy Scout picks. Wait
  for the user to confirm or adjust before editing files, updating `TODO-retrospective.md`, or
  calling `gh issue create`.
- **Fast path**: when the user explicitly opts in (for example "go ahead and file them", "proceed
  without pausing"), skip confirmation and execute immediately in one turn.

## Step 6: Execute Confirmed Actions

- **GitHub issues**: file focused, self-contained issues via `gh issue create` (adding `-R
  <owner>/<repo>` for owned external repos) stating the observed friction, proposed fix or
  guardrail, and done criteria. Record each issue number and URL. If `gh` is unavailable or no
  GitHub remote exists, park the issue draft in `TODO-retrospective.md` tagged `[issue-draft]` so
  tracked repo files stay clean.
- **Small in-scope edits**: apply concise edits to the confirmed doc or instruction files, keeping
  `AGENTS.md` and `CLAUDE.md` sparse and actionable.
- **`TODO-retrospective.md`** (unversioned local buffer):
  - Ensure `TODO-retrospective.md` is listed in `.git/info/exclude` (append the line if missing;
    leave `.gitignore` untouched) so it stays unversioned.
  - Append new items in a concise dated format instead of overwriting history:
    ```markdown
    - [YYYY-MM-DD] [new] <finding or [issue-draft] title>
    ```
  - For recurring items, update the existing line's count (`[recurring x2]`, etc.) or promote it
    to an issue and mark/remove the local entry once filed. Remove confirmed pruned entries.

## Step 7: Report And Draft The Next-Session Prompt (Feed-Forward)

Present a brief summary covering:

- Issues filed (with numbers/URLs) or parked as drafts
- Files updated and what changed, including `TODO-retrospective.md` additions, promotions, or
  pruning
- Items dropped or skipped and why (for example already documented or already tracked)
- Top 1-2 Boy Scout picks (when relevant)

End every non-trivial wrap-up with a copy-pasteable fenced **`Next-session prompt`** block:

- **When the next task or plan step is clear**: write a ready-to-paste starting prompt for the next
  agent that states the next goal, embeds today's concrete operational lessons and temporary
  workarounds (exact plugins or tools to use, constraints, reference files, caveats), and links any
  newly filed issue numbers worth knowing about.
- **When the next task is unknown**: output a compact `"Constraints & lessons to paste"` block
  carrying forward today's workarounds until the filed harness issues are closed.
