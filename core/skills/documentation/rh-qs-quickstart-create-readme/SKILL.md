---
name: rh-qs-quickstart-create-readme
description: Reads through source code and creates or replaces a quickstart README.md. Use when a repo has no README or needs a full rewrite from the implementation.
---

# rh-qs-quickstart-create-readme

## Purpose

Read a quickstart implementation repository and **create** or **replace** `README.md` so it matches what the code actually deploys and how a newcomer runs it on Red Hat OpenShift AI.

## When to use

- No `README.md` exists, or the current one is outdated enough that a rewrite is faster than patching
- A new quickstart repo was scaffolded from [ai-quickstart-template](https://github.com/rh-ai-quickstart/ai-quickstart-template) and still has placeholder sections

For small deltas after recent commits, prefer updating only the affected sections instead of replacing the whole file.

## Workflow

1. **Explore the repository** — layout, deploy manifests (`deploy/`, Helm, Kustomize), scripts, `Makefile`, `docs/images/`, sample data, and any existing README or template comments.
2. **Infer user-facing facts** — what workload this demonstrates, minimum hardware/software, permissions, install steps, uninstall/cleanup, and architecture (diagrams in `docs/images/` if present).
3. **Draft or replace `README.md`** using [ReadmeStructure.md](./references/ReadmeStructure.md) as the section outline. Fill required sections; remove optional sections you do not use (e.g. Table of contents, See it in action).
4. **Validate** — every deploy step you document should exist in the repo; do not invent commands or versions.

## What to include

- Clear title and short description (catalog limits in ReadmeStructure)
- Workload-focused detailed description (not deep code walkthrough)
- Requirements: specific hardware (GPU model/count), tested OpenShift AI version, user permissions
- Deploy and Delete steps a reader can follow exactly
- Architecture diagram reference if images exist under `docs/images/`
- Tags/metadata section at the end when publishing to the catalog

## What not to include

- Small implementation details or internal refactors
- Large code dumps or line-by-line file explanations
- Generic placeholders (“GPU”, “OpenShift AI”) when the repo pins something specific

## Audience

Readers may have **limited experience** with OpenShift AI and deploying AI workloads there. Use plain language, explicit prerequisites, and ordered steps.

## References

- [Example Quickstart Readme Structure](./references/ReadmeStructure.md)
