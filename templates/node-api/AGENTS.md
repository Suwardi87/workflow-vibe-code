# Node API Template

Stack-specific notes for Node.js + Express/Fastify + TypeScript.

## Dev Commands
```bash
npm run dev          # Start dev server with hot reload
npm run build        # Compile TypeScript
npm run start        # Run compiled code
npm run lint         # ESLint
npm run typecheck    # TypeScript check
npm test             # Run tests (Jest/Vitest)
npm test -- --watch  # Watch mode
```

## Verification Order
1. `npm run lint`
2. `npm run typecheck`
3. `npm test`

## Conventions
- Express or Fastify — check `package.json` for which one
- Routes in `src/routes/`, controllers in `src/controllers/`
- Middleware in `src/middleware/`
- Services/business logic in `src/services/`
- Database models/repositories in `src/models/` or `src/repositories/`
- Shared types in `src/types/`
- Config via environment variables, validated with zod or similar
- Error handling middleware at the end of the chain

## Gotchas
- Always validate input with zod/joi — never trust req.body
- Use `process.env` through a config module, never directly
- Handle async errors in routes (try/catch or wrapper)
