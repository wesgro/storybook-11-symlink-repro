import type { StorybookConfig } from '@storybook/react-vite';
// Bare import. `source/` has no node_modules, so this only resolves
// when the file is loaded through the symlink in `project/.storybook/`.
import { mergeConfig } from 'vite';

const config: StorybookConfig = {
  stories: ['../src/**/*.stories.tsx'],
  framework: '@storybook/react-vite',
  viteFinal: (config) => mergeConfig(config, {}),
};

export default config;
