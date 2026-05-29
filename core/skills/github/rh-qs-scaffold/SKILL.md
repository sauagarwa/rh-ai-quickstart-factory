---
name: rh-qs-scaffold
description: Create a GitHub repository with CI/CD, branch protection, linting, testing frameworks, and project directory structure based on the architecture design. Use after rh-qs-architect produces a design document.
---

# rh-qs-scaffold

## Purpose

Take the architecture design and create a production-ready GitHub repository with proper CI/CD, code quality enforcement, and directory structure — before any application code is written.

## When to use

- Design document is approved from rh-qs-architect
- User asks to "create the repo" or "set up the project"
- Need a new quickstart repository with standard configuration

## Prerequisites

- Design document (from rh-qs-architect or user-provided)
- `gh` CLI authenticated (`gh auth status`)
- User has permissions to create repos under `rh-ai-quickstart` org (or personal account)

## Workflow

### 1. Create GitHub repository

```bash
gh repo create rh-ai-quickstart/<quickstart-slug> \
  --public \
  --description "<one-line from PRD>" \
  --clone
cd <quickstart-slug>
git checkout -b main
```

If the repo already exists, clone it and work from there.

### 2. Create directory structure

Based on the design document's component list:

```
<quickstart-name>/
├── .github/
│   ├── workflows/
│   │   ├── ci.yaml
│   │   ├── integration.yaml
│   │   └── deploy.yaml
│   ├── CODEOWNERS
│   └── pull_request_template.md
├── packages/
│   ├── api/                     # Always (FastAPI)
│   │   ├── src/
│   │   │   ├── __init__.py
│   │   │   ├── main.py
│   │   │   ├── routes/
│   │   │   ├── schemas/
│   │   │   └── services/
│   │   ├── tests/
│   │   │   ├── unit/
│   │   │   └── conftest.py
│   │   ├── Containerfile
│   │   ├── pyproject.toml
│   │   └── ruff.toml
│   ├── ui/                      # If design includes frontend
│   │   ├── src/
│   │   │   ├── App.tsx
│   │   │   ├── main.tsx
│   │   │   ├── components/
│   │   │   ├── routes/
│   │   │   └── hooks/
│   │   ├── tests/
│   │   ├── Containerfile
│   │   ├── package.json
│   │   ├── tsconfig.json
│   │   ├── vite.config.ts
│   │   └── eslint.config.js
│   ├── db/                      # If design includes database
│   │   ├── src/
│   │   │   ├── models/
│   │   │   └── connection.py
│   │   ├── alembic/
│   │   │   └── versions/
│   │   ├── alembic.ini
│   │   └── pyproject.toml
│   └── ingestion/               # If design includes RAG
│       ├── src/
│       ├── tests/
│       └── pyproject.toml
├── deploy/
│   └── helm/<slug>/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── _helpers.tpl
│           └── .gitkeep
├── tests/
│   ├── integration/
│   │   └── conftest.py
│   └── e2e/
│       └── playwright.config.ts
├── docs/
│   └── images/
├── compose.yml
├── Makefile
├── turbo.json
├── .env.example
├── .pre-commit-config.yaml
├── .gitignore
└── README.md                    # Placeholder until rh-qs-document
```

Only include packages that the design calls for. Do not create `packages/ui/` if the design says API-only.

### 3. Configure GitHub Actions

#### ci.yaml (runs on every PR)

```yaml
name: CI
on:
  pull_request:
    branches: [main]

jobs:
  lint-python:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'
      - run: pip install ruff
      - run: ruff check packages/api/
      - run: ruff format --check packages/api/

  lint-typescript:
    runs-on: ubuntu-latest
    if: ${{ hashFiles('packages/ui/package.json') != '' }}
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: pnpm
      - run: pnpm install --frozen-lockfile
      - run: pnpm --filter ui lint
      - run: pnpm --filter ui type-check

  unit-tests-api:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'
      - run: pip install -e "packages/api[test]"
      - run: pytest packages/api/tests/unit/ -v

  unit-tests-ui:
    runs-on: ubuntu-latest
    if: ${{ hashFiles('packages/ui/package.json') != '' }}
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: pnpm
      - run: pnpm install --frozen-lockfile
      - run: pnpm --filter ui test

  helm-lint:
    runs-on: ubuntu-latest
    if: ${{ hashFiles('deploy/helm/*/Chart.yaml') != '' }}
    steps:
      - uses: actions/checkout@v4
      - uses: azure/setup-helm@v4
      - run: helm lint deploy/helm/*/
```

#### integration.yaml (runs on merge to main)

```yaml
name: Integration Tests
on:
  push:
    branches: [main]

jobs:
  integration:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: pgvector/pgvector:pg16
        env:
          POSTGRES_PASSWORD: test
          POSTGRES_DB: test
        ports: ['5432:5432']
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'
      - run: pip install -e "packages/api[test]" -e "packages/db"
      - run: pytest tests/integration/ -v
        env:
          DATABASE_URL: postgresql://postgres:test@localhost:5432/test
```

#### deploy.yaml (manual trigger)

```yaml
name: Deploy
on:
  workflow_dispatch:
    inputs:
      namespace:
        description: 'OpenShift namespace'
        required: true

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: azure/setup-helm@v4
      - run: |
          helm dependency update deploy/helm/${{ github.event.repository.name }}
          helm upgrade --install ${{ github.event.repository.name }} \
            deploy/helm/${{ github.event.repository.name }} \
            -n ${{ github.event.inputs.namespace }}
```

### 4. Configure branch protection

```bash
gh api repos/rh-ai-quickstart/<slug>/branches/main/protection \
  --method PUT \
  --field required_status_checks='{"strict":true,"contexts":["lint-python","unit-tests-api","helm-lint"]}' \
  --field enforce_admins=false \
  --field required_pull_request_reviews='{"required_approving_review_count":1}' \
  --field restrictions=null
```

### 5. Configure linting

#### Python (ruff.toml)

```toml
line-length = 120
target-version = "py312"

[lint]
select = ["E", "F", "W", "I", "UP", "B", "SIM", "ASYNC"]

[format]
quote-style = "double"
indent-style = "space"
```

#### TypeScript (eslint.config.js)

```javascript
import eslint from '@eslint/js';
import tseslint from 'typescript-eslint';
import prettier from 'eslint-config-prettier';

export default tseslint.config(
  eslint.configs.recommended,
  ...tseslint.configs.strict,
  prettier,
  { rules: { '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }] } }
);
```

### 6. Configure testing frameworks

#### pytest (pyproject.toml section)

```toml
[project.optional-dependencies]
test = ["pytest>=8.0", "pytest-asyncio>=0.23", "httpx>=0.27"]

[tool.pytest.ini_options]
testpaths = ["tests"]
asyncio_mode = "auto"
```

#### vitest (vite.config.ts includes)

```typescript
/// <reference types="vitest" />
export default defineConfig({
  test: {
    globals: true,
    environment: 'jsdom',
    setupFiles: './tests/setup.ts',
  },
});
```

#### playwright (tests/e2e/playwright.config.ts)

```typescript
import { defineConfig } from '@playwright/test';
export default defineConfig({
  testDir: '.',
  use: { baseURL: process.env.BASE_URL || 'http://localhost:5173' },
  webServer: { command: 'make dev', reuseExistingServer: true },
});
```

### 7. Configure pre-commit

```yaml
# .pre-commit-config.yaml
repos:
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.8.0
    hooks:
      - id: ruff
        args: [--fix]
      - id: ruff-format
  - repo: https://github.com/pre-commit/mirrors-eslint
    rev: v9.0.0
    hooks:
      - id: eslint
        files: \.(ts|tsx)$
        additional_dependencies: ['typescript-eslint']
```

### 8. Create Makefile

```makefile
.DEFAULT_GOAL := help

help:
	@echo "Targets: setup, dev, lint, test, test-integration, test-e2e, deploy, undeploy"

setup:
	pnpm install
	pip install -e "packages/api[test]" -e "packages/db"
	pre-commit install

dev:
	podman-compose up --build

lint:
	ruff check packages/api/ packages/db/
	ruff format --check packages/api/ packages/db/
	pnpm --filter ui lint

test:
	pytest packages/api/tests/unit/ -v
	pnpm --filter ui test

test-integration:
	podman-compose -f compose.yml up -d postgres
	pytest tests/integration/ -v
	podman-compose down

test-e2e:
	pnpm exec playwright test

deploy:
	helm dependency update deploy/helm/$(notdir $(CURDIR))
	helm upgrade --install $(notdir $(CURDIR)) deploy/helm/$(notdir $(CURDIR))

undeploy:
	helm uninstall $(notdir $(CURDIR))
```

### 9. Create .env.example

Document all required environment variables:

```bash
# Database
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/quickstart

# API
API_HOST=0.0.0.0
API_PORT=8000

# UI
VITE_API_BASE_URL=http://localhost:8000

# LLM (if applicable)
LLAMA_STACK_URL=http://localhost:8321
LLAMA_STACK_MODEL=meta-llama/Llama-3.2-3B-Instruct

# Object Storage (if applicable)
MINIO_ENDPOINT=http://localhost:9000
MINIO_ACCESS_KEY=minioadmin
MINIO_SECRET_KEY=minioadmin

# Hugging Face (if on-cluster model serving)
HF_TOKEN=
```

### 10. Initial commit and push

```bash
git add .
git commit -m "feat: scaffold quickstart repository with CI/CD and project structure"
git push -u origin main
```

## What NOT to do

- Don't write application logic — that's rh-qs-implement
- Don't configure Helm subchart dependencies — that's rh-qs-deploy
- Don't write the full README — that's rh-qs-document
- Don't commit real secrets or tokens

## Next step

Hand off to **rh-qs-implement** with the repository ready for development.
