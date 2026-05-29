---
name: rh-qs-deploy
description: Wire ai-architecture-charts Helm subcharts, configure compose.yml for local dev, and create Containerfiles for deployment to OpenShift. Use after rh-qs-implement produces working code.
---

# rh-qs-deploy

## Purpose

Take working application code and produce all deployment artifacts: Helm chart with ai-architecture-charts dependencies, local compose.yml for podman, and Containerfiles for each package.

## When to use

- Application code passes `make lint && make test` from rh-qs-implement
- User asks to "set up deployment", "wire Helm", or "add Llama Stack"
- Need to configure ai-architecture-charts subcharts

## Prerequisites

- Working code in packages/ (from rh-qs-implement)
- Design document specifying which ai-architecture-charts to use
- `helm` CLI installed for validation

## Workflow

### 1. Configure Helm chart dependencies

In `deploy/helm/<slug>/Chart.yaml`, add dependencies from ai-architecture-charts:

```yaml
apiVersion: v2
name: <quickstart-slug>
version: 0.1.0
appVersion: "0.1.0"

dependencies:
  - name: llama-stack
    version: "0.7.3"
    repository: https://rh-ai-quickstart.github.io/ai-architecture-charts
    condition: llama-stack.enabled
  - name: llm-service
    version: "0.5.9"
    repository: https://rh-ai-quickstart.github.io/ai-architecture-charts
    condition: llm-service.enabled
  - name: pgvector
    version: "0.5.5"
    repository: https://rh-ai-quickstart.github.io/ai-architecture-charts
    condition: pgvector.enabled
  - name: minio
    version: "0.4.0"
    repository: https://rh-ai-quickstart.github.io/ai-architecture-charts
    condition: minio.enabled
  - name: ingestion-pipeline
    version: "0.2.18"
    repository: https://rh-ai-quickstart.github.io/ai-architecture-charts
    condition: ingestion-pipeline.enabled
  - name: mcp-servers
    version: "0.1.0"
    repository: https://rh-ai-quickstart.github.io/ai-architecture-charts
    condition: mcp-servers.enabled
```

**Only include charts the design calls for.** Remove unused entries.

### 2. Configure values.yaml

#### Model configuration (choose one)

**Path A — Remote LLM (no on-cluster GPU):**

```yaml
global:
  models:
    remote-llm:
      id: <model-id>
      url: https://<inference-endpoint>/v1
      apiToken: ""
      enabled: true

llm-service:
  enabled: false

llama-stack:
  enabled: true
  pgvector:
    enabled: true
```

**Path B — On-cluster model (GPU available):**

```yaml
global:
  models:
    llama-3-2-3b-instruct:
      id: meta-llama/Llama-3.2-3B-Instruct
      enabled: true
      tolerations:
        - key: "nvidia.com/gpu"
          operator: Exists
          effect: NoSchedule

llm-service:
  enabled: true
  secret:
    hf_token: ""
    enabled: true

llama-stack:
  enabled: true
  pgvector:
    enabled: true
```

**Available model keys** (from ai-architecture-charts):

| Key | Model ID |
|-----|----------|
| `llama-3-2-1b-instruct` | meta-llama/Llama-3.2-1B-Instruct |
| `llama-3-1-8b-instruct` | meta-llama/Llama-3.1-8B-Instruct |
| `llama-3-2-3b-instruct` | meta-llama/Llama-3.2-3B-Instruct |
| `llama-3-3-70b-instruct` | meta-llama/Llama-3.3-70B-Instruct |
| `llama-guard-3-1b` | meta-llama/Llama-Guard-3-1B |
| `llama-guard-3-8b` | meta-llama/Llama-Guard-3-8B |

#### Application services

```yaml
api:
  image:
    repository: quay.io/rh-ai-quickstart/<slug>-api
    tag: latest
  env:
    DATABASE_URL: postgresql://postgres:postgres@pgvector:5432/<slug>
    LLAMA_STACK_URL: http://llamastack:8321
    LLAMA_STACK_MODEL: meta-llama/Llama-3.2-3B-Instruct

ui:
  image:
    repository: quay.io/rh-ai-quickstart/<slug>-ui
    tag: latest
  env:
    VITE_API_BASE_URL: /api

pgvector:
  enabled: true
  secret:
    dbname: <slug>
  extraDatabases:
    - name: <slug>_vectors
      vectordb: true

minio:
  enabled: true  # only if file storage needed
  secret:
    user: minioadmin
    password: minioadmin
  sampleFileUpload:
    enabled: false
```

### 3. Create Helm templates

Minimal templates for the application's own Deployments/Services:

```
deploy/helm/<slug>/templates/
├── _helpers.tpl
├── api-deployment.yaml
├── api-service.yaml
├── ui-deployment.yaml       # if frontend
├── ui-service.yaml          # if frontend
├── ui-route.yaml            # OpenShift Route
├── api-route.yaml           # OpenShift Route
├── migration-job.yaml       # Alembic migration
└── secrets.yaml
```

### 4. Configure compose.yml (local dev)

```yaml
services:
  api:
    build:
      context: packages/api
      dockerfile: Containerfile
    ports:
      - "8000:8000"
    env_file: .env
    depends_on:
      postgres:
        condition: service_healthy

  ui:
    build:
      context: packages/ui
      dockerfile: Containerfile
    ports:
      - "5173:5173"
    environment:
      - VITE_API_BASE_URL=http://localhost:8000

  postgres:
    image: pgvector/pgvector:pg16
    environment:
      POSTGRES_DB: quickstart
      POSTGRES_PASSWORD: postgres
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      timeout: 5s
      retries: 5
    volumes:
      - pgdata:/var/lib/postgresql/data

  # Only if design includes MinIO
  minio:
    image: minio/minio
    command: server /data --console-address ":9001"
    ports:
      - "9000:9000"
      - "9001:9001"
    environment:
      MINIO_ROOT_USER: minioadmin
      MINIO_ROOT_PASSWORD: minioadmin

volumes:
  pgdata:
```

### 5. Create Containerfiles

**packages/api/Containerfile:**

```dockerfile
FROM python:3.12-slim AS builder
WORKDIR /app
COPY pyproject.toml .
RUN pip install --no-cache-dir .

FROM python:3.12-slim
WORKDIR /app
COPY --from=builder /usr/local/lib/python3.12/site-packages /usr/local/lib/python3.12/site-packages
COPY --from=builder /usr/local/bin /usr/local/bin
COPY src/ ./src/
USER 1001
EXPOSE 8000
CMD ["uvicorn", "src.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

**packages/ui/Containerfile:**

```dockerfile
FROM node:22-alpine AS builder
WORKDIR /app
RUN corepack enable pnpm
COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile
COPY . .
RUN pnpm build

FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
USER 1001
EXPOSE 5173
```

### 6. Update Makefile targets

Ensure these targets work:

```bash
make dev             # podman-compose up --build
make deploy          # helm dependency update + helm upgrade --install
make undeploy        # helm uninstall
```

### 7. Verify

```bash
helm dependency update deploy/helm/<slug>/
helm lint deploy/helm/<slug>/
helm template test deploy/helm/<slug>/ | grep -E 'llamastack|llm-service|pgvector|minio'
```

Locally:
```bash
make dev
curl http://localhost:8000/health
# UI at http://localhost:5173 (if applicable)
```

## Reference implementations

Study these for patterns:

| Repo | Pattern |
|------|---------|
| [ai-supply-chain-agent](https://github.com/rh-ai-quickstart/ai-supply-chain-agent) | llama-stack + llm-service + pgvector; local 1B model |
| [spending-transaction-monitor](https://github.com/rh-ai-quickstart/spending-transaction-monitor) | llama-stack with remote model; llm-service disabled |
| [RAG](https://github.com/rh-ai-quickstart/RAG) | Full stack: llama-stack, llm-service, pgvector, minio, ingestion-pipeline, MCP |

## What NOT to do

- Don't commit real API keys or HF tokens in values.yaml
- Don't run two pgvector instances for the same data
- Don't include charts the design doesn't call for
- Don't configure production resources/limits (keep defaults for demo)

## Next step

Hand off to **rh-qs-document** with deployment working (`make dev` + health check passing).
