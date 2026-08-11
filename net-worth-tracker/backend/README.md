# Production Backend Foundation

This folder is the next step after the browser-only MVP.

## Architecture

`Web UI → FastAPI → PostgreSQL`

Authentication will sit in front of the API before real user financial data is accepted.

## API contract started

- `GET /health` — service health
- `GET /api/v1/net-worth/demo` — temporary response contract

## Data model

- `users` — identity and base currency
- `asset_accounts` — current asset positions
- `liabilities` — outstanding debt
- `net_worth_snapshots` — historical balance-sheet snapshots
- `user_net_worth` — calculated view

## Security requirements before production

1. Add authenticated user identity to every query.
2. Never accept `user_id` from an untrusted client as the authorization boundary.
3. Use parameterized SQL/ORM queries.
4. Encrypt secrets and database credentials outside source control.
5. Add audit logging for financial-data changes.
6. Add database backups and migration management.
7. Add rate limiting and API validation.
