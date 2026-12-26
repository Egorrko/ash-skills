<script setup lang="ts">
import { computed, reactive, ref } from "vue"
import PostForm from "@/components/PostForm.vue"
import { Button } from "@/components/ui/button"
import { Field, FieldDescription, FieldError, FieldLabel } from "@/components/ui/field"
import { Input } from "@/components/ui/input"
import { accountLive } from "@/lib/screens/account-live"
import { type Refusal, useScreen } from "@/lib/screens/screen"
import { words } from "./login-words"

const props = defineProps<{ user: { id: string; email: string } }>()
const { act, pending } = useScreen(accountLive, props)

const draft = reactive({ currentPassword: "", password: "" })
const refused = ref<Refusal | null>(null)
async function save() {
  const reply = await act.change_password({ id: props.user.id, ...draft }, { quiet: true })
  refused.value = reply.ok ? null : reply
}

// the server answers in the words of Ash, the page in its own
const errors = computed(() => ({
  current: refused.value?.field === "currentPassword" ? words.wrongPassword : refused.value?.code === "too_many" ? words.tooMany : null,
  password: refused.value?.field === "password" ? words.passwordRule : null,
}))
const other = computed(() => refused.value && !errors.value.current && !errors.value.password)
</script>

<template>
  <div class="mx-auto max-w-sm space-y-8">
    <div class="space-y-4">
      <h1 class="text-2xl font-semibold wrap-break-word">{{ user.email }}</h1>
      <PostForm action="/sign-out">
        <Button type="submit" variant="outline">{{ words.signOut }}</Button>
      </PostForm>
    </div>

    <form class="space-y-4" @submit.prevent="save">
      <h2 class="text-lg font-semibold">{{ words.changePassword }}</h2>
      <!-- a password manager learns from it whose password this is -->
      <input type="hidden" autocomplete="username" :value="user.email">
      <Field :data-invalid="!!errors.current">
        <FieldLabel for="current">{{ words.currentPassword }}</FieldLabel>
        <Input id="current" v-model="draft.currentPassword" type="password" autocomplete="current-password" required :aria-invalid="!!errors.current" aria-describedby="current-error" />
        <FieldError v-if="errors.current" id="current-error">{{ errors.current }}</FieldError>
      </Field>
      <Field :data-invalid="!!errors.password">
        <FieldLabel for="password">{{ words.newPassword }}</FieldLabel>
        <Input id="password" v-model="draft.password" type="password" autocomplete="new-password" required minlength="8" :aria-invalid="!!errors.password" aria-describedby="password-error" />
        <FieldError v-if="errors.password" id="password-error">{{ errors.password }}</FieldError>
        <FieldDescription v-else>{{ words.passwordRule }}</FieldDescription>
      </Field>
      <p v-if="other" role="alert" class="text-sm text-destructive">{{ words.failed }}</p>
      <Button type="submit" :disabled="pending.change_password">{{ words.changePassword }}</Button>
    </form>
  </div>
</template>
