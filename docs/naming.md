# Naming Conventions

## Documentation Files

| File | Purpose | Naming |
|------|---------|--------|
| Map-layer index | Top-level project overview | `00-overview.md`, `01-domain-index.md`, etc. |
| Domain detail | Per-domain documentation | `domains/<kebab-case-name>/<topic>.md` |
| Shared docs | Cross-domain documentation | `shared/<topic>.md` |

## Documentation Location

All generated docs go under:

```
docs/legacy-modernization/
```

This directory is created in the **target project** (the project being modernized), not in the skill project itself.

## Risk Labels

Use these exact strings for consistency:

| Label | Format | Meaning |
|-------|--------|---------|
| Critical path | `P0-CRITICAL` | Core revenue/safety path |
| High risk | `HIGH-RISK` | Complex, fragile, or undertested |
| Do not touch | `LEGACY-SEALED` | Requires explicit approval to modify |
| Safe to extract | `SAFE-TO-EXTRACT` | Low coupling, good isolation candidate |
| Needs documentation | `DOC-MISSING` | Document before changing |
| Needs tests | `TEST-MISSING` | Add tests before changing |
| Needs human review | `HUMAN-REVIEW` | Requires human sign-off |
| Dead code | `DEAD-CODE` | Unused / unreachable, AI should deprioritize |
| Circular dependency | `CIRCULAR-DEP` | Circular import, high coupling risk |
| Change hotspot | `HOTSPOT` | High churn + high complexity, high bug probability |

## Profile-Specific Risk Labels

These labels are used **in addition to** the standard labels above, based on the project type detected during discovery. Full definitions in the corresponding profile under `skills/legacy-discovery/profiles/`.

### Frontend (`profiles/frontend.md`)

| Label | Meaning |
|-------|---------|
| `GLOBAL-CSS` | Global style pollution, unscoped selectors, high override risk |
| `BUNDLE-BLOAT` | Abnormally large bundle, missing code splitting |
| `COMPAT-RISK` | Browser compatibility issues, missing polyfills |
| `SSR-SENSITIVE` | SSR/CSR boundary issues, hydration-sensitive code |
| `COMPONENT-GOD` | Oversized component (500+ lines), too many responsibilities |

### Backend-Node (`profiles/backend-node.md`)

| Label | Meaning |
|-------|---------|
| `UNHANDLED-ASYNC` | Missing error handling in async paths |
| `SECRET-EXPOSURE` | Potential credential leak, hardcoded secrets |
| `QUERY-UNSAFE` | SQL/NoSQL injection risk, unsanitized inputs |
| `MIDDLEWARE-FRAGILE` | Middleware order-dependent, fragile chain |
| `NO-GRACEFUL-SHUTDOWN` | Missing SIGTERM handling, connection draining |

### Backend-Java (`profiles/backend-java.md`)

| Label | Meaning |
|-------|---------|
| `XML-CONFIG` | Legacy XML-based configuration |
| `TRANSACTION-RISK` | Complex transaction boundaries, data consistency risk |
| `CLASSPATH-CONFLICT` | Dependency version conflicts, split packages |
| `GOD-SERVICE` | Oversized service class, too many responsibilities |
| `LEGACY-SERVLET` | Legacy servlet/JSP code, pre-Spring Boot patterns |

### Backend-Python (`profiles/backend-python.md`)

| Label | Meaning |
|-------|---------|
| `SYNC-ASYNC-MIX` | Dangerous mixing of sync and async code paths |
| `SIGNAL-COUPLED` | Hidden coupling via Django signals |
| `MONKEY-PATCHED` | Runtime monkey patching, import side effects |
| `FAT-VIEW` | Oversized view with misplaced business logic |
| `MIGRATION-DEBT` | Broken/out-of-order migrations, schema drift |

### Backend-Go (`profiles/backend-go.md`)

| Label | Meaning |
|-------|---------|
| `GOROUTINE-LEAK` | Missing context cancellation, unbounded goroutines |
| `RACE-CONDITION` | Shared state without proper synchronization |
| `ERROR-SWALLOWED` | Ignored error returns, lost error context |
| `INTERFACE-BLOAT` | Oversized interfaces, hard to mock |
| `CGO-COUPLED` | CGO dependency complicating build/deployment |

### Fullstack (`profiles/fullstack.md`)

| Label | Meaning |
|-------|---------|
| `CONTRACT-DRIFT` | Frontend-backend type/schema mismatch risk |
| `AUTH-BOUNDARY` | Auth logic inconsistency across frontend and backend |
| `SSR-LEAK` | Server-side data exposed to client |
| `DEPLOY-COUPLED` | No independent deployment possible |

## Status Labels

| Label | Meaning |
|-------|---------|
| `NOT-STARTED` | Work hasn't begun |
| `IN-PROGRESS` | Currently being worked on |
| `COMPLETE` | Done and verified |
| `STUB` | File exists but content is placeholder |
| `PARTIAL` | Some content, not yet complete |
| `UNKNOWN` | Cannot determine from code alone |
| `UNVERIFIED` | Inferred but not confirmed by human |

## Task IDs

- Risk items: `RISK-001`, `RISK-002`, ...
- Human decisions: `HD-001`, `HD-002`, ...
- Refactor tasks: `RT-001`, `RT-002`, ...

## Domain Names

Use `kebab-case` matching the business domain:
- `user-auth`
- `file-upload`
- `payment-processing`
- `content-publish`
