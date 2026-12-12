import type { Meta, StoryObj } from '@storybook/react-vite';

const Button = ({ label }: { label: string }) => <button>{label}</button>;

const meta = { component: Button } satisfies Meta<typeof Button>;
export default meta;

export const Primary: StoryObj<typeof meta> = { args: { label: 'Hello' } };
