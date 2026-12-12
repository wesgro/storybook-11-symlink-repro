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

Run one script. It needs bash and Node only. You do not need to change any files by hand.

```bash
./repro.sh
```

The script installs the dependencies and runs four checks:

1. Node imports `project/.storybook/main.ts` with `--preserve-symlinks`.
2. `storybook build` runs through `node --preserve-symlinks`.
3. `storybook build` runs with `NODE_PRESERVE_SYMLINKS=1`.
4. Control: `storybook build` runs with `main.ts` as a real file instead of a symlink.

Output on Storybook 11.0.5:

```
=== Summary (expected with the bug: PASS, FAIL, FAIL, PASS)
PASS  node --preserve-symlinks import('./.storybook/main.ts')
FAIL  node --preserve-symlinks storybook build
FAIL  NODE_PRESERVE_SYMLINKS=1 storybook build
PASS  storybook build, real file
```

When the script ends, it puts the symlink back, so the repo is in its original state.

## Actual

```
SB_CORE-SERVER_0002 (CriticalPresetLoadError): Storybook failed to
load the following preset: ./.storybook/main.ts.
Error [ERR_MODULE_NOT_FOUND]: Cannot find package 'vite' imported from
.../source/.storybook/main.ts
```

Node itself imports `project/.storybook/main.ts` through the symlink without error (check 1). Storybook resolves the path with `safeResolveModule` (bundled `exsolve`), which calls `fs.realpathSync()`. Storybook then imports the real path in `source/`, where `vite` cannot be found.

## Expected

When Node runs with `--preserve-symlinks` or `NODE_PRESERVE_SYMLINKS=1`, Storybook loads `main.ts` from the symlink path, and the build completes.

## Control

Check 4 replaces the symlink with a copy of the file. With the copy, the build completes successfully. The project setup is therefore valid, and the symlink alone causes the failure.

## Environment

- Storybook 11.0.5, `@storybook/react-vite`
- Node v26.13.0, macOS
