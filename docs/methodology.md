# AI Handrail Methodology

> Reference document for the AI Handrail skill suite. Sub-skills link here for shared concepts.

## Core Principle

**先加扶手，再走楼梯。** — Add handrails first, then climb the stairs.

## The Four Phases

| Phase | Skill | Goal | Exit Criteria |
|-------|-------|------|---------------|
| 0 Map | `legacy-discovery` | Build mental model without touching code | Scope statement, critical path map, risk inventory, unknown registry |
| 1 Document | `legacy-doc-bootstrap` | Persist understanding into AI-consumable files | Map layer + at least one domain detail set |
| 2 Guard | `legacy-safety-rails` | Build safety infrastructure before changes | P0 integration tests, contracts documented, rollback written |
| 3 Refactor | `legacy-refactor-plan` | Small, verifiable, reversible code changes | Ordered task list, each independently verifiable and reversible |

## Principles

### 1. 80/20 First
Protect the 20% of code delivering 80% of value. Focus: P0 user flows → high-frequency change areas → high-risk modules → near-term modification targets.

### 2. Progressive Modeling
One domain / critical path / subsystem per round. Build a map first, fill details later. Unknown is acceptable — hidden assumptions are not.

### 3. Dependency Fidelity
Lockfile is truth. Existing project code is the primary API reference. Never default to latest-version patterns. Version-sensitive features must be verified against actual installed versions.

### 4. Guardrails Before Depth
Five layers: baseline → tests → contracts → release mechanisms → per-change checklist.

### 5. Human Checkpoints
Non-negotiable for: business rule ambiguity, UI/UX behavior changes, API/schema/contract changes, analytics events, deletions, auth/payment/compliance.

### 6. Verifiable, Reversible, Auditable
Every change must be checkable (tests or defined manual checks), undoable (documented rollback), and traceable (scope, rationale, results recorded).

### 7. Wrap, Don't Rewrite
Strategy order: Wrap → Strangle → Extract → Replace → Rewrite (last resort).

### 8. Document As You Go
Knowledge in chat is lost. Every round produces persistent docs. Every task updates relevant docs.

---

## Advanced Techniques

### Seam Detection
From Michael Feathers' _Working Effectively with Legacy Code_. A **seam** is a point where behavior can be altered without editing the code at that point.

- Identify seams during discovery: function boundaries, configuration injection points, interface implementations, middleware hooks
- Seams are where adapters, wrappers, and strangler patterns attach
- Mark seams explicitly in module maps: `SEAM: [description]`
- Seams in the code are what make safe incremental change possible

**Output**: Seam inventory as part of module map.

### Anti-Corruption Layer
When new code must interact with legacy code, insert an isolation layer that translates between the two models. This prevents legacy concepts from leaking into new code.

- Define clean interfaces for new code
- Implement translation/adapter layer that maps legacy data structures and behaviors
- The ACL is a first-class module — document it, test it, own it
- When the legacy system is eventually replaced, only the ACL needs to change

### Characterization Testing
Not "how should it behave" but "how does it actually behave" — including bugs, because downstream systems may depend on them.

- Capture actual outputs as golden files / snapshots
- Include edge cases: empty input, null values, boundary conditions, error responses
- Run characterization tests against current code to establish the baseline
- After refactoring, these tests catch unintended behavior changes — even "bug fixes" that break downstream
- Tools: snapshot testing (Jest snapshots, approval tests), API recording (VCR/Nock/Polly.js)

**Key rule**: Characterization tests capture reality, not intent. Do not "fix" them to match expectations.

### Dependency Graph Analysis
Static analysis of import/require relationships reveals structural risks.

- Generate dependency graphs using project-appropriate tools (madge, dependency-cruiser, deptree, go-dep-graph, etc.)
- Identify: circular dependencies (`CIRCULAR-DEP`), god modules (high fan-in), orphan modules (zero imports)
- High fan-in modules = dangerous to change (many callers affected)
- High fan-out modules = fragile (depend on many things that can break)
- Circular dependencies must be broken before extraction

**Output**: Dependency analysis in module map, `CIRCULAR-DEP` labels.

### Dead Code Detection
Legacy projects accumulate unreachable code that misleads AI analysis.

- Use static analysis tools: ts-prune, knip (JS/TS), vulture (Python), deadcode (Go)
- Check: unused exports, unreachable branches, commented-out blocks, never-called functions
- Mark as `DEAD-CODE` — do NOT delete without human approval (may be used dynamically)
- Tell AI to deprioritize dead code during analysis — it is noise, not signal
- Verify with runtime coverage data when available

**Key rule**: Dead code is marked, not removed. Removal is a refactor task requiring human sign-off.

### Hotspot Analysis (Knowledge Archaeology)
Git history reveals which files are most frequently changed and most likely to contain bugs.

- `git log --format=format: --name-only | sort | uniq -c | sort -rn` — find high-churn files
- `git log --follow <file>` — trace a critical file's evolution
- `git blame` on business-critical sections — find when/why rules were introduced
- Correlate: high churn + high complexity = **hotspot** (`HOTSPOT` label)
- Cross-reference with issue tracker to recover decision context

**Output**: Hotspot report with churn frequency, complexity, and decision history.

### Runtime Behavior Capture
Static analysis alone misses dynamic behavior. For critical paths, capture actual runtime data.

- API recording: request/response pairs for key endpoints (tools: VCR, Nock, Polly.js, mitmproxy)
- Call chain tracing: which functions actually execute at runtime (profiling, tracing, OpenTelemetry)
- Feature flag states: which flags are actually enabled in production
- Real data shapes: actual field usage vs. schema definitions (some schema fields may be always null)

**Output**: Runtime baselines stored in test fixtures. Informs characterization tests and behavior baselines.

### Contract-First Boundary Definition
Before refactoring, lock down module boundaries with explicit contracts.

- API contracts: OpenAPI spec / JSON Schema for HTTP interfaces
- Data contracts: TypeScript interfaces or JSON Schema for data structures
- Event contracts: Schema for events/messages between modules
- Database contracts: Migration-versioned schema expectations

Once contracts are defined and tested, internal implementation can be freely refactored without affecting callers.

**Key rule**: Contracts are tested (contract tests in safety-rails Layer 3). Untested contracts are just documentation.
