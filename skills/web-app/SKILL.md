---
name: web-app
description: Full-stack web app development with React, Next.js, Vue, Svelte, or vanilla JS/TS. Auto-loads for projects with frontend frameworks, package.json, or HTML/CSS/JS structure. Covers component architecture, state management, routing, API integration, and performance.
allowed-tools: Read, Write, Bash(npm:*), Bash(npx:*), Bash(pnpm:*), Bash(yarn:*), Grep, Glob
---

# Web App Development

## Component Structure

- Colocate styles, tests, and types with the component they belong to.
- One component per file. If a component grows beyond ~200 lines, extract sub-components.
- Use index files for public API of a module — not for every folder.
- Name components after what they render, not what they do: `UserProfile`, not `HandleUser`.

## State Management

Follow this escalation path — use the simplest layer that works:

1. **Local state** (`useState`, `ref`, reactive) — default choice for component-scoped data
2. **Lifted state / Context** — when 2-3 sibling components need the same data
3. **External store** (Redux, Zustand, Pinia, Svelte stores) — when state is global, complex, or needs middleware

Never put server-fetched data in a global store if you have a data-fetching library (React Query, SWR, Apollo). Let the cache be the store.

## API Integration

- Always use `async/await` with proper error handling — never leave promises unhandled.
- Wrap API calls in a service layer or custom hook — don't fetch directly in components.
- Handle all three states: loading, success, error. Show meaningful error messages.
- Use error boundaries (React) or equivalent error capture for unexpected failures.
- Cancel in-flight requests on component unmount to avoid state updates on unmounted components.

## Dev Commands

- `npm run dev` / `pnpm dev` / `yarn dev` — start development server
- `npm run build` — production build (run before shipping to catch build errors)
- `npm run lint` — run linter (always run after editing)
- `npm test` — run test suite

Always check `package.json` scripts first — projects may use custom script names.

## Common Pitfalls

- **Hydration errors (SSR/SSG):** Never access `window`, `document`, or `localStorage` during server render. Guard with `typeof window !== 'undefined'` or `useEffect`.
- **Stale closures in hooks:** Include all dependencies in `useEffect` / `useCallback` / `useMemo` dependency arrays. If a value is used inside, it must be in the array.
- **Missing keys in lists:** Always use stable, unique keys — never use array index as key for dynamic lists.
- **Barrel file bloat:** Avoid re-exporting everything from index files — it defeats tree-shaking.

## Performance

- **Lazy load** routes and heavy components with `React.lazy`, dynamic `import()`, or framework equivalent.
- **Code split** at the route level by default. Split further only when a single route bundle is >250KB.
- **Optimize images:** Use `next/image`, `<img loading="lazy">`, or an image CDN. Serve WebP/AVIF when possible.
- **Memoize expensive computations** with `useMemo` — but don't memoize everything. Measure first.
- **Avoid layout thrashing:** Batch DOM reads and writes. Use `transform` and `opacity` for animations.
