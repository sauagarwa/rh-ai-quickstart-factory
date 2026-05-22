---
name: rh-qs-orchestrator
description: Master workflow orchestrator coordinating the Quickstart factory skill pipeline. Use to run end-to-end quickstart delivery.
---

# rh-qs-orchestrator

## Purpose

Master workflow orchestrator coordinating the Quickstart factory skill pipeline.

## Responsibilities

- Coordinate inception through release skills
- Enforce stage order
- Hand off outputs between skills

## Default workflow

Invoke skills by **`name`** (all prefixed with `rh-qs-`):

1. rh-qs-idea-inception
2. rh-qs-prd-generator
3. rh-qs-architecture-design
4. rh-qs-repo-bootstrap
5. rh-qs-github-project-management
6. rh-qs-implementation-planner
7. rh-qs-backend-implementation
8. rh-qs-openshift-ai-integration
9. rh-qs-local-deployment
10. rh-qs-openshift-deployment
11. rh-qs-testing-validation
12. rh-qs-documentation-generator
13. rh-qs-quickstart-author
14. rh-qs-blog-writer
15. rh-qs-release-management
