# Profile: Go Backend Project

## Detection Signals

Match when **any** of the following are present:

- `go.mod` or `go.sum` exists
- Project has `main.go`, `cmd/`, `internal/`, `pkg/`
- Common web dependencies: `gin`, `echo`, `fiber`, `chi`, `gorilla/mux`, `net/http`
- Configuration: `Makefile` with `go build`, `.air.toml` (hot reload), `Dockerfile` with `go build`

## Reconnaissance Checklist

In addition to the base reconnaissance (Step 2), investigate:

### Runtime & Toolchain

- [ ] Go version: `go.mod` go directive, `Dockerfile`, CI config
- [ ] Module system: Go modules (`go.mod`) / legacy GOPATH / vendor directory
- [ ] Build: `go build` / `Makefile` / `goreleaser` / `mage` / Bazel
- [ ] Code generation: `go generate`, protobuf/gRPC codegen, `sqlc`, `ent`, `mockgen`
- [ ] Linter: `golangci-lint` config (`.golangci.yml`), which linters enabled

### Project Layout

- [ ] Layout convention: standard Go project layout? (`cmd/`, `internal/`, `pkg/`)
- [ ] `cmd/` — multiple entry points? CLI vs server?
- [ ] `internal/` — properly isolated? or everything public in `pkg/`?
- [ ] `pkg/` — is it truly reusable, or misused as a dumping ground?
- [ ] Flat structure vs nested packages — package design philosophy
- [ ] Interface placement: where are interfaces defined? (consumer-side vs provider-side)

### HTTP & API Layer

- [ ] HTTP framework: `net/http` stdlib / Gin / Echo / Fiber / Chi / gorilla/mux
- [ ] Router pattern: stdlib `http.ServeMux` (Go 1.22+ enhanced) / framework router
- [ ] Middleware chain: logging, auth, CORS, rate limiting, recovery — how composed?
- [ ] API style: REST / gRPC / GraphQL (gqlgen) / hybrid
- [ ] API documentation: Swagger (swaggo) / protobuf definitions / none
- [ ] Request validation: custom / validator package / protobuf validation / manual
- [ ] Error handling pattern: sentinel errors / custom error types / error wrapping (`%w`) / error codes

### Data Layer

- [ ] Primary database: PostgreSQL / MySQL / SQLite / MongoDB / CockroachDB
- [ ] Database access: `database/sql` + raw SQL / GORM / sqlx / sqlc / ent / bun
- [ ] Migration: golang-migrate / goose / atlas / manual SQL / none
- [ ] Connection management: `sql.DB` pool settings (`MaxOpenConns`, `MaxIdleConns`, `ConnMaxLifetime`)
- [ ] Caching: Redis (go-redis / redigo) / in-memory (bigcache / ristretto) / none
- [ ] Transaction handling: manual `tx.Begin/Commit/Rollback` / wrapped helpers

### Concurrency

- [ ] Goroutine usage: goroutines for request handling / background workers / fan-out patterns
- [ ] Synchronization: `sync.Mutex` / `sync.RWMutex` / channels / `sync.WaitGroup` / `errgroup`
- [ ] Context usage: `context.Context` propagation, cancellation, timeout patterns
- [ ] Goroutine leaks: missing context cancellation, unbounded goroutine creation
- [ ] Race conditions: is `-race` flag used in tests/CI?

### Authentication & Security

- [ ] Auth: JWT (golang-jwt) / session-based / OAuth2 / API keys / mTLS
- [ ] Middleware-based auth: how integrated into handler chain
- [ ] RBAC/ABAC: casbin / custom / middleware-based
- [ ] TLS: configured in-app or terminated at load balancer
- [ ] Input sanitization: how is user input validated before use

### Error Handling & Observability

- [ ] Error pattern: `if err != nil` discipline, error wrapping, sentinel errors vs typed errors
- [ ] Logging: `log/slog` (Go 1.21+) / `zap` / `zerolog` / `logrus` / stdlib `log`
- [ ] Metrics: Prometheus client / OpenTelemetry / DataDog / custom
- [ ] Tracing: OpenTelemetry / Jaeger / Zipkin / none
- [ ] Health checks: `/health`, `/ready` endpoints — what do they verify?

### Testing Infrastructure

- [ ] Test framework: stdlib `testing` / testify / gocheck / ginkgo
- [ ] Mocking: interfaces + manual mocks / mockgen (gomock) / testify mock / counterfeiter
- [ ] HTTP testing: `httptest.NewServer` / `httptest.NewRecorder`
- [ ] Database testing: testcontainers-go / dockertest / in-memory / test fixtures
- [ ] Integration tests: build tags to separate? (`//go:build integration`)
- [ ] Test coverage: `go test -cover` — coverage gate in CI?
- [ ] Race detection: `-race` flag in CI?
- [ ] Benchmarks: `_test.go` benchmark functions?

### Deployment

- [ ] Binary: static binary / CGO dependencies
- [ ] Container: Dockerfile (multi-stage with `scratch` or `distroless`?)
- [ ] Configuration: env vars / Viper / koanf / custom config loading
- [ ] Graceful shutdown: `signal.NotifyContext` / manual signal handling / `http.Server.Shutdown`

## Critical Path Patterns

For Go backend projects, P0 critical paths typically include:

- **Request lifecycle**: middleware chain → router → handler → service → repository → response
- **gRPC services**: interceptors → service implementation → data access → response
- **Concurrency paths**: goroutine spawn → work → sync → result aggregation → error collection
- **Background workers**: queue consumer → process message → update state → acknowledge
- **Graceful shutdown**: signal received → stop accepting → drain connections → cleanup → exit

## Risk Assessment Focus

| Factor | What to look for |
|--------|-----------------|
| **Goroutine leaks** | Missing context cancellation, unbounded spawning, no WaitGroup |
| **Race conditions** | Shared mutable state without mutex, concurrent map access |
| **Error swallowing** | `_ = err`, ignored error returns, panic/recover misuse |
| **Interface pollution** | Interfaces with 10+ methods, interfaces defined on the wrong side |
| **Package cycles** | Import cycles (Go compiler catches these, but reorganization needed) |
| **CGO dependency** | CGO introduces cross-compilation complexity, deployment constraints |
| **Nil pointer** | Missing nil checks on interfaces, pointer receivers on nil structs |

## Structural Analysis Tools

| Analysis | Recommended Tools |
|----------|------------------|
| Dependency graph | `go mod graph`, `goda`, `godepgraph` |
| Dead code | `deadcode` (golang.org/x/tools), `unused` via golangci-lint |
| Security | `govulncheck`, `gosec`, `go vet` |
| Code quality | `golangci-lint`, `staticcheck`, `go vet` |
| Race detection | `go test -race` |
| Complexity | `gocyclo`, `gocognit` |
| Architecture | `go-cleanarch`, custom import linter rules |

## Go-Specific Risk Labels

| Label | Meaning |
|-------|---------|
| `GOROUTINE-LEAK` | Missing context cancellation, unbounded goroutine creation |
| `RACE-CONDITION` | Shared state without proper synchronization |
| `ERROR-SWALLOWED` | Ignored error returns, lost error context |
| `INTERFACE-BLOAT` | Oversized interfaces violating ISP, hard to mock |
| `CGO-COUPLED` | CGO dependency complicating build and deployment |
