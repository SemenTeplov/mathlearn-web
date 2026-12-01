import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

// Production-сборка 1.8.4: один JS + один CSS + три mp3 в dist/assets.
// base './' — работает и в корне домена, и в подпапке (GitHub Pages project page);
// в dev-режиме Vite сам приводит './' к '/'.
export default defineConfig(({ mode }) => {
    // ADR-0022 §11: карта собирается только в CI (SOURCEMAP=true) и уходит артефактом,
    // локальная и прод-сборка — без sourcemap. loadEnv читает process.env с префиксом ''.
    const env = loadEnv(mode, '.', '');

    return {
        plugins: [react()],
        base: './',
        build: {
            outDir: 'dist',
            sourcemap: env.SOURCEMAP === 'true',
            assetsInlineLimit: 0
        }
    };
});
