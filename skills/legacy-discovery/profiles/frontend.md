# Profile: Frontend Project

## Detection Signals

Match when **any** of the following are present:

- `package.json` contains `react`, `vue`, `angular`, `svelte`, `next`, `nuxt`, `solid-js`, `preact`
- Project has `src/components/`, `src/pages/`, `src/views/`, or `src/routes/`
- Configuration files: `vite.config.*`, `webpack.config.*`, `next.config.*`, `nuxt.config.*`, `.babelrc`, `tsconfig.json` with `jsx` compiler option
- Entry points: `index.html`, `main.tsx`, `main.jsx`, `App.vue`, `App.tsx`

## Reconnaissance Checklist

In addition to the base reconnaissance (Step 2), investigate:

### Framework & Rendering

- [ ] Framework and version (React 16/17/18, Vue 2/3, Angular version, etc.)
- [ ] Rendering model: CSR / SSR / SSG / ISR / hybrid
- [ ] Component paradigm: Class components vs functional components, Options API vs Composition API
- [ ] Meta-framework: Next.js / Nuxt / Remix / SvelteKit / Astro — version matters

### Module System & Build

- [ ] Module format: ESM / CommonJS / UMD / mixed
- [ ] Bundler: Webpack (version!) / Vite / Rollup / esbuild / Parcel / Turbopack
- [ ] Build configuration complexity: custom plugins, loaders, aliases, environment-specific configs
- [ ] TypeScript adoption: none / partial (allowJs) / full (strict) — migration stage matters
- [ ] Transpilation target: browserslist config, `tsconfig.target`, polyfill strategy (core-js version)

### Styling

- [ ] CSS approach: plain CSS / Sass / Less / PostCSS / CSS Modules / CSS-in-JS (styled-components, emotion) / Tailwind / utility-first
- [ ] Design system or component library: Ant Design / Element UI / MUI / Chakra / shadcn — version
- [ ] Global style pollution: unscoped selectors, `!important` abuse, deep selector overrides (`::v-deep`, `:global`)
- [ ] Theming mechanism: CSS variables / theme provider / none
- [ ] Responsive strategy: media queries / rem-based / vw/vh / container queries / none

### State Management

- [ ] Client state solution: Redux / Vuex / Pinia / MobX / Zustand / Jotai / Context API / none
- [ ] State architecture: centralized store / distributed / per-component
- [ ] Server state: React Query / SWR / Apollo Client / manual fetch caching
- [ ] State persistence: localStorage / sessionStorage / IndexedDB / URL state

### Routing

- [ ] Router: React Router (v5 vs v6!) / Vue Router / Angular Router / file-based routing
- [ ] Route structure: flat / nested / dynamic / catch-all
- [ ] Code splitting: route-level lazy loading / manual chunks / none
- [ ] Navigation guards / middleware / auth route protection

### API Layer

- [ ] HTTP client: axios / fetch / ky / got / custom wrapper
- [ ] API pattern: REST / GraphQL / tRPC / WebSocket
- [ ] Request interceptors, auth token injection, error handling strategy
- [ ] Mock strategy: MSW / json-server / Mirage / hardcoded / none
- [ ] API type definitions: auto-generated from OpenAPI / manual types / untyped

### Testing Infrastructure

- [ ] Unit/component test runner: Jest / Vitest / Mocha / Karma
- [ ] Component testing: Testing Library / Enzyme / Vue Test Utils / component harness
- [ ] E2E framework: Playwright / Cypress / Puppeteer / none
- [ ] Visual regression: Chromatic / Percy / BackstopJS / none
- [ ] Test coverage: what's covered, what's not, is there a coverage gate in CI

### Assets & Performance

- [ ] Image handling: import / public folder / CDN / image optimization (next/image, vite-imagetools)
- [ ] Font loading strategy: self-hosted / CDN / system fonts / icon fonts
- [ ] Bundle analysis: is bundle size tracked? are there known bloat issues?
- [ ] Performance metrics: Core Web Vitals awareness (LCP, FID/INP, CLS)
- [ ] Lazy loading: images / components / routes / none

### Engineering Toolchain

- [ ] Lint: ESLint config and plugins, custom rules
- [ ] Format: Prettier / EditorConfig / none
- [ ] Style lint: Stylelint / none
- [ ] Monorepo: pnpm workspaces / Nx / Turborepo / Lerna / none
- [ ] Package manager: npm / yarn (v1 vs berry) / pnpm — lockfile format matters

## Critical Path Patterns

For frontend projects, P0 critical paths typically include:

- **Authentication flow**: login → token storage → protected route redirect → session refresh
- **Core data display**: data fetch → loading state → render → error fallback
- **User input flows**: form → validation → submission → success/error feedback
- **Payment/checkout**: cart → payment form → processing → confirmation (if applicable)
- **Navigation backbone**: entry point → router → layout → page render

## Risk Assessment Focus

Frontend-specific risk factors to evaluate:

| Factor | What to look for |
|--------|-----------------|
| **Global CSS** | Unscoped selectors, `!important` chains, styles leaking across components |
| **Bundle size** | Oversized bundles, missing code splitting, duplicate dependencies |
| **Browser compat** | Missing polyfills, usage of cutting-edge APIs without fallbacks |
| **State complexity** | Deeply nested state, prop drilling, circular state dependencies |
| **Build fragility** | Complex Webpack configs, custom plugins, undocumented build flags |
| **Component coupling** | God components (1000+ lines), deep prop chains, tightly coupled siblings |
| **SSR hydration** | Hydration mismatches, window/document usage in SSR context |

## Structural Analysis Tools

Stack-appropriate tools for frontend discovery:

| Analysis | Recommended Tools |
|----------|------------------|
| Dependency graph | `madge`, `dependency-cruiser` |
| Bundle analysis | `webpack-bundle-analyzer`, `vite-bundle-visualizer`, `source-map-explorer` |
| Dead code | `knip`, `ts-prune`, `eslint-plugin-unused-imports` |
| Type coverage | `type-coverage`, `typescript --noEmit` error count |
| CSS analysis | `cssstats`, PurgeCSS dry-run, Stylelint |
| Component tree | React DevTools export, Vue DevTools, framework-specific analysis |

## Frontend-Specific Risk Labels

In addition to the standard risk labels, use these for frontend areas:

| Label | Meaning |
|-------|---------|
| `GLOBAL-CSS` | Global style pollution, unscoped selectors, high override risk |
| `BUNDLE-BLOAT` | Abnormally large bundle, missing code splitting |
| `COMPAT-RISK` | Browser compatibility issues, missing polyfills |
| `SSR-SENSITIVE` | SSR/CSR boundary issues, hydration-sensitive code |
| `COMPONENT-GOD` | Oversized component (500+ lines), too many responsibilities |
