---
name: rh-qs-document
description: Generate README.md and supporting documentation from a working quickstart implementation. Use after rh-qs-deploy produces a deployable application.
---

# rh-qs-document

## Purpose

Read the quickstart implementation and produce documentation that enables a newcomer to understand, deploy, and use the quickstart on Red Hat OpenShift AI.

## When to use

- Application is deployed and working (from rh-qs-deploy)
- Quickstart has no README or needs a full rewrite
- User asks to "write docs" or "generate the README"

## Prerequisites

- Working implementation with passing tests
- Deployment configuration (Helm chart, compose.yml)
- Architecture diagram (from rh-qs-architect phase, in docs/images/)

## Workflow

### 1. Explore the repository

Scan the implementation to gather facts:
- `packages/` — what components exist
- `deploy/helm/` — what charts are used, what's enabled in values.yaml
- `compose.yml` — local dev services
- `Makefile` — available targets
- `.env.example` — required environment variables
- `docs/images/` — existing diagrams

### 2. Generate README.md

Use this structure (skip optional sections that don't apply):

```markdown
# <Quickstart Name>

<One sentence: what this demonstrates.>

<Short paragraph (2-3 sentences): what the user achieves, what AI capabilities are shown, what platform it runs on.>

## Architecture

![Architecture Diagram](docs/images/architecture.png)

### Components

| Component | Technology | Purpose |
|-----------|-----------|---------|
| Frontend | React + TypeScript | ... |
| Backend API | FastAPI | ... |
| Database | PostgreSQL + pgvector | ... |
| LLM Orchestration | Llama Stack | ... |
| Model Serving | vLLM (llm-service) | ... |

## Requirements

### Hardware
- OpenShift cluster with X nodes
- GPU: <model> (if applicable, specify count)
- Storage: X GB persistent volume

### Software
- OpenShift AI 3.4+
- Helm 3.x
- `oc` CLI authenticated to cluster
- Hugging Face token (if gated model)

### Local Development
- Python 3.12+
- Node.js 22+ with pnpm
- Podman + podman-compose

## Quick Start (Local)

```bash
git clone https://github.com/rh-ai-quickstart/<slug>.git
cd <slug>
cp .env.example .env
# Edit .env with your values
make setup
make dev
# API: http://localhost:8000/docs
# UI: http://localhost:5173
```

## Deploy to OpenShift

### Prerequisites
```bash
oc login <cluster-url>
oc new-project <namespace>
```

### Install
```bash
helm dependency update deploy/helm/<slug>
helm install <slug> deploy/helm/<slug> \
  -n <namespace> \
  -f deploy/helm/<slug>/values.yaml \
  --set llm-service.secret.hf_token=$HF_TOKEN
```

### Verify
```bash
oc get pods -n <namespace>
curl $(oc get route <slug>-api -o jsonpath='{.spec.host}')/health
```

## Delete / Cleanup

```bash
helm uninstall <slug> -n <namespace>
oc delete project <namespace>
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| DATABASE_URL | PostgreSQL connection string | postgresql://... |
| LLAMA_STACK_URL | Llama Stack endpoint | http://llamastack:8321 |
| ... | ... | ... |

## Development

```bash
make setup           # Install dependencies
make dev             # Start all services locally
make lint            # Run linters
make test            # Run unit tests
make test-integration # Run integration tests
```

## License

Apache-2.0

## Tags

`<industry>` `<technology>` `openshift-ai` `llama-stack` `rag`
```

### 3. Save architecture diagram

If a Mermaid diagram was generated in the architect phase, render it and save to `docs/images/architecture.png` (or keep as `.md` with Mermaid code block for GitHub rendering).

### 4. Validate documentation

Every command documented must:
- Actually exist in the Makefile or be runnable
- Use the correct paths and file names from the repo
- Not reference versions or features that don't exist

Do NOT:
- Invent hardware requirements without evidence
- Document features that weren't implemented
- Use generic placeholder text ("TODO", "TBD")

## README structure rules

| Section | Required | Notes |
|---------|----------|-------|
| Title + description | Yes | Keep title under 60 chars |
| Architecture diagram | Yes | From docs/images/ or inline Mermaid |
| Components table | Yes | What runs, what technology |
| Requirements | Yes | Be specific (GPU model, RHOAI version) |
| Quick Start (Local) | Yes | Copy-paste runnable |
| Deploy to OpenShift | Yes | Step-by-step with actual commands |
| Delete / Cleanup | Yes | Users need to clean up |
| Environment Variables | Yes | Document everything in .env.example |
| Development | Yes | How to contribute/modify |
| Tags | Optional | For catalog discovery |

## What NOT to do

- Don't write deep code walkthroughs (this isn't a tutorial)
- Don't document implementation internals
- Don't include large code dumps
- Don't use "GPU" generically — specify the model or say "any NVIDIA GPU"
- Don't create PR or blog — that's rh-qs-ship

## Next step

Hand off to **rh-qs-ship** with README.md complete and validated.
