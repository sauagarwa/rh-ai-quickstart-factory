---
name: rh-qs-architect
description: Transform a PRD into a technical design by mapping requirements to Red Hat AI features and ai-architecture-charts components. Use after rh-qs-discovery produces a PRD.
---

# rh-qs-architect

## Purpose

Read the PRD from rh-qs-discovery and produce a technical design document that maps requirements to concrete technologies, Red Hat OpenShift AI features, and ai-architecture-charts Helm subcharts.

## When to use

- A PRD exists (from rh-qs-discovery or user-provided)
- User asks "what components do I need?" or "how should I architect this?"
- Need to map requirements to ai-architecture-charts

## Prerequisites

- PRD document at `data/prds/<slug>.md` or in conversation context
- Familiarity with [ai-architecture-charts](https://github.com/rh-ai-quickstart/ai-architecture-charts)

## Workflow

### 1. Read the PRD

Parse the PRD for technology signals:
- AI capability → which charts
- Data needs → storage charts
- UI/API → frontend/backend decisions
- Scale/compliance → deployment configuration

### 2. Map to ai-architecture-charts

Available charts from https://rh-ai-quickstart.github.io/ai-architecture-charts:

| Chart | Use When PRD Says |
|-------|-------------------|
| `llama-stack` | Agents, tool use, RAG orchestration, multi-provider LLM, safety shields |
| `llm-service` | On-cluster model serving (vLLM), GPU inference, local models |
| `pgvector` | Vector embeddings, semantic search, RAG retrieval |
| `minio` | Document/file uploads, S3-compatible storage, data lake |
| `mcp-servers` | Agent tool calling, external API access, database queries from AI |
| `ingestion-pipeline` | Document chunking, embedding generation, multi-source ingestion |
| `configure-pipeline` | Jupyter notebooks, interactive RAG configuration |
| `model-registry` | Model versioning, A/B testing, lifecycle management |

### 3. Map to Red Hat OpenShift AI features

| RHOAI Feature | Maps To |
|---------------|---------|
| Model Serving (KServe) | `llm-service` chart with vLLM runtime |
| Data Science Pipelines | `ingestion-pipeline`, `configure-pipeline` |
| Workbenches | `configure-pipeline` chart (JupyterLab) |
| Model Registry | `model-registry` chart |
| TrustyAI | Llama Stack safety shields (Llama Guard) |
| Distributed Workloads | Custom configuration (Ray/Kueue) |

### 4. Present bill of materials

Tell the user explicitly what will be created:

```
Based on your PRD, I will create:

Components:
- [ ] React frontend (loan officer dashboard)
- [ ] FastAPI backend (document processing API)
- [ ] PostgreSQL database with pgvector (embeddings + application data)
- [ ] MinIO (PDF document storage)

AI Infrastructure (via ai-architecture-charts):
- [ ] Llama Stack (agent orchestration + RAG)
- [ ] llm-service (Llama-3.2-3B-Instruct on-cluster)
- [ ] ingestion-pipeline (PDF → embeddings)

Testing:
- [ ] pytest (API unit tests)
- [ ] vitest (UI component tests)
- [ ] playwright (E2E user flows)
- [ ] helm lint (chart validation)
```

### 5. Ask decision points

Present choices that aren't obvious from the PRD:

| Decision | Options |
|----------|---------|
| Llama Stack | Yes (agents/RAG orchestration) / No (direct API calls to LLM) |
| Model location | On-cluster (llm-service + GPU) / Remote endpoint (external vLLM or API) |
| Model size | 1B (fast, CPU-ok) / 3B (balanced) / 8B (quality) / 70B (enterprise, multi-GPU) |
| Vector DB | pgvector (default, PostgreSQL extension) / separate instance |
| Object storage | MinIO (if file uploads needed) / None |
| Safety shields | Llama Guard (content moderation) / None |

### 6. Generate architecture diagram

Produce a Mermaid diagram showing component relationships:

```mermaid
graph TB
    User[Loan Officer] --> UI[React Frontend]
    UI --> API[FastAPI Backend]
    API --> DB[(PostgreSQL + pgvector)]
    API --> LS[Llama Stack]
    LS --> LLM[llm-service / vLLM]
    LS --> PG[(pgvector - embeddings)]
    API --> MINIO[(MinIO - PDFs)]
    IP[Ingestion Pipeline] --> MINIO
    IP --> PG
```

### 7. Document technology decisions

Record the final design:

| Layer | Technology | Rationale |
|-------|-----------|-----------|
| Frontend | React 19 + TypeScript + Vite | Default stack |
| Backend | Python 3.12 + FastAPI + Pydantic v2 | Default stack |
| Database | PostgreSQL (SQLAlchemy 2 async + Alembic) | Default |
| Vector DB | pgvector | PRD requires RAG |
| LLM Orchestration | Llama Stack | PRD requires agents |
| Model Serving | llm-service (Llama-3.2-3B-Instruct) | User choice |
| Object Storage | MinIO | PRD requires file uploads |
| Monorepo | Turborepo + pnpm + uv | Default |
| Local Dev | compose.yml + podman-compose | Default |
| Deploy | Helm chart + ai-architecture-charts | Default |

### 8. Specify testing strategy

Based on components selected:

| Level | Tool | What to test |
|-------|------|--------------|
| Unit (Python) | pytest | API routes, schemas, services |
| Unit (TypeScript) | vitest | Components, hooks, utils |
| Integration | pytest + compose | API + DB + LLM together |
| E2E | playwright | Full user journey |
| Helm | helm lint + template | Chart renders cleanly |

### 9. Save output

Save design to `data/designs/<slug>.md` or present in conversation for approval.

## Technology defaults

Unless the PRD requires otherwise:

| Layer | Default |
|-------|---------|
| Frontend | React 19, TypeScript, Vite, TanStack Router/Query |
| Backend | Python 3.12+, FastAPI, Pydantic v2 |
| Database | PostgreSQL (SQLAlchemy 2 async + Alembic) |
| Vector DB | pgvector (PostgreSQL extension) |
| LLM Orchestration | Llama Stack (optional — ask user) |
| Model Serving | vLLM via llm-service |
| Monorepo | Turborepo, pnpm (Node), uv (Python) |
| Local Runtime | compose.yml + podman-compose |
| Containers | Containerfile per package (multi-stage, non-root) |
| Linting (Python) | ruff |
| Linting (TypeScript) | ESLint + Prettier |
| Testing (Python) | pytest + pytest-asyncio |
| Testing (TypeScript) | Vitest |
| Testing (E2E) | Playwright |

## What NOT to do

- Don't create the repository — that's rh-qs-scaffold
- Don't write code — that's rh-qs-implement
- Don't invent features not in the PRD
- Don't commit to GPU requirements without user confirmation

## Next step

Hand off to **rh-qs-scaffold** with the design document.
