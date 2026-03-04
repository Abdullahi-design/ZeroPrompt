---
name: database-ops
description: Database operations for PostgreSQL, MySQL, MongoDB, SQLite, or similar. Auto-loads when detecting migration files, ORM configs (Prisma, Drizzle, TypeORM, SQLAlchemy), or direct DB query patterns. Enforces safe migration practices and query hygiene.
allowed-tools: Read, Write, Bash, Grep, Glob
---

# Database Operations

## Migration Safety

- **ALWAYS show the migration diff before running.** Never auto-run migrations.
- Migrations must be reversible — include a `down` / `rollback` migration for every `up`.
- Never run migrations directly against production without explicit user instruction and confirmation.
- Before destructive schema changes (dropping columns/tables, changing types), prompt the user to confirm a recent backup exists.
- Review the generated SQL before executing — ORM-generated migrations can be surprising.
- Run migrations against a local/staging database first to verify they work.

## Query Safety

- **Always use parameterized queries.** Never string-interpolate user input into SQL.
  ```sql
  -- NEVER do this
  SELECT * FROM users WHERE id = '${userId}'

  -- ALWAYS do this
  SELECT * FROM users WHERE id = $1
  ```
- Use your ORM's query builder or prepared statements — never raw string concatenation.
- Limit result sets: always include `LIMIT` for queries that could return unbounded rows.
- Use transactions for operations that modify multiple rows/tables atomically.

## Index Strategy

- Add indexes for columns used in `WHERE`, `JOIN`, `ORDER BY`, and `GROUP BY` clauses.
- Composite indexes: put the most selective column first.
- Don't over-index — each index slows down writes. Index what you query.
- Check for missing indexes with `EXPLAIN ANALYZE` (PostgreSQL) or equivalent.
- Unique constraints are also indexes — use them for natural uniqueness (email, username).

## Connection Management

- **Never log connection strings.** They contain credentials.
- **Never commit connection strings to version control.** Use environment variables.
- Use connection pooling in production — don't open a new connection per request.
- Set connection timeouts to avoid hanging queries blocking the pool.
- Close connections/pools on application shutdown.

## Common ORM Commands

### Prisma
- `npx prisma migrate dev` — create and apply migration (development only)
- `npx prisma migrate deploy` — apply pending migrations (production) **← requires confirmation**
- `npx prisma db push` — push schema without migration file (prototyping only)
- `npx prisma generate` — regenerate client after schema change
- `npx prisma studio` — visual database browser

### Drizzle
- `npx drizzle-kit generate` — generate migration from schema
- `npx drizzle-kit migrate` — apply migrations **← requires confirmation**
- `npx drizzle-kit push` — push schema directly (prototyping)

### SQLAlchemy / Alembic
- `alembic revision --autogenerate -m "description"` — generate migration
- `alembic upgrade head` — apply all pending migrations **← requires confirmation**
- `alembic downgrade -1` — rollback last migration

### Sequelize
- `npx sequelize-cli db:migrate` — run pending migrations **← requires confirmation**
- `npx sequelize-cli db:migrate:undo` — rollback last migration
- `npx sequelize-cli migration:generate --name description` — create migration file

## Data Safety Checklist

Before any schema change:
1. Is there a recent backup? (Ask the user to confirm)
2. Is this migration reversible? (Include `down` migration)
3. Will this lock the table? (Large tables + `ALTER TABLE` = downtime risk)
4. Are there dependent services? (Other apps reading this table)
5. Has this been tested locally? (Run against dev database first)
