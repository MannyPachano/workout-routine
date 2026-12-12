// @ts-check
import { defineConfig } from 'astro/config';

// https://astro.build/config
export default defineConfig({
    // The Arnold routine is now the main page; old links to /arnold land there.
    redirects: {
        '/arnold': '/',
    },
});
