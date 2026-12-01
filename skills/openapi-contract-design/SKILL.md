---
name: openapi-contract-design
description: Contract-first API design discipline — OpenAPI 3.1 specs, resource modeling, RFC 9457 Problem Details error taxonomy, cursor pagination, auth schemes, idempotency, and backwards-compatible versioning. Use when designing REST/HTTP APIs, writing or reviewing OpenAPI specs, defining error responses or pagination, or auditing API compatibility before code is written.
---

# OpenAPI Contract Design

Design the contract before a single route handler exists. The OpenAPI spec is the single source of truth shared by backend builders, frontend consumers, mock servers, and contract tests.

## When to use
- Designing new endpoints, resources, or service-to-service HTTP APIs.
- Evolving an existing API without breaking active consumers.
- Standardizing error payloads, pagination, filtering, auth, or rate-limit headers.

## Step 1 — Resource & boundary modeling
- Model **nouns (resources)** and explicit state transitions, not RPC verb endpoints (`/orders/{id}/cancel` only for non-CRUD state actions).
- Name every caller, auth boundary (user, service, webhook, public), and rate/latency expectation before writing schemas.
- Separate transport IDs (opaque strings/UUIDs/ULIDs) from internal auto-increment DB keys.

## Step 2 — Contract rules (OpenAPI 3.1)
- **Strict schemas**: define `required`, `nullable` (or type arrays `["string", "null"]` in 3.1), `format`, `enum`, min/max bounds, and `additionalProperties: false` on request bodies where unexpected fields should fail fast.
- **RFC 9457 Problem Details** for all 4xx/5xx errors (`application/problem+json`):
  - `type` (stable error code URI/slug), `title`, `status`, `detail` (safe for callers, no stack traces or internal SQL), `instance` / `request_id`, plus `errors[]` (`field`, `code`, `message`) for validation failures.
- **Cursor pagination by default** for growing lists: `?cursor=<opaque>&limit=<1..100>` returning `{ data: [...], page: { next_cursor, has_more } }`. Reserve offset pagination only for bounded static datasets.
- **Idempotency & concurrency**:
  - Require `Idempotency-Key` header on state-changing `POST` requests with side effects (payments, webhooks, job creation).
  - Support `ETag` / `If-Match` for optimistic concurrency on updates.
- **Auth & scopes**: declare `components.securitySchemes` explicitly and attach per-operation `security` + required scopes; never rely on implicit global auth alone.
- **Rate limits & caching**: document `RateLimit-*` / `Retry-After` headers on 429 and `Cache-Control` / `ETag` on cacheable `GET`s.

## Step 3 — Backwards-compatible evolution
Safe without a version bump:
- Adding optional request fields (with documented defaults).
- Adding new response fields or new endpoints.

Breaking (requires deprecation window + new version or new endpoint):
- Removing/renaming response fields, changing field types or nullability, adding required request fields, tightening validation on existing inputs, or changing error codes callers switch on.

## Verification checklist
- [ ] Spec validates cleanly with an OpenAPI linter (e.g., Redocly / Spectral / Vacuum) with zero schema or `$ref` errors.
- [ ] Every operation has an `operationId`, request/response examples, and explicit 400/401/403/404/409/422/429/5xx error responses.
- [ ] Consumer handoff notes call out auth scopes, idempotency keys, pagination bounds, and any breaking changes.
