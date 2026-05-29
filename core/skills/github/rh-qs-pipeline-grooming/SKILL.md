---
name: rh-qs-pipeline-grooming
description: Groom, prioritize, and categorize the AI Quickstarts backlog with readiness scoring. Use when preparing the backlog for sprint planning or assessing pipeline health.
---

# rh-qs-pipeline-grooming

## Purpose

AI-assisted backlog grooming: score issues against a readiness rubric, identify gaps in industry/technology coverage, and produce prioritized recommendations.

## When to use

- User asks to "groom the backlog", "prioritize", or "categorize"
- Periodic pipeline health check
- Sprint planning preparation

## Workflow

### 1. Fetch the backlog

```bash
python3 core/skills/github/rh-qs-gh-backlog-reader/scripts/read_backlog.py --detail
```

### 2. Score each issue

Apply the readiness rubric from [grooming-criteria.md](./references/grooming-criteria.md):

| Criterion | Weight | Score (0-3) |
|-----------|--------|-------------|
| Business outcome clarity | 25% | How well-defined is the value? |
| Technical feasibility | 20% | Can this be built with current platform? |
| Platform alignment | 20% | Does it showcase Red Hat AI/OpenShift AI? |
| Resource availability | 15% | Do we have skills/capacity? |
| Market demand | 10% | External interest (kickstart_requests)? |
| Uniqueness | 10% | Not duplicated by existing quickstarts? |

### 3. Identify gaps

Compare against target coverage:

**Industry targets:** Healthcare, Financial Services, Manufacturing, Supply Chain, Retail, Government, Energy, Telecommunications

**Technology targets:** RAG, Agents, Classification, Generation, Vision, Embeddings, Fine-tuning, Safety/Guardrails

### 4. Produce report

Save to `data/reports/grooming-<date>.md`:

```markdown
# Backlog Grooming Report — <date>

## Summary
- Total open issues: X
- Ready to build (score ≥ 2.0): X
- Needs refinement (1.0-1.9): X
- Not ready (< 1.0): X

## Top Priority (ready to build)
| # | Issue | Score | Industry | Technology |
|---|-------|-------|----------|-----------|
| 1 | ... | 2.8 | ... | ... |

## Coverage Gaps
- Industries not represented: ...
- Technologies not represented: ...

## Recommendations
1. ...
2. ...
```

## References

- [Grooming criteria rubric](./references/grooming-criteria.md)
