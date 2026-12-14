<script setup lang="ts">
import { ref, computed } from "vue"
import { useLiveVue, Form, useLiveForm } from "live_vue"
import { useLiveEvents } from "live_vue_contract"
import { Info, Plus, Trash2 } from "@lucide/vue"
import { Button } from "@/components/ui/button"

type FilterType = "all" | "active" | "completed"

// Props from LiveView - server state
const props = defineProps<{
  todos: Array<{ id: number; text: string; completed: boolean }>
  form: Form<{ text: string }>
}>()

// Phoenix hook instance responsible for syncing this Vue component
const live = useLiveVue()
const events = useLiveEvents<{
  toggle_todo: { payload: { id: number } }
  delete_todo: { payload: { id: number } }
  clear_completed: {}
}>(live)

// Server-side validation using changesets
const { field, submit, isValid } = useLiveForm<{ text: string }>(() => props.form, {
  submitEvent: "add_todo",
  changeEvent: "validate_todo",
  debounceInMiliseconds: 50,
})

const textField = field("text")

// Local client-side state
const filter = ref<FilterType>("all")

const filterByType = (type: FilterType) => {
  switch (type) {
    case "active":
      return props.todos.filter((todo) => !todo.completed)
    case "completed":
      return props.todos.filter((todo) => todo.completed)
    default:
      return props.todos
  }
}
// Computed properties for reactive UI
const filteredTodos = computed(() => filterByType(filter.value))
const completedCount = computed(() => filterByType("completed").length)
</script>

<template>
  <div class="mx-auto max-w-2xl space-y-8">
    <div class="space-y-2 text-center">
      <h1 class="text-4xl font-bold tracking-tight">Welcome to LiveVue</h1>
      <p class="text-lg text-muted-foreground">Vue components integrated with Phoenix LiveView</p>
    </div>

    <form class="space-y-2" @submit.prevent="submit">
      <div class="flex gap-2">
        <input
          v-bind="textField.inputAttrs.value"
          type="text"
          placeholder="What needs to be done?"
          aria-label="New todo"
          class="h-9 w-full min-w-0 flex-1 rounded-md border border-input bg-transparent px-3 py-1 text-sm shadow-xs outline-none placeholder:text-muted-foreground focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50"
        />
        <Button type="submit" :disabled="!isValid"><Plus />Add Todo</Button>
      </div>
      <p
        v-if="(textField.isTouched.value || textField.isDirty.value) && textField.errorMessage.value"
        class="text-xs text-destructive"
      >
        {{ textField.errorMessage }}
      </p>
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
          @change="events.pushEvent('toggle_todo', { id: todo.id })"
        />
        <span :class="['flex-1 text-left', todo.completed ? 'text-muted-foreground line-through' : '']">
          {{ todo.text }}
        </span>
        <Button variant="ghost" size="sm" @click="events.pushEvent('delete_todo', { id: todo.id })">
          <Trash2 />Delete
        </Button>
      </li>
    </ul>

    <p v-else class="flex items-center gap-2 rounded-lg border px-4 py-3 text-sm text-muted-foreground">
      <Info class="size-4 shrink-0" />
      {{ filter === "all" ? "No todos yet!" : `No ${filter} todos!` }}
    </p>

    <div v-if="props.todos.some((todo) => todo.completed)" class="flex items-center justify-between">
      <span class="text-sm text-muted-foreground">{{ completedCount }} completed</span>
      <Button variant="destructive" size="sm" @click="events.pushEvent('clear_completed')">Clear completed</Button>
    </div>

    <div class="rounded-lg border bg-muted px-4 py-3 text-sm">
      <h2 class="font-semibold">LiveVue features demonstrated</h2>
      <ul class="mt-2 list-disc space-y-1 pl-5 text-muted-foreground">
        <li><strong class="text-foreground">Reactive props:</strong> todos flow from server state</li>
        <li><strong class="text-foreground">Server events:</strong> add, toggle, delete send events to LiveView</li>
        <li><strong class="text-foreground">Local state:</strong> the filter buttons work entirely client-side</li>
        <li><strong class="text-foreground">Server-side validation:</strong> Ecto.Changeset</li>
      </ul>
    </div>
  </div>
</template>
