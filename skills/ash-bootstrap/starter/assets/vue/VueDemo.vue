<script setup lang="ts">
import { computed, ref } from "vue"
import { Info, Plus, Trash2 } from "@lucide/vue"
import { Button } from "@/components/ui/button"
import { useScreen } from "@/lib/screens/screen"
import { vueDemoLive } from "@/lib/screens/vue-demo-live"

type FilterType = "all" | "active" | "completed"

const props = defineProps<{
  todos: Array<{ id: string; text: string; completed: boolean }>
}>()

const text = ref("")
// data: the props with what the person has just done and the server has not answered yet
const { data, act, error, pending } = useScreen(vueDemoLive, props, {
  add_todo() {
    text.value = ""
  },
})
// the rules of the action, checked here before the server checks them again
const problem = computed(() => act.add_todo.problems({ text: text.value }).text)

// what only this page knows stays on the page
const filter = ref<FilterType>("all")

const filterByType = (type: FilterType) => {
  switch (type) {
    case "active":
      return data.todos.filter(todo => !todo.completed)
    case "completed":
      return data.todos.filter(todo => todo.completed)
    default:
      return data.todos
  }
}
const filteredTodos = computed(() => filterByType(filter.value))
</script>

<template>
  <div class="mx-auto max-w-2xl space-y-8">
    <div class="space-y-2 text-center">
      <h1 class="text-4xl font-bold tracking-tight">Welcome to LiveVue</h1>
      <p class="text-lg text-muted-foreground">Vue components integrated with Phoenix LiveView</p>
    </div>

    <form class="space-y-2" @submit.prevent="act.add_todo({ text })">
      <div class="flex gap-2">
        <input
          v-model="text"
          type="text"
          placeholder="What needs to be done?"
          aria-label="New todo"
          class="h-9 w-full min-w-0 flex-1 rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-xs outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50"
        />
        <Button type="submit" :disabled="!!problem || pending.add_todo"><Plus />Add Todo</Button>
      </div>
      <p v-if="error" role="alert" class="text-xs text-destructive">{{ error }}</p>
      <p v-else-if="text && problem" class="text-xs text-destructive">At most 50 characters.</p>
    </form>

    <div class="flex justify-center gap-1" role="group" aria-label="Filter">
      <Button
        v-for="filterType in ['all', 'active', 'completed'] as FilterType[]"
        :key="filterType"
        size="sm"
        :variant="filter === filterType ? 'default' : 'outline'"
        @click="filter = filterType"
      >
        {{ filterType.charAt(0).toUpperCase() + filterType.slice(1) }}
        ({{ filterByType(filterType).length }})
      </Button>
    </div>

    <ul v-if="filteredTodos.length > 0" class="space-y-2">
      <li
        v-for="todo in filteredTodos"
        :key="todo.id"
        class="flex items-center gap-3 rounded-lg border bg-card px-4 py-3 text-card-foreground"
      >
        <input
          type="checkbox"
          :checked="todo.completed"
          :aria-label="todo.text"
          class="size-4 accent-primary"
          @change="act.complete_todo({ id: todo.id, completed: !todo.completed })"
        />
        <span :class="['flex-1 text-left', todo.completed ? 'text-muted-foreground line-through' : '']">
          {{ todo.text }}
        </span>
        <Button variant="ghost" size="sm" @click="act.delete_todo({ id: todo.id })">
          <Trash2 />Delete
        </Button>
      </li>
    </ul>

    <p v-else class="flex items-center gap-2 rounded-lg border px-4 py-3 text-sm text-muted-foreground">
      <Info class="size-4 shrink-0" />
      {{ filter === "all" ? "No todos yet!" : `No ${filter} todos!` }}
    </p>

    <div class="rounded-lg border bg-muted px-4 py-3 text-sm">
      <h2 class="font-semibold">What the demo shows</h2>
      <ul class="mt-2 list-disc space-y-1 pl-5 text-muted-foreground">
        <li><strong class="text-foreground">data:</strong> the todos are read again when anybody changes one</li>
        <li><strong class="text-foreground">act:</strong> add, complete, delete are Ash actions, no handle_event</li>
        <li><strong class="text-foreground">instant:</strong> a change is shown before the server answers</li>
        <li><strong class="text-foreground">problems:</strong> the form is checked by the rules of the action</li>
      </ul>
    </div>
  </div>
</template>
