import { fileURLToPath } from "node:url";
import { defineConfig } from 'vite'
import vue from "@vitejs/plugin-vue";
import liveVuePlugin from "live_vue/vitePlugin";
import tailwindcss from "@tailwindcss/vite";

export default defineConfig({
  server: {
    host: "127.0.0.1",
    port: Number(process.env.VITE_PORT ?? 5173),
    strictPort: true,
    // The page's origin: any port of localhost and its subdomains (<branch>.app.localhost),
    // of 127.0.0.1, and a tailnet address (*.ts.net) when the page is opened from another
    // machine (VITE_TAILNET_PORT, .up.toml).
    cors: {
      origin:
        /^https?:\/\/(?:[^/:]+\.)?localhost(?::\d+)?$|^https?:\/\/127\.0\.0\.1(?::\d+)?$|^https:\/\/[^/:]+\.ts\.net(?::\d+)?$/,
    },
    // tailscale serve forwards the tailnet name as the Host
    allowedHosts: [".ts.net"],
    // the HMR socket of a tailnet page goes to the tailnet port; a local page fails it and
    // falls back to the server's own port
    hmr: process.env.VITE_TAILNET_PORT
      ? { clientPort: Number(process.env.VITE_TAILNET_PORT) }
      : undefined,
  },
  optimizeDeps: {
    // https://vitejs.dev/guide/dep-pre-bundling#monorepos-and-linked-dependencies
    include: ["live_vue", "phoenix", "phoenix_html", "phoenix_live_view"],
  },
  // No server render (config :live_vue, ssr: false): the screens render in the browser only.
  build: {
    manifest: false,
    rollupOptions: {
      input: ["js/app.js", "css/app.css"],
    },
    outDir: "../priv/static",
    emptyOutDir: true,
  },
  // LV Colocated JS and Hooks
  // https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.ColocatedJS.html#module-internals
  resolve: {
    alias: {
      "@": fileURLToPath(new URL(".", import.meta.url)),
      "phoenix-colocated": `${process.env.MIX_BUILD_PATH}/phoenix-colocated`,
    },
  },
  plugins: [
    tailwindcss(),
    vue(),
    liveVuePlugin()
  ]
});
