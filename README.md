# ElixirTm

A JSON API task management application built with Phoenix.

## Features

- User registration and authentication with JWT
- Task CRUD with status tracking (OPEN, IN_PROGRESS, DONE)
- Filter tasks by status and search by text
- User-scoped tasks

## Setup

* Run `mix setup` to install dependencies and set up the database
* Start the Phoenix endpoint with `mix phx.server` or `iex -S mix phx.server`

## API Endpoints

### Auth
- `POST /api/auth/signup` — Register a new user
- `POST /api/auth/signin` — Sign in and receive a JWT

### Tasks (requires JWT in Authorization header)
- `GET /api/tasks` — List tasks (supports `?status=` and `?q=` params)
- `POST /api/tasks` — Create a task
- `PATCH /api/tasks/:id/status` — Update task status
- `DELETE /api/tasks/:id` — Delete a task

## Development

Run `mix precommit` to check for warnings, formatting, and test failures before committing.
