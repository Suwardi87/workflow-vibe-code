# Next.js Template

Stack-specific notes for Next.js + TypeScript + Tailwind.

## Dev Commands
```bash
npm run dev          # Start dev server (localhost:3000)
npm run build        # Production build
npm run lint         # ESLint
npm run typecheck    # TypeScript check (if configured)
npm test             # Run tests (Jest/Vitest)
npm test -- --watch  # Watch mode
```

## Verification Order
1. `npm run lint`
2. `npm run build` (includes typecheck)
3. `npm test`

## Conventions
- App Router (`app/` directory), not Pages Router
- Server Components by default, `"use client"` only when needed
- Tailwind for styling, no CSS modules unless specified
- API routes in `app/api/`
- Shared types in `types/` or `lib/types.ts`
- Utilities in `lib/`
- Components in `components/`, grouped by feature

## Gotchas
- `next build` runs typecheck implicitly — fix type errors first
- Server Components cannot use hooks or browser APIs
- `next/image` requires explicit width/height or `fill` prop
