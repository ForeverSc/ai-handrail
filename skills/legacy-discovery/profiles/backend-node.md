# Profile: Node.js Backend Project

## Detection Signals

Match when **any** of the following are present:

- `package.json` contains `express`, `koa`, `fastify`, `nestjs`, `hapi`, `restify`, `hono`
- Project has `src/routes/`, `src/controllers/`, `src/middleware/`, `src/services/`
- Entry points: `server.js`, `server.ts`, `app.js`, `app.ts`, `index.js` with `listen()` calls
- Configuration: `nest-cli.json`, `.env` with `PORT`/`DATABASE_URL`

## Reconnaissance Checklist

In addition to the base reconnaissance (Step 2), investigate:

### Framework & Runtime

- [ ] Framework and version: Express 4/5, Fastify 3/4, NestJS version, Koa version
- [ ] Node.js version: specified in `.nvmrc`, `package.json` engines, `Dockerfile`
- [ ] Module system: CommonJS (`require`) / ESM (`import`) / mixed — check `"type"` in package.json
- [ ] TypeScript adoption: none / partial / full — tsconfig strictness level
- [ ] Process manager: PM2 / cluster / systemd / container-only

### API Layer

- [ ] API style: REST / GraphQL / gRPC / WebSocket / hybrid
- [ ] Route organization: file-based / controller-based / decorator-based (NestJS)
- [ ] Middleware chain: authentication, rate limiting, CORS, body parsing, error handling — order matters
- [ ] API versioning: URL-based (`/v1/`) / header-based / none
- [ ] API documentation: OpenAPI/Swagger / GraphQL schema / none
- [ ] Request validation: Joi / Zod / class-validator / yup / manual / none

### Data Layer

- [ ] Primary database: PostgreSQL / MySQL / MongoDB / Redis / SQLite
- [ ] ORM/ODM: Sequelize / TypeORM / Prisma / Mongoose / Knex / Drizzle — version
- [ ] Migration strategy: framework-managed / manual SQL / none
- [ ] Connection management: pooling config, connection limits, timeout settings
- [ ] Caching layer: Redis / Memcached / in-memory / none
- [ ] Query patterns: raw SQL / query builder / ORM methods / stored procedures

### Authentication & Authorization

- [ ] Auth mechanism: JWT / session-based / OAuth2 / API keys / mixed
- [ ] Token storage: cookie / header / localStorage (if companion frontend)
- [ ] Auth middleware: Passport.js / custom / framework-provided
- [ ] RBAC/ABAC: role system, permission model, authorization checks location
- [ ] Secret management: env vars / vault / config files (check for hardcoded secrets!)

### Background Processing

- [ ] Job queues: Bull / BullMQ / Agenda / Bee-Queue / none
- [ ] Message broker: RabbitMQ / Kafka / Redis Pub/Sub / SQS / none
- [ ] Scheduled tasks: cron / node-cron / agenda / external scheduler
- [ ] Worker processes: separate workers / in-process / serverless functions

### Error Handling & Observability

- [ ] Error handling pattern: centralized error handler / per-route / framework middleware
- [ ] Logging: Winston / Pino / Morgan / Bunyan / console.log
- [ ] Monitoring: APM (DataDog, New Relic) / Prometheus / none
- [ ] Health checks: endpoint exists? what does it check?

### Testing Infrastructure

- [ ] Test runner: Jest / Mocha / Vitest / node:test
- [ ] API testing: Supertest / Pactum / custom HTTP calls
- [ ] Database testing: test database / in-memory / mocks / fixtures
- [ ] Integration vs unit split: ratio, coverage gaps
- [ ] Test data management: factories / fixtures / seed scripts

### Deployment & Infrastructure

- [ ] Container: Dockerfile exists? multi-stage build?
- [ ] Orchestration: Kubernetes / Docker Compose / ECS / serverless
- [ ] CI/CD: GitHub Actions / GitLab CI / Jenkins / CircleCI
- [ ] Environment management: `.env` files / secrets manager / config service
- [ ] Graceful shutdown: SIGTERM handling, connection draining

## Critical Path Patterns

For Node.js backend projects, P0 critical paths typically include:

- **Request lifecycle**: incoming request → middleware chain → route handler → response
- **Authentication flow**: credentials → validation → token issue/verify → session management
- **Core data operations**: CRUD on primary business entities, transaction handling
- **External integrations**: third-party API calls, webhook handlers, payment processors
- **Background jobs**: queue processing, scheduled tasks, event handlers

## Risk Assessment Focus

| Factor | What to look for |
|--------|-----------------|
| **Callback hell** | Deep nesting, unhandled promise rejections, mixed async patterns |
| **Error swallowing** | Empty catch blocks, missing error propagation, no centralized handler |
| **Secret exposure** | Hardcoded credentials, secrets in config files, unprotected env vars |
| **SQL injection** | String concatenation in queries, missing parameterization |
| **Memory leaks** | Event listener buildup, unclosed streams, global state accumulation |
| **Dependency bloat** | Unused packages, duplicated functionality, unmaintained packages |
| **Missing validation** | Unvalidated request bodies, missing type coercion, trusting client input |

## Structural Analysis Tools

| Analysis | Recommended Tools |
|----------|------------------|
| Dependency graph | `madge`, `dependency-cruiser` |
| Dead code | `knip`, `ts-prune` |
| Security audit | `npm audit`, `snyk`, `socket` |
| API documentation | `swagger-jsdoc`, `tsoa` for extraction |
| Complexity | `eslint-plugin-complexity`, `plato` |
| Memory profiling | `clinic.js`, Node.js `--inspect` |

## Backend-Node-Specific Risk Labels

| Label | Meaning |
|-------|---------|
| `UNHANDLED-ASYNC` | Missing error handling in async paths, unhandled promise rejections |
| `SECRET-EXPOSURE` | Potential credential leak, hardcoded secrets |
| `QUERY-UNSAFE` | SQL/NoSQL injection risk, unsanitized query inputs |
| `MIDDLEWARE-FRAGILE` | Middleware order-dependent, fragile chain, hard to test in isolation |
| `NO-GRACEFUL-SHUTDOWN` | Missing SIGTERM handling, connection draining |
