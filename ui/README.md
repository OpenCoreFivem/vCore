# vCore UI

Vue 3 + Vite frontend for vCore. One app serves every module UI. The built output in `dist/` is what FiveM loads through `ui_page`.

## Develop

```
npm install
npm run dev
```

In dev the app renders the component gallery: an icon rail of components, a scenario panel, and a live preview stage. Add a component by dropping a `.vue` file in `src/components` and registering it in `src/gallery/scenarios.js`.

## Build

```
npm run build
```

Commit the resulting `dist/` so servers run without a build step.

## Runtime

In production the app listens for NUI messages on `window` and routes them by `action` (see `src/nui/bus.js`). Lua sends messages with `SendNUIMessage({ action = '...' })`. Icons use inline Hugeicons-style SVGs in `src/icons/Icon.vue`. Type is Satoshi, tokens live in `src/styles/base.css`.
