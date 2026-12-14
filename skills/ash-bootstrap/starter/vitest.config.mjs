import { fileURLToPath } from "node:url";
import vue from "@vitejs/plugin-vue";
import { defineConfig } from "vitest/config";

export default defineConfig({
  // A test mounts .vue components. Absolute asset URLs (/images/…) stay as they are:
  // the app serves them, a test only reads them.
  plugins: [vue({ template: { transformAssetUrls: { includeAbsolute: false } } })],
  resolve: {
    alias: { "@": fileURLToPath(new URL("./assets", import.meta.url)) },
  },
  test: {
    include: ["assets/**/*.test.ts"],
    environment: "jsdom",
  },
});
