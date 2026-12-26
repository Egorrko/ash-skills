<script setup lang="ts">
import { provide } from "vue"
import { sampleLive, screens } from "./sample"

/** One screen on its sample, alone on the page: /dev/ui shows it in a frame of the width it needs. */
const props = defineProps<{ name: string; state: string }>()
// LiveVue's inject key for the hook (live_vue/assets/use.ts)
provide("_live_vue", sampleLive)

const screen = screens.find(({ name }) => name === props.name)
</script>

<template>
  <main class="min-h-dvh px-4 py-8 sm:px-6">
    <component :is="screen.component" v-if="screen" v-bind="screen.states[state]" />
    <p v-else>No sample of {{ name }}.</p>
  </main>
</template>
