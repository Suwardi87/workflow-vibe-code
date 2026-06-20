# Mobile Expo Template

Stack-specific notes for React Native + Expo + TypeScript.

## Dev Commands
```bash
npx expo start                  # Start dev server
npx expo start --web            # Web version
npx expo start --android        # Android
npx expo start --ios            # iOS
npx expo run:android            # Build and run on Android
npx expo run:ios                # Build and run on iOS
npm run lint                    # ESLint
npm run typecheck               # TypeScript check
npm test                        # Run tests (Jest)
npm test -- --watch             # Watch mode
```

## Verification Order
1. `npm run lint`
2. `npm run typecheck`
3. `npm test`

## Conventions
- **Routing**: tergantung template yang dipilih saat scaffold:
  - `blank-typescript` (default `init-project.sh`): pakai `AppRegistry` + `NavigationContainer` (React Navigation)
  - `tabs` / `expo-router`: pakai Expo Router (file-based routing di `app/`)
- Components in `components/`, grouped by feature
- Hooks in `hooks/`
- AsyncStorage or SecureStore for local storage
- API calls in `services/` or `api/`
- Shared types in `types/`

## Gotchas
- Expo Go for quick testing, development builds for native modules
- `StyleSheet.create` or Tailwind via NativeWind — check which is used
- Platform-specific code: `Platform.OS` or `.ios.tsx` / `.android.tsx` extensions
- Don't use web-only libraries (DOM, localStorage)
