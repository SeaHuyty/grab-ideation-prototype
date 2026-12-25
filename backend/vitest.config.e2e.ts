import { defineConfig } from 'vitest/config';

export default defineConfig({
  resolve: { tsconfigPaths: true },
  test: {
    globals: true,
    root: './',
    include: ['**/*.e2e-spec.ts'],
    // Tests never reach a real database.
    env: {
      DATABASE_URL: 'postgresql://test:test@127.0.0.1:1/test',
      JWT_SECRET: 'test-only-secret-that-is-32-bytes-long',
      FRONTEND_URL: 'http://localhost:5173',
      SUPER_ADMIN_EMAIL: '',
      SUPER_ADMIN_PASSWORD: '',
    },
  },
});
