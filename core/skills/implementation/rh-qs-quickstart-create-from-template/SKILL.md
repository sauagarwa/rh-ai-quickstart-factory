---
name: rh-qs-quickstart-create-from-template
description: Scaffolds and implements a new AI Quickstart codebase from an agreed functional description using ai-quickstart-template monorepo patterns (FastAPI, React/Vite, PostgreSQL, Helm, Llama Stack). Use when no quickstart code exists yet, when bootstrapping from the template, or when the user explicitly asks to create a quickstart from a description.
---

# rh-qs-quickstart-create-from-template

## Purpose

Read an agreed functional description and produce a **simple, working** quickstart application by extending patterns from [ai-quickstart-template](https://github.com/rh-ai-quickstart/ai-quickstart-template). Favor a thin vertical slice over feature breadth.

## When to use

- No application code exists for the quickstart yet (README-only or empty repo)
- User explicitly asks to scaffold or implement from the template

Do **not** use for README-only work (use `rh-qs-quickstart-create-readme`) or small patches to an existing implementation.

## Prerequisites (description gate)

Before designing or coding, confirm the description includes:

| Topic | Required detail |
|-------|-----------------|
| Use case | What the user demonstrates in one sentence |
| User flow | Primary actions (e.g. upload doc → ask question → see answer) |
| AI touchpoint | Model serving approach (OpenShift AI inference, external API, etc.) if any |
| Data | What is stored, ingested, or ephemeral |
| Deploy target | OpenShift / OpenShift AI; namespace assumptions if known |
| Optional UI | Whether a browser UI is required or API-only is acceptable |

If anything critical is missing, ask targeted questions. Do not invent GPU models, OpenShift AI versions, or compliance claims.

## Technology choices

Use this stack unless the description clearly requires something else:

| Layer | Default stack |
|-------|----------------|
| API | Python 3.12+, FastAPI, Pydantic v2, pytest |
| UI | TypeScript, React 19, Vite, TanStack Router/Query, Vitest, ESLint |
| Database | PostgreSQL; SQLAlchemy 2 async + Alembic in `packages/db` |
| Vector / RAG DB | PostgreSQL with **pgvector** when retrieval is required as well ass llamastack |
| Monorepo | Turborepo; `pnpm` for Node packages, `uv` for Python packages |
| Local runtime | `compose.yml` + **podman-compose** (not Docker) |
| Containers | `Containerfile` per deployable package (`packages/api`, `packages/ui`, ingestion if any) |
| OpenShift deploy | Helm chart under `deploy/helm/<quickstart-name>/` |
| Platform Helm charts | [ai-architecture-charts](https://github.com/rh-ai-quickstart/ai-architecture-charts) for LLM service, pipeline server, MinIO, pgvector, etc. |
|
 Ingestion (if RAG only) | Separate package or job (e.g. `packages/ingestion/`) that chunks, embeds, and writes to pgvector |
| Helm | Deployment config for deploying in openshift. Use https://github.com/rh-ai-quickstart/ai-architecture-charts|


See [template-layout.md](./references/template-layout.md) for directory layout and naming.

## Workflow

Copy and track progress:

```
- [ ] 1. Validate description
- [ ] 2. Design components (include/exclude matrix)
- [ ] 3. Scaffold from template
- [ ] 4. Implement minimal vertical slice
- [ ] 5. Wire deploy (Helm + charts)
- [ ] 6. Run quality gates
- [ ] 7. Hand off README (optional skill)
```

### 1. Validate description

Apply the prerequisites table. Summarize scope in 3–5 bullets for user confirmation when ambiguity is high.

### 2. Design components

Decide which packages to include:

| Component | Include when |
|-----------|----------------|
| `packages/api` | Always (unless pure static demo with no backend—rare) |
| `packages/ui` | User-facing browser experience |
| `packages/db` | Persistent or relational data |
| `packages/ingestion` | RAG: documents must be loaded into vector store |
| Helm via ai-architecture-charts deps | Hosted LLM, object storage, or pipeline server on cluster, llamastack, llm service, model registry, mcp servers |

Record decisions in a short design note (in chat or issue comment)—not necessarily a repo file.

### 3. Scaffold from template

1. Start from [ai-quickstart-template](https://github.com/rh-ai-quickstart/ai-quickstart-template) (clone or use as upstream).
2. If `packages/` is empty, restore the monorepo scaffold from git history: commit `2e6d181` (`feat: add full monorepo template with UI, API, and DB packages`) or the latest template release that includes `packages/`, `deploy/helm/`, `Makefile`, and `compose.yml`.
3. **Rename** all `ai-quickstart-template` identifiers to the new quickstart slug (chart name, compose service names, image repos, DB name, Makefile targets).
4. Copy `.env.example` → `.env` locally only; never commit secrets.
5. Remove unused packages from turbo pipeline and Helm `values.yaml` (e.g. disable `ui` if API-only).

### 4. Implement minimal vertical slice

Build the **smallest path** that proves the use case end-to-end:

- **API**: health route first, then domain routes; Pydantic schemas in `src/schemas/`; tests in `tests/`.
- **DB**: models in `packages/db`, one Alembic migration; API imports `db` package—no duplicate models.
- **UI**: one primary route calling the API via `VITE_API_BASE_URL`; loading and error states; Vitest for critical hooks/components.
- **RAG ingestion**: idempotent job or CLI; clear input location (sample data under `data/` only if documented in README later); write embeddings to pgvector.
- **Do not** add Storybook stories, extra CRUD, or admin UIs unless required by the description.

Match conventions in `.claude/rules/` or `.cursor/rules/` when present in the scaffold.

### 5. Wire deploy

1. **Helm app chart** (`deploy/helm/<slug>/`): Deployments/Services/Routes for api, ui, db; migration Job; Secrets via values (document keys in `.env.example`).
2. **ai-architecture-charts**: Add subchart dependencies or documented `helm install` steps for LLM/pgvector/MinIO—only what the design needs. Pin chart versions in `Chart.yaml`.
3. **Containerfiles**: Multi-stage builds; non-root user where the template does; images tagged for `quay.io/<org>/<slug>-api` and `-ui`.
4. **Makefile**: `make setup`, `make dev`, `make test`, `make deploy` / `make undeploy` must work on a clean machine with podman and pnpm.

### 6. Quality gates

Run before declaring done:

```bash
make lint
make test
make helm-lint    # if target exists
```

Additionally verify:

- No committed `venv/`, `node_modules/`, `__pycache__/`, or `.env`
- Health endpoints respond locally (`make dev` + curl or UI)
- Helm templates render with example values (`make helm-template` or `helm template`)
- Rename sweep: no leftover `ai-quickstart-template` strings except links to the upstream template repo

### 7. Hand off README

When code matches the agreed scope, run **`rh-qs-quickstart-create-readme`** to author `README.md` from the implementation. Do not duplicate full README work in this skill.

## What to include

- **API**: FastAPI app, OpenAPI at `/docs`, `/health`, domain routes, pytest coverage for happy path
- **UI**: Vite app, env-based API URL, primary user journey, Vitest for critical logic
- **DB**: Alembic migrations, async SQLAlchemy, connection via `DATABASE_URL`
- **Ingestion** (if RAG): Embeddings pipeline, sample ingest path, pgvector schema
- **Helm chart**: Values for images, secrets, routes, resources; enable/disable per component
- **Containerfiles**: API, UI, and ingestion images as needed
- **Root tooling**: `Makefile`, `compose.yml`, `turbo.json`, `.env.example`, `.gitignore`
- **`docs/images/`**: Placeholder or real architecture diagram asset when design is stable

## What not to include

- Random documents, slide decks, or unrelated markdown in the repo root
- Committed virtualenvs, `node_modules`, or caches
- Real secrets, tokens, or production credentials
- Features not in the agreed description (“nice to have” scope creep)
- Deep framework tutorials in source comments

## Audience

Implement for operators and developers who will deploy on **Red Hat OpenShift AI**. Prefer podman/openshift terminology in scripts and docs. Keep local dev paths simple (`make setup`, `make dev`).

## References

- [Monorepo layout and commands](./references/template-layout.md)
- [Pre-build design checklist](./references/design-checklist.md)
- [ai-quickstart-template](https://github.com/rh-ai-quickstart/ai-quickstart-template)
- [ai-architecture-charts](https://github.com/rh-ai-quickstart/ai-architecture-charts)
- README authoring: `rh-qs-quickstart-create-readme` skill
