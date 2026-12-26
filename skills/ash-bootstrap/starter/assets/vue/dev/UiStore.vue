<script setup lang="ts">
import { computed, onMounted, ref, watch } from "vue"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Empty, EmptyDescription, EmptyHeader, EmptyTitle } from "@/components/ui/empty"
import { screens } from "./sample"
import UiParts from "./UiParts.vue"
import UiScreen from "./UiScreen.vue"

/** /dev/ui: every part of the kit, and under them the screens of the project on their samples; "all looks"
    leaves the screens alone, each in every look (docs/ui.md). */
const asked = new URLSearchParams(location.search)
const bare = asked.has("bare")
const screen = asked.get("screen")

const root = document.documentElement
const looks = Object.keys(import.meta.glob("../../css/looks/*.css")).map(path => path.split("/").at(-1)!.replace(".css", ""))
const themes = ["light", "dark"]
const look = ref(root.dataset.look ?? "")
const theme = ref(root.dataset.theme ?? "light")
const touch = ref(asked.has("touch"))
/** The screens in every look, one under another, to choose from: /dev/ui?compare. */
const compare = ref(asked.has("compare"))
const drawn = computed(() => compare.value ? looks : [look.value])

/** The same page in a frame: `what` says which part of it, the look and the theme are those of this page. */
const frame = (what: Record<string, string>) =>
  `/dev/ui?${new URLSearchParams({ look: look.value, theme: theme.value, ...what }).toString()}`
const phone = computed(() => frame({ bare: "", touch: "" }))

function show() {
  root.dataset.look = look.value
  root.dataset.theme = theme.value
  if (touch.value) root.dataset.pointer = "coarse"
  else delete root.dataset.pointer
}
onMounted(show)
watch([look, theme, touch, compare], () => {
  show()
  history.replaceState(history.state, "", frame({ ...(touch.value && { touch: "" }), ...(compare.value && { compare: "" }) }) + location.hash)
})
</script>

<template>
  <UiScreen v-if="screen" :name="screen" :state="asked.get('state') ?? ''" />
  <main v-else-if="bare" class="p-4"><UiParts /></main>
  <div v-else>
    <header class="sticky top-0 z-10 flex flex-wrap items-center gap-x-6 gap-y-2 border-b bg-background px-4 py-3 sm:px-6">
      <h1 class="text-lg font-semibold">Design kit</h1>
      <div class="flex flex-wrap gap-1" role="group" aria-label="Look">
        <Button v-for="name in looks" :key="name" size="sm" :variant="look === name ? 'secondary' : 'ghost'" :aria-pressed="look === name" @click="look = name">{{ name }}</Button>
      </div>
      <div class="flex gap-1" role="group" aria-label="Theme">
        <Button v-for="name in themes" :key="name" size="sm" :variant="theme === name ? 'secondary' : 'ghost'" :aria-pressed="theme === name" @click="theme = name">{{ name }}</Button>
      </div>
      <Button size="sm" :variant="touch ? 'secondary' : 'ghost'" :aria-pressed="touch" @click="touch = !touch">under a finger</Button>
      <Button size="sm" :variant="compare ? 'secondary' : 'ghost'" :aria-pressed="compare" @click="compare = !compare">all looks</Button>
    </header>

    <div v-if="!compare" class="flex items-start gap-8 px-4 py-8 sm:px-6">
      <UiParts class="flex-1" />
      <aside class="sticky top-20 hidden shrink-0 xl:block">
        <h2 class="mb-2 text-sm text-muted-foreground">On a phone, under a finger</h2>
        <iframe :key="phone" :src="phone" title="The parts on a phone" width="390" height="760" class="rounded-lg border" />
      </aside>
    </div>

    <section id="screens" class="space-y-8 border-t px-4 py-8 sm:px-6">
      <h2 class="text-2xl font-semibold">Screens</h2>
      <Empty v-if="screens.length === 0">
        <EmptyHeader>
          <EmptyTitle>No screen has a sample yet</EmptyTitle>
          <EmptyDescription>A sample is the file &lt;Screen&gt;.sample.ts beside the screen: docs/ui.md.</EmptyDescription>
        </EmptyHeader>
      </Empty>
      <template v-for="{ name, states } in screens" :key="name">
        <template v-for="state in Object.keys(states)" :key="state">
          <article v-for="shown in drawn" :key="shown" class="space-y-3">
            <h3 class="flex flex-wrap items-center gap-2 font-semibold">{{ name }} <Badge variant="outline">{{ state }}</Badge> <Badge v-if="compare">{{ shown }}</Badge></h3>
            <div class="flex gap-6">
              <iframe :src="frame({ screen: name, state, look: shown, touch: '' })" :title="`${name}, ${state}, ${shown}, on a phone`" loading="lazy" width="390" height="700" class="max-w-full shrink-0 rounded-lg border" />
              <iframe :src="frame({ screen: name, state, look: shown })" :title="`${name}, ${state}, ${shown}, on a desktop`" loading="lazy" height="700" class="hidden min-w-0 flex-1 rounded-lg border lg:block" />
            </div>
          </article>
        </template>
      </template>
    </section>
  </div>
</template>
