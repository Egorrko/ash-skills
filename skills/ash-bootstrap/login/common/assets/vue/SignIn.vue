<script setup lang="ts">
import PostForm from "@/components/PostForm.vue"
import { Button } from "@/components/ui/button"
import { Field, FieldError, FieldLabel } from "@/components/ui/field"
import { Input } from "@/components/ui/input"
import { words } from "./login-words"

defineProps<{
  /** What was typed before the refusal. */
  email: string
  /** Why it was refused: "too_many", anything else is a wrong email or password. */
  refused: string | null
  /** The password has just been changed. */
  changed: boolean
  /** The page that was asked for. */
  back: string
}>()
</script>

<template>
  <div class="mx-auto max-w-sm space-y-6">
    <h1 class="text-2xl font-semibold">{{ words.signIn }}</h1>
    <p v-if="changed" role="status" class="text-sm text-success">{{ words.changed }}</p>

    <PostForm action="/auth/user/password/sign_in" class="space-y-4">
      <input type="hidden" name="return_to" :value="back">
      <Field>
        <FieldLabel for="email">{{ words.email }}</FieldLabel>
        <Input id="email" name="user[email]" type="email" autocomplete="username" required :default-value="email" />
      </Field>
      <Field :data-invalid="!!refused">
        <FieldLabel for="password">{{ words.password }}</FieldLabel>
        <Input id="password" name="user[password]" type="password" autocomplete="current-password" required :aria-invalid="!!refused" aria-describedby="password-error" />
        <FieldError v-if="refused" id="password-error">{{ refused === "too_many" ? words.tooMany : words.wrong }}</FieldError>
      </Field>
      <Button type="submit" class="w-full">{{ words.signIn }}</Button>
    </PostForm>
    <!-- [open] -->

    <p class="text-sm text-muted-foreground">
      {{ words.noAccount }}
      <a :href="`/register?return_to=${encodeURIComponent(back)}`" class="text-foreground underline">{{ words.register }}</a>
    </p>
    <!-- [/open] -->
  </div>
</template>
