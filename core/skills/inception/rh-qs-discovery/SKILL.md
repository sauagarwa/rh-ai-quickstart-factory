---
name: rh-qs-discovery
description: Interview the user to solidify a quickstart idea into a structured Product Requirements Document (PRD). Use when the user has a new idea, uploads a document with concepts, or says hello with no context.
---

# rh-qs-discovery

## Purpose

Take a vague idea ("I want to build a mortgage processing quickstart") and turn it into a concrete, actionable PRD through structured interview questions. Also handles users who type "hello" with no direction — guide them through what's possible.

## When to use

- User says "I want to build X" or "I have an idea for a quickstart"
- User uploads a document with concepts/notes and wants to formalize them
- User says "hello" and the factory guides them from scratch
- Backlog issue exists but needs fleshing out before development

## Workflow

### 1. Accept input

The user may provide:
- A one-liner idea ("mortgage application processing")
- An uploaded document (meeting notes, design doc, slide deck)
- A backlog issue number (fetch with `rh-qs-gh-backlog-reader --issue N`)
- Nothing (guide them through options)

If the user has no idea, show what's possible:
- "What industry are you targeting? (healthcare, finance, supply chain, retail...)"
- "What AI capability interests you? (RAG, agents, classification, generation, vision...)"
- Show examples from existing quickstarts for inspiration

### 2. Structured interview

Ask questions to fill gaps. Not all questions apply to every quickstart — skip what's already clear from the input.

| Topic | Questions |
|-------|-----------|
| **Use case** | What problem does this solve? In one sentence, what does a user accomplish? |
| **Target user** | Who uses this? (developer, data scientist, business analyst, end-user) |
| **User flow** | What's the primary interaction? (upload → process → display? chat? dashboard?) |
| **AI capability** | What AI is central? (text generation, RAG, agents with tools, classification, vision, embeddings) |
| **Data** | What data does it work with? (documents, transactions, images, streams, structured DB) |
| **Storage** | Does it need persistent storage? What kind? (relational, vector, object/files, ephemeral) |
| **LLM approach** | On-cluster model serving or remote API? Safety/guardrails needed? |
| **UI** | Browser UI required or API-only acceptable? Chat interface? Dashboard? |
| **Scale** | Single-user demo or multi-tenant? Approximate data volume? |
| **Compliance** | Any regulatory requirements? (HIPAA, PCI, fair lending, data residency) |
| **Deploy** | OpenShift AI only? Also needs local dev story with podman? |

### 3. Validate and confirm

Summarize findings in 5-7 bullets. Ask the user: "Does this capture your intent? Anything to add or change?"

### 4. Generate PRD

Produce a structured PRD document:

```markdown
# PRD: <Quickstart Name>

## Summary
One paragraph describing what this quickstart demonstrates.

## Use Case
- Problem statement
- Target user persona
- Business value

## User Flows
1. Primary flow (step by step)
2. Secondary flows (if any)

## AI Touchpoints
- Model type and capability
- LLM approach: on-cluster (llm-service) or remote endpoint
- RAG: yes/no (if yes: data sources, embedding strategy)
- Agents: yes/no (if yes: tools needed)
- Safety: guardrails/shields needed?

## Data Model
- What's stored permanently
- What's ephemeral
- Vector embeddings (if RAG)
- File storage needs

## Technology Signals
- Frontend: needed (React) / not needed
- Backend: FastAPI (default)
- Database: PostgreSQL + pgvector (if RAG)
- Object storage: MinIO (if file uploads)
- LLM orchestration: Llama Stack (if agents/RAG)

## Constraints
- Hardware requirements (GPU model/count if applicable)
- Compliance considerations
- Performance targets

## Open Questions
- Items needing further clarification
```

### 5. Save output

Save to `data/prds/<quickstart-slug>.md`

## What NOT to do

- Don't invent requirements the user didn't express
- Don't assume GPU availability without asking
- Don't decide technology choices — that's the architect skill's job
- Don't start coding or scaffolding — just produce the PRD

## Next step

Hand off to **rh-qs-architect** with the PRD path.
