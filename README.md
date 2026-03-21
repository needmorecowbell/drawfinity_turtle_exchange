# Drawfinity Turtle Exchange

A community script exchange service for [Drawfinity](https://github.com/needmorecowbell/drawfinity) turtle graphics. Browse, publish, and import Lua turtle scripts.

## Running

```bash
cargo run
# or with options:
cargo run -- --port 8081 --database-url sqlite:exchange.db
```

## API

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/health` | Health check |
| GET | `/api/scripts` | List/search scripts (query: `q`, `tags`, `page`, `per_page`) |
| GET | `/api/scripts/:id` | Get a single script |
| POST | `/api/scripts` | Publish a new script |
| PUT | `/api/scripts/:id` | Update a script |

## Script Schema

```json
{
  "id": "uuid",
  "title": "Koch Snowflake",
  "description": "Recursive Koch curve fractal",
  "author": "username",
  "code": "-- Lua source code",
  "tags": ["fractal", "recursive"],
  "created_at": "2026-03-20T00:00:00Z",
  "updated_at": "2026-03-20T00:00:00Z"
}
```
