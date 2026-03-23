# Profile: Fullstack Project

## Detection Signals

Match when **both** frontend and backend signals are present in the same repository:

- Frontend signals (see `frontend.md`) AND backend signals (any backend profile)
- Common patterns:
  - `client/` or `frontend/` + `server/` or `backend/` or `api/` directories
  - Next.js / Nuxt.js / Remix / SvelteKit with API routes and database access
  - Monorepo with separate frontend and backend packages
  - `package.json` containing both React/Vue AND Express/Fastify

## How This Profile Works

Fullstack is a **composite profile**. It does not define its own checklist. Instead:

1. Identify which frontend profile applies (always `frontend.md`)
2. Identify which backend profile applies (`backend-node.md`, `backend-java.md`, `backend-python.md`, `backend-go.md`)
3. Apply **both** profiles' checklists
4. Additionally check the fullstack-specific concerns below

## Fullstack-Specific Concerns

These are concerns that only arise when frontend and backend coexist:

### Boundary Identification

- [ ] **Separation model**: monorepo (shared repo, separate packages) / polyrepo / single project (e.g., Next.js)
- [ ] **Build pipeline**: unified build / separate builds / shared build config
- [ ] **Shared code**: types/interfaces shared between frontend and backend? how?
- [ ] **API contract**: how is the frontend-backend contract defined and enforced?

### Data Contract

- [ ] **Type sharing**: shared TypeScript types / auto-generated from OpenAPI / manual duplication / none
- [ ] **API client**: auto-generated SDK / manual fetch wrappers / tRPC / GraphQL codegen
- [ ] **Schema validation**: same validation library on both sides? (e.g., Zod used in both)
- [ ] **Contract drift risk**: are there manual type duplications that can get out of sync?

### Authentication Flow

- [ ] **Token flow**: where tokens are stored (httpOnly cookie vs localStorage), how they're transmitted
- [ ] **Session management**: server-side sessions / stateless JWT / hybrid
- [ ] **CORS configuration**: are origins properly restricted? wildcard usage?
- [ ] **Auth middleware**: how auth state flows from backend middleware to frontend route guards

### Development Workflow

- [ ] **Dev server**: single dev server (Next.js) / proxy setup (CRA proxy, Vite proxy) / separate servers
- [ ] **Hot reload**: does backend restart affect frontend? vice versa?
- [ ] **Environment variables**: shared `.env` / separate env files / naming conflicts?
- [ ] **Port management**: hardcoded ports? port conflicts between services?

### Deployment

- [ ] **Deploy strategy**: single deployment unit / separate deployments / static + API split
- [ ] **SSR considerations**: server-rendered pages + API on same server? different servers?
- [ ] **Static hosting**: frontend served by backend / CDN / separate static host
- [ ] **Docker**: single container / multi-container (docker-compose) / separate images

### Meta-Framework Specific (Next.js, Nuxt, Remix, SvelteKit)

If using a meta-framework that blurs frontend/backend:

- [ ] **Server components vs client components**: boundary clear? (React Server Components)
- [ ] **API routes**: co-located with pages? separate API directory?
- [ ] **Data fetching**: `getServerSideProps` / `loader` / server actions — which patterns?
- [ ] **Middleware**: edge middleware vs server middleware — where does auth/redirect live?
- [ ] **Database access**: direct DB access in server components/API routes? ORM in frontend repo?

## Critical Path Patterns

Fullstack critical paths span both layers:

- **Full auth flow**: login form → API call → token issuance → storage → protected route → token refresh → logout
- **Data CRUD cycle**: UI form → validation → API request → server validation → database → response → UI update → optimistic update rollback on error
- **Real-time features**: WebSocket/SSE connection → server event → client state update → UI re-render
- **File upload**: frontend picker → upload API → server processing → storage → URL return → frontend display
- **Error flow**: server error → API error response → frontend error boundary → user-facing message

## Risk Assessment Focus

Fullstack-specific risk factors:

| Factor | What to look for |
|--------|-----------------|
| **Contract drift** | Frontend expects fields the backend doesn't send, or vice versa |
| **Auth inconsistency** | Frontend route guard and backend middleware checking different things |
| **Environment coupling** | Frontend build requiring backend env vars, or shared env with conflicts |
| **Deploy ordering** | Frontend deployed before backend API is ready, or vice versa |
| **SSR data leaks** | Server-side rendering accidentally exposing secrets or private data to client |
| **Shared code fragility** | Shared utility package changes breaking both sides simultaneously |

## Fullstack-Specific Risk Labels

| Label | Meaning |
|-------|---------|
| `CONTRACT-DRIFT` | Frontend-backend type/schema mismatch risk |
| `AUTH-BOUNDARY` | Auth logic split across frontend and backend with inconsistency risk |
| `SSR-LEAK` | Server-side data potentially exposed to client |
| `DEPLOY-COUPLED` | Frontend and backend must be deployed together, no independent deployment |

## Discovery Workflow for Fullstack

1. **Round 1**: Run base discovery to understand overall structure and identify the frontend/backend split
2. **Round 2**: Apply frontend profile to the frontend portion — focus on one critical UI flow
3. **Round 3**: Apply the appropriate backend profile to the backend portion — focus on the API backing the same flow
4. **Round 4**: Analyze the frontend-backend boundary using the fullstack-specific concerns above

This ensures incremental understanding without boiling the ocean.
