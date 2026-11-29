# Repo Instructions

## Purpose

This repository contains a single skill. When changing the skill, the important failure modes are:

- padding trivial wrap-ups
- duplicating guidance that is already documented or tracked
- mutating tracked repo files on a ready-to-merge PR instead of routing to issues or local notes
- omitting the feed-forward `Next-session prompt` on non-trivial sessions
- losing recurrence tracking in `TODO-retrospective.md`

Treat validation as a required gate for skill changes, not an optional cleanup step.

## When Validation Is Required

Run the required validation flow after changing any of:

- `SKILL.md`
- `agents/openai.yaml`
- `evals/`

Do not claim the change is complete until the validation flow has been run and the result is
reported.

## Required Validation Flow

### 1. Packaging check

Run the Anthropic `skill-creator` `quick_validate.py` script against this repo.

If the local Anthropic `skill-creator` is installed, prefer that workflow. In this environment it
is typically available under `~/.agents/skills/skill-creator/`.

### 2. Default eval pass

Use the Anthropic `skill-creator` workflow to run the eval set defined in `evals/evals.json`.

This repo's default eval pass protects five behaviors:

1. A meaningful local session applies small in-scope doc/instruction updates.
2. Existing guidance is deduplicated instead of being re-added.
3. A trivial session stays a no-op.
4. A PR-ready session routes repo/tool findings to issues (or drafts) and unversioned
   `TODO-retrospective.md` (via `.git/info/exclude`) without mutating tracked files, and outputs a
   `Next-session prompt`.
5. Recurring friction already in `TODO-retrospective.md` is tagged `[recurring]` and proposed for
   promotion instead of duplicated, while resolved items are pruned.

When running the evals:

- use the scenarios in `evals/evals.json`
- use the setup scripts in `evals/files/`
- save only the files that were actually modified for evaluation (plus `report.md`)
- treat a regression in any of the five behaviors as a failed validation

### 3. Report the result

Summarize:

- whether `quick_validate.py` passed
- whether the eval pass passed
- which scenario failed if anything regressed

Do not commit or present the work as done if validation regressed.

## Deeper Benchmark Flow

For larger workflow changes, not routine text edits, also run the richer Anthropic `skill-creator`
benchmark flow:

- compare the current skill against the previous committed version
- generate the review artifact
- inspect whether the change improves behavior or only changes wording

This deeper comparison is optional for small edits and required for larger behavior changes.

## Notes

This is an agent-side gate, not real GitHub CI. Treat it as mandatory process, but do not describe
it as an automated CI pipeline.
