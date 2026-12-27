---
name: session-wrap-up
description: >
  Close out a coding session with a retro, route improvements to GitHub issues, small in-scope
  edits, or unversioned local notes, and draft the next-session prompt so lessons feed forward.
  Trigger phrases: wrap up, end of session, hand off, close out, retro and wrap up, capture
  lessons, next-session prompt, save what was learned.
---

# Session Wrap-Up

## Step 1: Check Depth

Inspect the conversation and recent git state:

```bash
git status --short
git log --oneline -20
git diff --stat HEAD~5..HEAD   # fall back to available history on shallow or new repos
```

Stop immediately if the session was trivial (quick Q&A, tiny typo or comment edit, no workflow
friction, no durable changes, and no non-obvious next steps). Tell the user plainly that nothing
meaningful needs capturing and leave all files untouched.

## Step 2: Run The Retro

Collect improvement candidates grounded in evidence from the conversation (especially user
corrections, backtracking, and workflow decisions) and git state:

1. If `/retro` or `/learn` already ran in this session, reuse its findings directly.
2. Otherwise, if a `retro` skill file is readable locally (for example
   `~/.agents/skills/retro/SKILL.md`), follow its categories on this session.
3. Otherwise, scan the session with this built-in retro checklist:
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

Gather the baseline state before proposing routes:

- **PR and branch state**: when `gh` is available, run
  `gh pr view --json state,isDraft,reviewDecision,mergeStateStatus,url 2>/dev/null` (and check the
  conversation) to determine whether the branch has an **approved, ready-to-merge, or merged PR**.
  Open draft or WIP PRs do not block small in-scope edits.
- **Working-tree baseline**: before making changes, and even when `gh` is unavailable, capture
  fresh snapshots of `HEAD` and the full staged and unstaged tracked diffs in private session
  scratch or a private temporary directory outside the worktree. Do not reuse earlier snapshots. Use
  `git diff --cached --binary --full-index --no-ext-diff --no-textconv` and
  `git diff --binary --full-index --no-ext-diff --no-textconv`. Compare these snapshots later
  without exposing their contents, which may contain user data, and delete them when the wrap-up
  ends.
- **Existing instructions and docs**: read whichever exist in the repo (`AGENTS.md`, `CLAUDE.md`,
  `.github/copilot-instructions.md`, `.github/copilot-instructions-*.md`, `.github/agents/*.md`,
  `.cursorrules`, `README.md`, and any file mentioned in the session).
- **Local scratch**: if `TODO-retrospective.md` exists at the repo root, read it completely and
  match findings against existing entries (see `Local Scratch Rules` below).
- **GitHub state and owned external repos**: when `gh` is installed and authenticated:
  1. Identify the authenticated GitHub user with `gh api user --jq .login` (`<owner>`).
  2. Discover owned external harness repos dynamically from `~/.agents/.skill-lock.json` (`source`
     starting with `<owner>/`), local skill git remotes belonging to `<owner>`, and owned global
     config repos (such as `~/.claude` if its remote belongs to `<owner>`).
  3. For the current repo and each owned external repo targeted by a candidate, fetch every page
     of open issues for deduplication:
     ```bash
     GH_REPO="<owner>/<repo>" gh api --paginate --slurp \
       'repos/{owner}/{repo}/issues?state=open&per_page=100'
     ```
     Resolve the current repo with `gh repo view --json nameWithOwner --jq .nameWithOwner`. The
     response is an array of pages; exclude entries with a `pull_request` field. Match candidates
     against all remaining issues, and use at most 50 current-repo issues for Boy Scout picks.
     Check that the command succeeds before using its output: if any page fails, treat the lookup
     as unavailable, even if it returned partial results.
  - For a target whose lookup is unavailable, route issue-bound findings as issues in Step 4 and
    park them as `[issue-draft]` entries in Step 6 instead of risking duplicate issues.

Completion check: PR status, existing docs, `TODO-retrospective.md`, and reachable open issues are
checked before assigning routes.

## Step 4: Rank And Build The Routing Table

Rank kept candidates by **next-session leverage** (recurring friction and immediate impact on the
next run), rather than abstract severity. Assign every candidate one destination:

- **`Edit now`**: only when BOTH hold: (a) the change is small, obvious, and in-scope with this
  session's work (documenting a newly added script, or adding a 1-2 line pointer to an existing
  command or check), and (b) the branch does not have an approved, ready-to-merge, or merged PR.
  Merge into an existing section and state why the rule matters for an agent with no memory of this
  session.
- **`Issue: <this-repo>`**: missing automated guardrails (hooks, CI jobs, linters, scripts),
  refactors, broader docs, off-scope fixes, or any repo fix on an approved, ready-to-merge, or
  merged PR.
- **`Issue: <owner>/<repo>`**: improvements to an owned skill or global config repo.
- **`TODO-retrospective.md`**: findings with no owned repo (console quirks, tentative process
  tweaks, third-party tools, personal decisions).
- **`Promote` / `Prune`**: existing `TODO-retrospective.md` entries that recurred (promote to an
  issue) or were resolved (remove).
- **`Drop`**: already documented accurately, already tracked in an open issue, or one-off noise.

**Boy Scout pick**: from the open repo issues already fetched (and `TODO-retrospective.md`), pick
1-2 highest-leverage open harness items worth tackling next.

## Step 5: Confirm Or Run Fast Path

- **Default (two-step)**: present the ranked routing table (`#`, `Finding`, `Status`,
  `Destination`, `Next-session impact`) plus the 1-2 Boy Scout picks. Wait for confirmation before
  editing files, updating `TODO-retrospective.md`, or calling `gh issue create`.
- **Fast path**: when the user explicitly opts in (for example "go ahead and file them", "proceed
  without pausing"), skip confirmation and execute immediately in one turn.

## Step 6: Execute Confirmed Actions

- **GitHub issues**: file focused issues via `gh issue create` (adding `-R <owner>/<repo>` for
  owned external repos) with observed friction, proposed fix or guardrail, and done criteria.
  Record each issue number and URL. When `gh` is unavailable, the target repo has no GitHub
  remote, or its issue lookup failed, park the issue draft in `TODO-retrospective.md` tagged
  `[issue-draft]`.
- **Anonymise before publishing**: when text refers to a private or internal repository and is
  going to a different repository, anonymise it first. This covers new issues, comments, and parked
  `[issue-draft]` entries when they are filed. Check each source with
  `gh repo view <owner>/<repo> --json visibility --jq .visibility`; anything but `PUBLIC`, including
  a check that fails, counts as private.
  - **Replace** organisation and repository names, PR and issue references, commit SHAs, branch
    names, file paths, code identifiers, domain terms, tracker ticket IDs, and internal tool names
    with generic descriptions that keep the technical point ("a private work PR", "the upstream
    publisher").
  - **Omit** screenshots, logs, and code excerpts from the private repository.
  - **Links** to a private PR or issue may stay if the link text is neutral, although the URL still
    shows the owner and repository names.
  - **Check** the final title and body before every publish, fast path included: search them,
    ignoring case, for each private name, identifier, and SHA (full and short) seen in the session.
    Publish once every remaining match sits inside an allowed link URL.
- **Small in-scope edits**: apply concise edits to the confirmed doc or instruction files.
- **`TODO-retrospective.md`**: apply additions, recurrence bumps, promotions, and pruning per
  `Local Scratch Rules` below.

Completion check: on an approved, ready-to-merge, or merged PR branch, compare `HEAD` and both
tracked diffs to the baseline. The check passes only if all three match. If any differs, report
the failed check and leave the changes untouched, even if someone else made them.
`TODO-retrospective.md` is excluded through Git's local exclude file rather than `.gitignore`
(see `Local Scratch Rules`).

## Step 7: Report And Draft The Next-Session Prompt

Present a brief summary covering:

- Issues filed (with numbers/URLs) or parked as `[issue-draft]`
- Files updated and what changed, including `TODO-retrospective.md` additions, promotions, or
  pruning
- If the branch has an approved, ready-to-merge, or merged PR, acknowledge any pre-existing staged
  or unstaged tracked changes and report whether they remained unchanged, without exposing their
  contents
- Items dropped or skipped and why (for example already documented or already tracked)
- Top 1-2 Boy Scout picks (when relevant)

End every non-trivial wrap-up with a copy-pasteable fenced **`Next-session prompt`** block:

- **When the next task or plan step is clear**: write a ready-to-paste starting prompt that states
  the next goal, embeds today's concrete operational lessons and temporary workarounds (exact
  plugins or tools to use, constraints, reference files, caveats), and links newly filed issue
  numbers where relevant.
- **When the next task is unknown**: output a compact `"Constraints & lessons to paste"` block
  carrying forward today's workarounds until the filed harness issues are closed.

## Local Scratch Rules (`TODO-retrospective.md`)

- **Unversioned**: from the repo root, resolve the local exclude file with
  `git rev-parse --git-path info/exclude` and use the returned path from that same directory.
  Create its parent directory if needed, then add `TODO-retrospective.md` if missing. Git shares
  this file across linked worktrees; leave `.gitignore` untouched.
- **Status tags**: mark unseen entries `[new]`, parked offline repo issues `[new] [issue-draft]`,
  and repeated matches `[recurring xN]` (starting at `[recurring x2]`).
- **Format**: append new dated entries (`- [YYYY-MM-DD] [new] <finding or [issue-draft] title>`).
- **Recurrence & hygiene**: when a new finding matches an existing entry, update the existing line
  in place to `[recurring xN]` (never add a duplicate) and propose promoting it to a GitHub issue;
  mark or remove the local entry once filed, and prune entries confirmed as resolved or stale.
