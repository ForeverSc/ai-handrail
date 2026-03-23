# Profile: Python Backend Project

## Detection Signals

Match when **any** of the following are present:

- `requirements.txt`, `Pipfile`, `pyproject.toml`, or `setup.py` with web framework dependencies
- Frameworks: `django`, `flask`, `fastapi`, `starlette`, `tornado`, `aiohttp`, `sanic`
- Project has `manage.py` (Django), `app.py` / `wsgi.py` / `asgi.py`
- Configuration: `settings.py`, `config.py`, `.flaskenv`

## Reconnaissance Checklist

In addition to the base reconnaissance (Step 2), investigate:

### Framework & Runtime

- [ ] Python version: `.python-version`, `pyproject.toml`, `Dockerfile`, `runtime.txt`
- [ ] Framework and version: Django (2.x/3.x/4.x/5.x) / Flask / FastAPI / Starlette
- [ ] ASGI vs WSGI: Gunicorn / Uvicorn / Daphne / uWSGI — concurrency model matters
- [ ] Package manager: pip / Poetry / Pipenv / uv / conda
- [ ] Virtual environment: venv / virtualenv / conda / containerized-only
- [ ] Type checking: mypy / pyright / none — strictness level, type coverage

### Architecture & Patterns

- [ ] Architecture: Django MTV / Flask blueprints / FastAPI routers / layered / DDD
- [ ] Project layout: flat / src-layout / Django apps / monorepo
- [ ] App organization (Django): how many apps? are they well-bounded or cross-dependent?
- [ ] API style: REST (DRF / Flask-RESTful / FastAPI) / GraphQL (Graphene / Strawberry) / SOAP (legacy)
- [ ] API documentation: auto-generated (FastAPI/DRF) / Swagger / manual / none
- [ ] Serialization: DRF serializers / Pydantic / Marshmallow / manual dict building

### Data Layer

- [ ] Primary database: PostgreSQL / MySQL / SQLite / MongoDB
- [ ] ORM: Django ORM / SQLAlchemy (version 1.x vs 2.0!) / Tortoise / raw SQL
- [ ] Migration: Django migrations / Alembic / manual / none
- [ ] Query patterns: ORM querysets / raw SQL / stored procedures / N+1 issues
- [ ] Caching: Django cache framework / Redis (django-redis) / Memcached / none
- [ ] Async database: async ORM support? databases library? sync in async context?

### Authentication & Security

- [ ] Auth: Django auth / Flask-Login / JWT (PyJWT / python-jose) / OAuth2
- [ ] Permission model: Django permissions / custom decorators / middleware-based
- [ ] CORS: django-cors-headers / flask-cors / FastAPI CORSMiddleware
- [ ] Security middleware: CSRF protection, XSS headers, rate limiting
- [ ] Secret management: env vars / django-environ / python-decouple / vault

### Background Processing

- [ ] Task queue: Celery / RQ (Redis Queue) / Dramatiq / Huey / ARQ
- [ ] Message broker: Redis / RabbitMQ / SQS (for Celery)
- [ ] Scheduled tasks: Celery Beat / cron / APScheduler / Django management commands
- [ ] Async: asyncio usage, sync/async boundary issues

### Observability

- [ ] Logging: Python logging module / structlog / loguru — configuration
- [ ] Monitoring: Sentry / DataDog / Prometheus (django-prometheus) / none
- [ ] Django Debug Toolbar / Flask DebugToolbar in development?
- [ ] Health checks: endpoint exists? DJ health check package?

### Testing Infrastructure

- [ ] Test framework: pytest / unittest / Django TestCase / nose (legacy)
- [ ] Fixtures: pytest fixtures / factory_boy / model_bakery / manual setup
- [ ] API testing: DRF APIClient / Flask test client / httpx / requests
- [ ] Database testing: test database / SQLite fallback / fixtures / transactions
- [ ] Coverage: pytest-cov / coverage.py — coverage gate in CI?
- [ ] Mocking: unittest.mock / pytest-mock / responses / VCR.py

### Deployment

- [ ] Container: Dockerfile exists? multi-stage? base image (slim/alpine)?
- [ ] Static files: WhiteNoise / Nginx / CDN / collectstatic
- [ ] WSGI/ASGI config: gunicorn workers, uvicorn settings, timeout config
- [ ] Process management: supervisor / systemd / container-only

## Critical Path Patterns

For Python backend projects, P0 critical paths typically include:

- **Request lifecycle**: middleware → URL routing → view/endpoint → serialization → response
- **Django-specific**: URL conf → view → form/serializer → model → template (if server-rendered)
- **Authentication flow**: login view → auth backend → session/token → permission checks
- **Core data operations**: model CRUD, queryset chains, signal handlers, transaction boundaries
- **Background tasks**: task dispatch → broker → worker → result backend → error handling

## Risk Assessment Focus

| Factor | What to look for |
|--------|-----------------|
| **Django version gap** | Django 1.x/2.x patterns, deprecated APIs, middleware changes (MIDDLEWARE vs MIDDLEWARE_CLASSES) |
| **Sync/async mixing** | Blocking calls in async views, sync ORM in async context |
| **Circular imports** | Python circular import issues between apps/modules |
| **Fat models/views** | Django models or views with 500+ lines, business logic in wrong layer |
| **Unmanaged SQL** | Raw SQL queries, missing parameterization, SQL injection risk |
| **Signal spaghetti** | Django signals creating hidden coupling between apps |
| **Monkey patching** | Runtime patches, dynamic attribute modification, import side effects |

## Structural Analysis Tools

| Analysis | Recommended Tools |
|----------|------------------|
| Dependency graph | `pydeps`, `import-linter`, `pipdeptree` |
| Dead code | `vulture`, `pylint` unused imports, `ruff` |
| Security | `bandit`, `safety`, `pip-audit` |
| Code quality | `ruff`, `pylint`, `flake8`, `mypy` |
| Complexity | `radon`, `wily` |
| Django-specific | `django-debug-toolbar`, `nplusone`, `django-migration-linter` |

## Python-Specific Risk Labels

| Label | Meaning |
|-------|---------|
| `SYNC-ASYNC-MIX` | Dangerous mixing of sync and async code paths |
| `SIGNAL-COUPLED` | Hidden coupling via Django signals or event dispatchers |
| `MONKEY-PATCHED` | Runtime monkey patching, import side effects |
| `FAT-VIEW` | Oversized view/endpoint with business logic that belongs elsewhere |
| `MIGRATION-DEBT` | Squashed/broken/out-of-order migrations, schema drift risk |
