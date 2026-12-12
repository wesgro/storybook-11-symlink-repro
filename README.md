# Storybook 11: `main.ts` symlink ignores `--preserve-symlinks`

Minimal reproduction for [storybookjs/storybook#38254](https://github.com/storybookjs/storybook/issues/38254).

## Layout

```
source/.storybook/main.ts      real file, no node_modules in source/ or its parents
project/.storybook/main.ts  -> ../../source/.storybook/main.ts   (symlink)
project/node_modules/          storybook, @storybook/react-vite, vite
```

`main.ts` has a bare import: `import { mergeConfig } from 'vite'`.

## Steps

```bash
cd project
npm install
npm run node-import-check   # node --preserve-symlinks imports .storybook/main.ts: OK
npm run build               # node --preserve-symlinks .../dispatcher.js build: FAILS
npm run build:env           # NODE_PRESERVE_SYMLINKS=1 storybook build: FAILS
```

## Actual

```
SB_CORE-SERVER_0002 (CriticalPresetLoadError): Storybook failed to
load the following preset: ./.storybook/main.ts.
Error [ERR_MODULE_NOT_FOUND]: Cannot find package 'vite' imported from
.../source/.storybook/main.ts
```

Node itself imports `project/.storybook/main.ts` through the symlink without error (`npm run node-import-check`). Storybook resolves the path with `safeResolveModule` (bundled `exsolve`), which calls `fs.realpathSync()`. Storybook then imports the real path in `source/`, where `vite` cannot be found.

## Expected

When Node runs with `--preserve-symlinks` or `NODE_PRESERVE_SYMLINKS=1`, Storybook loads `main.ts` from the symlink path, and the build completes.

## Control

If you replace the symlink with a copy of the file (`cp ../source/.storybook/main.ts .storybook/main.ts`), `npm run build` completes successfully.

## Environment

- Storybook 11.0.5, `@storybook/react-vite`
- Node v26.13.0, macOS
