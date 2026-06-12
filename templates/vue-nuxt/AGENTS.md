# Vue/Nuxt Template

Stack-specific notes for Vue 3 + Nuxt + TypeScript + Tailwind.

## Dev Commands
```bash
npm run dev          # Start dev server (localhost:3000)
npm run build        # Production build
npm run generate    # Static site generation
npm run lint         # ESLint
npm run typecheck    # vue-tsc
npm test             # Run tests (Vitest)
npm test -- --watch  # Watch mode
```

## Verification Order
1. `npm run lint`
2. `npm run typecheck`
3. `npm run build`
4. `npm test`

## Conventions
- Composition API with `<script setup>`, not Options API
- Auto-imports enabled (components, composables, utils)
- Pages in `pages/` directory
- Components in `components/`
- Composables in `composables/`
- Server API routes in `server/api/`
- Shared types in `types/`

## Gotchas
- Nuxt auto-imports — don't manually import composables/components
- `useAsyncData` returns `null` initially — handle loading state
- `.server.ts` files run only on server, `.client.ts` only on client
