<script setup lang="ts">
/** A form the browser sends itself, for what sets a cookie. The server takes it only with the token of the page. */
defineProps<{ action: string }>()

const token = document.querySelector<HTMLMetaElement>("meta[name='csrf-token']")?.content
</script>

<template>
  <form method="post" :action="action">
    <input type="hidden" name="_csrf_token" :value="token">
    <slot />
  </form>
</template>
