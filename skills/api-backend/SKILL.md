---
name: api-backend
description: Backend API development with Node.js, Express, Fastify, Python (FastAPI/Django/Flask), Go, or similar. Auto-loads when detecting server entry points, route files, or API-specific patterns. Covers routing, middleware, auth, validation, and error handling.
allowed-tools: Read, Write, Bash, Grep, Glob
---

# API Backend Development

## RESTful Conventions

- Use nouns for resources, not verbs: `/users`, not `/getUsers`.
- HTTP methods map to actions: `GET` (read), `POST` (create), `PUT/PATCH` (update), `DELETE` (remove).
- Use proper status codes: `200` success, `201` created, `400` bad request, `401` unauthorized, `403` forbidden, `404` not found, `422` validation error, `500` server error.
- Version APIs in the URL (`/api/v1/`) or via headers — pick one and be consistent.
- Use plural resource names: `/users/:id`, not `/user/:id`.

## Input Validation

- **Always validate at the boundary** — every route handler must validate its input before processing.
- Use a schema validation library (Zod, Joi, Pydantic, marshmallow) — never hand-roll validation.
- Validate: required fields, types, string lengths, numeric ranges, enum values.
- Sanitize user input that will be rendered as HTML to prevent XSS.
- Never trust `Content-Type` headers alone — validate the actual body structure.

## Authentication & Authorization

- **Never log tokens, passwords, or API keys.** Not even in debug mode.
- Store passwords with bcrypt/argon2 — never plain text, never MD5/SHA alone.
- JWT: set reasonable expiry, validate signature on every request, store refresh tokens securely.
- API keys: treat as secrets. Transmit via headers, never in URLs (they end up in logs).
- Implement authorization checks at the route level — don't rely on frontend hiding UI elements.
- Use middleware/decorators for auth — don't repeat auth logic in every handler.

## Error Handling

- Return structured error responses with consistent shape:
  ```json
  { "error": { "code": "VALIDATION_ERROR", "message": "Email is required" } }
  ```
- **Never expose stack traces in production.** Log them server-side, return a generic message to clients.
- Catch all unhandled errors with a global error handler middleware.
- Distinguish between client errors (4xx — user's fault) and server errors (5xx — our fault).
- Log errors with enough context to debug: request ID, user ID, input that caused the error.

## Environment & Secrets

- Use `.env` files for local development — never hardcode secrets in source code.
- Access env vars through a config module that validates all required vars exist at startup.
- Different configs for `development`, `test`, `production` — never reuse production secrets locally.
- Never commit `.env` files. Ensure `.gitignore` includes them.

## Testing

- **Unit test business logic** (services, utils, models) in isolation.
- **Integration test routes** with a test client — verify status codes, response shapes, auth behavior.
- Use factories/fixtures for test data — don't hardcode test objects everywhere.
- Test error paths, not just happy paths: invalid input, unauthorized access, not found.
- Mock external services (payment APIs, email, etc.) — never call real external services in tests.

## Project Structure

Prefer a layered architecture:
```
routes/     → HTTP handling, input parsing, response formatting
services/   → Business logic, orchestration
models/     → Data access, database queries
middleware/ → Auth, logging, error handling, validation
utils/      → Shared helpers
```
Keep routes thin — they parse input, call a service, and format the response. Business logic lives in services.
