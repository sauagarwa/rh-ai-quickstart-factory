---
name: rh-qs-implement
description: Build the minimal vertical slice of a quickstart application (FastAPI backend, React frontend, database, RAG pipeline) from the scaffolded repository. Use after rh-qs-scaffold creates the repo structure.
---

# rh-qs-implement

## Purpose

Take a scaffolded repository and build the **smallest working path** that proves the quickstart's use case end-to-end. Favor a thin vertical slice over feature breadth.

## When to use

- Repository scaffold exists from rh-qs-scaffold (or user has a partially built repo)
- Design document specifies what components to build
- User asks to "implement", "build", or "code" the quickstart

## Prerequisites

- Scaffolded repo with CI/CD, linting, and testing configured
- Design document (from rh-qs-architect) specifying components and architecture
- PRD (from rh-qs-discovery) specifying user flows

## Technology stack

| Layer | Default | Override when |
|-------|---------|--------------|
| Backend | Python 3.12+, FastAPI, Pydantic v2, async SQLAlchemy 2 | Design specifies otherwise |
| Frontend | React 19, TypeScript, Vite, TanStack Router/Query | Design says API-only |
| Database | PostgreSQL via packages/db + Alembic | Design specifies otherwise |
| Vector DB | pgvector (PostgreSQL extension) | Design specifies standalone or different DB |
| LLM Client | Llama Stack Python SDK or direct HTTP | Design says no Llama Stack |
| Monorepo | Turborepo, pnpm (Node), uv (Python) | - |

## Workflow

### 1. Review scope

Read the design document and PRD. Identify the minimum set of features for a working demo:
- One primary user flow (the "happy path")
- Essential API endpoints for that flow
- Minimal UI showing the result (if frontend is in scope)
- Database schema to support the flow

Do NOT build secondary flows, admin panels, or nice-to-haves.

### 2. Implement backend (packages/api/)

```
packages/api/src/
├── main.py              # FastAPI app, CORS, lifespan
├── config.py            # Pydantic Settings (reads from env)
├── routes/
│   ├── __init__.py
│   ├── health.py        # GET /health
│   └── <domain>.py      # Domain routes from user flow
├── schemas/
│   └── <domain>.py      # Pydantic request/response models
├── services/
│   └── <domain>.py      # Business logic (calls DB, LLM, etc.)
└── dependencies.py      # FastAPI Depends (DB session, LLM client)
```

**Order of implementation:**
1. `GET /health` — always first, proves the API runs
2. Pydantic schemas for the primary flow's request/response
3. Service layer with business logic
4. Route handler connecting schema → service → response
5. Tests for the happy path

**Patterns:**
- Use `async def` for all route handlers
- Database via `AsyncSession` from packages/db
- LLM calls via Llama Stack SDK (`llama_stack_client`) or `httpx` to remote endpoint
- File uploads via `UploadFile` → MinIO via `boto3`/`aioboto3`

### 3. Implement database (packages/db/)

```
packages/db/src/
├── __init__.py
├── connection.py        # async engine + session factory
├── models/
│   ├── __init__.py
│   └── <domain>.py      # SQLAlchemy models
└── alembic/
    └── versions/
        └── 001_initial.py
```

- Define models using SQLAlchemy 2.0 `DeclarativeBase`
- Use `mapped_column()` with type annotations
- For pgvector: `from pgvector.sqlalchemy import Vector`
- Create one Alembic migration for the initial schema
- Export session factory for use in API dependency injection

### 4. Implement frontend (packages/ui/)

Only if design includes a browser UI.

```
packages/ui/src/
├── main.tsx
├── App.tsx
├── routes/
│   └── index.tsx        # Primary route (the main user flow)
├── components/
│   ├── Layout.tsx
│   └── <domain>/        # Domain-specific components
├── hooks/
│   └── use<Domain>.ts   # TanStack Query hooks for API calls
└── lib/
    └── api.ts           # API client (fetch wrapper)
```

**Patterns:**
- API URL from `import.meta.env.VITE_API_BASE_URL`
- TanStack Query for server state (`useQuery`, `useMutation`)
- TanStack Router for routing (file-based or explicit)
- Loading states and error boundaries
- Minimal styling (CSS modules or Tailwind — pick one, don't overthink)

### 5. Implement RAG ingestion (packages/ingestion/) — if applicable

Only if design includes RAG:

```
packages/ingestion/src/
├── __init__.py
├── main.py              # CLI entry point or FastAPI job
├── chunker.py           # Document → chunks
├── embedder.py          # Chunks → embeddings (via Llama Stack or direct)
└── loader.py            # Embeddings → pgvector
```

- Make ingestion idempotent (re-running doesn't duplicate data)
- Support at least one source type from PRD (PDF, URL, or S3)
- Store sample data in `data/sample/` for demo purposes (small files only)

### 6. Write tests

For every component implemented:

**API unit tests (packages/api/tests/unit/):**
```python
async def test_health(client):
    response = await client.get("/health")
    assert response.status_code == 200

async def test_primary_flow(client, mock_llm):
    response = await client.post("/api/v1/<domain>", json={...})
    assert response.status_code == 200
    assert "expected_field" in response.json()
```

**UI tests (packages/ui/tests/):**
```typescript
describe('PrimaryComponent', () => {
  it('renders loading state', () => { ... });
  it('displays results from API', async () => { ... });
});
```

Mock external services (LLM, MinIO) in unit tests. Use real services in integration tests.

### 7. Verify quality gates

Before declaring done:

```bash
make lint          # ruff + eslint pass
make test          # pytest + vitest pass
```

Additionally check:
- No committed `venv/`, `node_modules/`, `__pycache__/`, or `.env`
- Health endpoint responds: `curl http://localhost:8000/health`
- UI renders (if applicable): open `http://localhost:5173`
- No leftover template placeholder strings

## What to include

- API: FastAPI app, OpenAPI at `/docs`, `/health`, domain routes, pytest coverage for happy path
- UI: Vite app, env-based API URL, primary user journey, vitest for critical logic
- DB: Alembic migrations, async SQLAlchemy, connection via `DATABASE_URL`
- Ingestion (if RAG): embeddings pipeline, sample ingest path, pgvector schema
- Root: update `compose.yml` services to include the app containers

## What NOT to include

- Features not in the PRD
- Admin panels, CRUD for everything, extra routes
- Deep framework tutorials in code comments
- Storybook, extra documentation, or demo scripts
- Helm chart wiring (that's rh-qs-deploy)

## References

- [ai-quickstart-template](https://github.com/rh-ai-quickstart/ai-quickstart-template) — monorepo patterns
- [template-layout.md](./references/template-layout.md) — directory conventions (if present)

## Next step

Hand off to **rh-qs-deploy** with working code (`make lint && make test` passing).
