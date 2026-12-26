<script setup lang="ts">
import { computed } from "vue"
import PostForm from "@/components/PostForm.vue"
import { Button } from "@/components/ui/button"
import { Field, FieldDescription, FieldError, FieldLabel } from "@/components/ui/field"
import { Input } from "@/components/ui/input"
import { words } from "./login-words"

const props = defineProps<{
  /** What was typed before the refusal. */
  email: string
  /** The field that was refused, "taken" and "too_many" by their names, "form" when it is none of them. */
  refused: string | null
  /** The page that was asked for. */
  back: string
}>()

const errors = computed(() => ({
  email: props.refused === "taken" ? words.taken : props.refused === "email" ? words.badEmail : null,
  password: props.refused === "password" ? words.passwordRule : null,
  again: props.refused === "password_confirmation" ? words.differs : null,
}))
const other = computed(() => props.refused && !Object.values(errors.value).some(Boolean))
</script>

<template>
  <div class="mx-auto max-w-sm space-y-6">
    <h1 class="text-2xl font-semibold">{{ words.register }}</h1>

    <PostForm action="/auth/user/password/register" class="space-y-4">
      <input type="hidden" name="return_to" :value="back">
      <Field :data-invalid="!!errors.email">
        <FieldLabel for="email">{{ words.email }}</FieldLabel>
        <Input id="email" name="user[email]" type="email" autocomplete="username" required :default-value="email" :aria-invalid="!!errors.email" aria-describedby="email-error" />
        <FieldError v-if="errors.email" id="email-error">{{ errors.email }}</FieldError>
      </Field>
      <Field :data-invalid="!!errors.password">
        <FieldLabel for="password">{{ words.password }}</FieldLabel>
        <Input id="password" name="user[password]" type="password" autocomplete="new-password" required minlength="8" :aria-invalid="!!errors.password" aria-describedby="password-error" />
        <FieldError v-if="errors.password" id="password-error">{{ errors.password }}</FieldError>
        <FieldDescription v-else>{{ words.passwordRule }}</FieldDescription>
      </Field>
      <Field :data-invalid="!!errors.again">
        <FieldLabel for="again">{{ words.again }}</FieldLabel>
        <Input id="again" name="user[password_confirmation]" type="password" autocomplete="new-password" required minlength="8" :aria-invalid="!!errors.again" aria-describedby="again-error" />
        <FieldError v-if="errors.again" id="again-error">{{ errors.again }}</FieldError>
      </Field>
      <p v-if="other" role="alert" class="text-sm text-destructive">{{ refused === "too_many" ? words.tooMany : words.failed }}</p>
      <Button type="submit" class="w-full">{{ words.register }}</Button>
    </PostForm>

    <p class="text-sm text-muted-foreground">
      {{ words.haveAccount }}
      <a :href="`/sign-in?return_to=${encodeURIComponent(back)}`" class="text-foreground underline">{{ words.signIn }}</a>
    </p>
  </div>
</template>
