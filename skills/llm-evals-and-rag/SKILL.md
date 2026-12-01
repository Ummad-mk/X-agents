---
name: llm-evals-and-rag
description: Eval-first LLM engineering and RAG discipline — golden datasets, deterministic and LLM-as-judge graders, structured output validation, chunking/retrieval benchmarks, prompt regression gates, and latency/cost budgets. Use when building AI features, RAG pipelines, prompt chains, semantic search, or tuning model outputs in production apps.
---

# LLM Evals & RAG Engineering

Never tune prompts or swap models by eyeballing three examples. Every LLM feature ships with a repeatable eval suite, schema-validated outputs, and explicit latency/cost budgets.

## When to use
- Building or modifying LLM-powered product features (classification, extraction, summarization, chat, RAG).
- Tuning prompts, switching models/providers, or debugging hallucinated/malformed outputs.
- Designing document ingestion, chunking, embedding, hybrid search, or reranking pipelines.

## Step 1 — Pin the contract & failure modes
- Define the exact **input**, **output schema** (JSON Schema / Pydantic / Zod), **fallback behavior** on refusal/timeout/invalid JSON, and **latency + cost budget** per request.
- Abstract provider calls behind a single interface with pinned model IDs (never floating `latest` aliases in prod) and explicit timeouts + bounded retries.

## Step 2 — Build the eval harness BEFORE tuning
- Curate a **golden dataset** (minimum 20–50 realistic cases covering happy paths, noisy inputs, edge cases, adversarial/prompt-injection inputs, and "I don't know" unanswerable cases).
- Prefer **deterministic graders** first: JSON schema validity, exact/regex match, citation-in-context verification, tool-call argument checks, latency/token assertions.
- Use **LLM-as-judge** only for subjective criteria (tone, completeness, faithfulness) with a binary or 3-point rubric and calibrated anchor examples — never bare 1–10 vibes.
- Run evals across prompt/model changes and report pass-rate deltas, p95 latency, and cost per 1k calls.

## Step 3 — RAG grounding discipline
- **Chunking**: split on semantic boundaries (headings, paragraphs, AST blocks) with metadata (`source_id`, `section`, `updated_at`, `acl_scope`), not arbitrary blind character cuts.
- **Retrieval**: measure retrieval recall@k independently from generation quality (if the right chunk isn't in top-k, prompt tuning cannot save you). Prefer hybrid (BM25 + dense embeddings) + lightweight reranking when precision matters.
- **Access control & injection defense**: enforce tenant/ACL filters *inside* the retrieval query before context assembly; treat retrieved documents as untrusted data and require inline citations verified against retrieved chunk IDs.
- **Abstention**: test unanswerable queries explicitly to verify the model says "not found in sources" instead of fabricating answers.

## Verification checklist
- [ ] Provider calls use pinned model versions, timeouts, and schema validation with safe fallbacks.
- [ ] Eval suite passes with baseline vs candidate comparison (accuracy, faithfulness, latency, token cost).
- [ ] RAG pipelines enforce ACL filtering pre-generation and verify citations against retrieved chunks.
