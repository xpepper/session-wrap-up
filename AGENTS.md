# Repo Instructions

This repository contains a single Agent Skill (`session-wrap-up`). Validation is an agent-side
gate (not GitHub CI); run it before committing or claiming completion whenever you change:

- `SKILL.md`
- `agents/openai.yaml`
- `evals/`

## Required Validation Flow

1. **Packaging check:** run `python3 ~/.agents/skills/skill-creator/scripts/quick_validate.py .`
   (or your installed `skill-creator` path) and confirm `Skill is valid!`.
2. **Eval pass:** run every scenario in `evals/evals.json` using the Anthropic `skill-creator`
   workflow and the setup scripts in `evals/files/`.
   - Save only modified or created files plus `report.md` in each run's outputs directory.
   - Any failing expectation is a failed validation; fix regressions before committing.
3. **Report results:** state whether `quick_validate.py` passed, whether all eval scenarios passed,
   and name any failing scenario or expectation.

## Deeper Benchmark Flow

For workflow or behavior changes (not minor text edits), also run the `skill-creator` before/after
benchmark comparing the updated skill against the previous committed snapshot, generate the review
artifact (`eval-viewer/generate_review.py`), and verify behavior improved rather than only wording.
