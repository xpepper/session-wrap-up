# Repo Instructions

## Purpose

This repository contains a single skill. When changing the skill, the important failure modes are:

- padding trivial wrap-ups
- duplicating guidance that is already documented
- weakening capture of meaningful session lessons

Treat validation as a required gate for skill changes, not an optional cleanup step.

## When Validation Is Required

Run the required validation flow after changing any of:

- `SKILL.md`
- `references/`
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

Use the Anthropic `skill-creator` workflow to run the minimal eval set defined in
`evals/evals.json`.

This repo's default eval pass is intentionally small. It protects three behaviors:

1. A meaningful wrap-up updates the right docs/instructions.
2. Existing guidance is deduplicated instead of being re-added.
3. A trivial session stays a no-op.

When running the evals:

- use the scenarios in `evals/evals.json`
- use the setup scripts in `evals/files/`
- save only the files that were actually modified for evaluation
- treat a regression in any of the three behaviors as a failed validation

### 3. Report the result

Summarize:

- whether `quick_validate.py` passed
- whether the minimal eval pass passed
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
