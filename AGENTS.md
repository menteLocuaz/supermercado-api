# AGENTS.md

## Project
Go 1.27.3 module `github.com/snorlax/snorlax`: supermarket ERP REST API (Gin). Entry point `cmd/api/main.go`. Currently only exposes `GET /ping` and listens on `:5555` (the in-code comment says 8080 but the actual `r.Run` uses 5555).

## Commands
- Run: `make run` (`go run ./cmd/api`)
- Build: `make build` (`go build -o bin/api ./cmd/api`)
- Test all: `make test` (`go test -v ./...`)
- Tidy: `make tidy` (`go mod tidy`)
- Single package/test: `go test -v ./<pkg> -run TestName`
- Format: `gofmt -w <file>` (no golangci-lint configured)

## Layout
- Intended layered layout lives under `internel/` (note the typo vs. `internal/`): `database/`, `domain/`, `repository/`, `services/`, `handler/`. These dirs are currently empty placeholders; do not "fix" the spelling or switch to `internal/` without checking import paths.
- Migrations: `migrations/` (golang-migrate, sequential `000001`..`000005`, each `.up.sql`/`.down.sql`).

## Database
- Postgres 16 via `docker compose up -d`. Defaults: host `localhost`, port `5432`, user `admin`, password `psy1234`, db `snorlax`.
- `.env.example` is empty; compose uses the defaults above.
- Apply migrations: `migrate -path migrations -database "postgres://admin:psy1234@localhost:5432/snorlax?sslmode=disable" up`
- Roll back all: append `down -all`. New migration: `migrate create -ext sql -dir migrations -seq <name>`.
- Container healthcheck is not a reliable auth readiness signal; verify with `psql`.

## Gotchas
- `docs/estrutura.md` is stale (wrong dir name `internal/`, singular `service/`, outdated migration filenames/counts, references a missing `scripts/migrate.sh`). Trust actual files.
- No `.git` directory present: this checkout is not a git repo.
- No tests exist yet; `go test ./...` passes trivially.
- Module import path is `github.com/snorlax/snorlax`, not `supermercado-api`.