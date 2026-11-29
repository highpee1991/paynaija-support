# PayNaija Support Desk

A small three-tier support ticket tracker: React (Vite) frontend, Node.js/
Express API, PostgreSQL database. Built to satisfy the DevOps capstone's
three-tier, env-var-driven, health-checked reference app requirements.

## Architecture

- **Presentation tier** — React app built with Vite, served by Nginx.
  Lists tickets, lets a user create new ones and change ticket status.
- **Application tier** — Node.js/Express REST API. Owns all database
  access; the frontend never talks to the database directly.
- **Data tier** — PostgreSQL. The backend creates its `tickets` table on
  startup, so there is no manual schema step.

## Why it's built this way

- **Frontend config is runtime, not build-time.** The frontend reads the
  backend's URL from an `API_BASE_URL` environment variable, written into
  `/config.js` when the container starts (see
  `frontend/docker-entrypoint.sh`). The same built image works unchanged
  in every environment — only the environment variable changes.
- **Backend config is env-driven.** The backend reads its database
  connection from `DATABASE_URL` or the individual `PG*` variables, so the
  same image runs against a local container in development and a managed
  database (Azure Database for PostgreSQL, RDS, etc.) in production
  without a code change.
- **Real health check.** `GET /api/health` checks the actual database
  connection, not just that the Node process is alive. Wire this into
  your load balancer / health probe and into your monitoring alert.

## What you must not change

- The three-tier separation — the frontend must never talk to the
  database directly.
- The `/api/health` endpoint's path and behavior.
- The environment-variable-driven configuration pattern for both the
  frontend and backend.

## What you're free to change

Colors, copy, extra ticket fields, extra endpoints — anything cosmetic or
additive, as long as the three points above stay intact.

## Quick start (local development)

Requires Docker and Docker Compose.

```bash
docker compose up --build
```

- Frontend: http://localhost:8080
- API: http://localhost:3000
- Health check: http://localhost:3000/api/health
- Postgres: localhost:5432 (user/db/password: `paynaija`)

The backend creates its table automatically on first boot — nothing else
to run.

## Environment variables

See `.env.example` for the full list. Summary:

| Variable | Used by | Purpose |
|---|---|---|
| `PORT` | backend | Port the API listens on (default 3000) |
| `DATABASE_URL` | backend | Full Postgres connection string (optional; wins over PG*) |
| `PGHOST` / `PGPORT` / `PGUSER` / `PGPASSWORD` / `PGDATABASE` | backend | Individual DB connection params |
| `PGSSLMODE` | backend | Set to `require` for managed DBs that enforce SSL |
| `API_BASE_URL` | frontend | Public URL the browser should call for the API |

## API reference

| Method | Path | Description |
|---|---|---|
| GET | `/api/health` | Checks the DB connection; returns 200 or 503 |
| GET | `/api/tickets` | List all tickets |
| GET | `/api/tickets/:id` | Get one ticket |
| POST | `/api/tickets` | Create a ticket — body: `{ title, description? }` |
| PUT | `/api/tickets/:id` | Update a ticket — body: any of `{ title, description, status }` |
| DELETE | `/api/tickets/:id` | Delete a ticket |

Valid `status` values: `open`, `in_progress`, `closed`.

## Running without Docker (optional)

**Backend**
```bash
cd backend
npm install
cp ../.env.example .env   # edit as needed
npm run dev
```

**Frontend**
```bash
cd frontend
npm install
npm run dev
```
In dev mode the frontend falls back to `frontend/public/config.js`
(defaults to `http://localhost:3000`) since there's no container
entrypoint to generate it.

## Deployment notes

For production, build each service's Dockerfile as-is:
- `backend/Dockerfile` produces a production Node image (`npm ci
  --only=production`).
- `frontend/Dockerfile` is a multi-stage build: compiles the Vite app,
  then serves the static output via Nginx, regenerating `config.js` from
  `API_BASE_URL` at container start.

Point `DATABASE_URL` (or the `PG*` vars) at your managed Postgres
instance, and `API_BASE_URL` at wherever the API is publicly reachable
(behind your load balancer / gateway / Front Door — whatever your
group's architecture uses).
