<script setup lang="ts">
import { ref } from "vue"
import { Archive, Bell, CircleAlert, CircleCheck, Copy, Ellipsis, FileText, Inbox, Pencil, Plus, Trash2, TriangleAlert } from "@lucide/vue"
import { Alert, AlertDescription, AlertTitle } from "@/components/ui/alert"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Card, CardAction, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from "@/components/ui/card"
import { Checkbox } from "@/components/ui/checkbox"
import { Dialog, DialogClose, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle, DialogTrigger } from "@/components/ui/dialog"
import { DropdownMenu, DropdownMenuCheckboxItem, DropdownMenuContent, DropdownMenuItem, DropdownMenuLabel, DropdownMenuSeparator, DropdownMenuTrigger } from "@/components/ui/dropdown-menu"
import { Empty, EmptyContent, EmptyDescription, EmptyHeader, EmptyMedia, EmptyTitle } from "@/components/ui/empty"
import { Field, FieldContent, FieldDescription, FieldError, FieldGroup, FieldLabel, FieldLegend, FieldSet } from "@/components/ui/field"
import { Input } from "@/components/ui/input"
import { Item, ItemActions, ItemContent, ItemDescription, ItemGroup, ItemMedia, ItemSeparator, ItemTitle } from "@/components/ui/item"
import { Label } from "@/components/ui/label"
import { Select, SelectContent, SelectGroup, SelectItem, SelectLabel, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Separator } from "@/components/ui/separator"
import { Sheet, SheetContent, SheetDescription, SheetFooter, SheetHeader, SheetTitle, SheetTrigger } from "@/components/ui/sheet"
import { Switch } from "@/components/ui/switch"
import { Textarea } from "@/components/ui/textarea"

/** Every part in every variant and state. A new part gets a section here: samples.test.ts asks for it. */
const buttons = ["default", "secondary", "outline", "ghost", "link", "destructive"] as const
const sizes = ["xs", "sm", "default", "lg"] as const
const iconSizes = ["icon-xs", "icon-sm", "icon", "icon-lg"] as const
const badges = ["default", "secondary", "outline", "success", "warning", "destructive"] as const
const alerts = [
  ["default", Bell, "A new version is ready"],
  ["success", CircleCheck, "The order is paid"],
  ["warning", TriangleAlert, "Two days are left"],
  ["destructive", CircleAlert, "The file was not saved"],
] as const
const items = ["default", "outline", "muted"] as const
const pinned = ref(true)
// the classes in full: Tailwind finds them by reading the file
const grounds = [
  ["background", "bg-background text-foreground"],
  ["card", "bg-card text-card-foreground"],
  ["muted", "bg-muted text-muted-foreground"],
  ["accent", "bg-accent text-accent-foreground"],
  ["secondary", "bg-secondary text-secondary-foreground"],
  ["primary", "bg-primary text-primary-foreground"],
  ["success", "bg-success text-success-foreground"],
  ["warning", "bg-warning text-warning-foreground"],
  ["destructive", "bg-destructive text-destructive-foreground"],
] as const
const charts = ["bg-chart-1", "bg-chart-2", "bg-chart-3", "bg-chart-4", "bg-chart-5"]
</script>

<template>
  <div class="min-w-0 space-y-12">
    <section id="text" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Text and colours</h2>
      <h3 class="text-4xl font-bold">Heading 1, 2, 3</h3>
      <h3 class="text-2xl font-semibold">Съешь ещё этих булок</h3>
      <p class="text-lg font-semibold">Lead text, text-lg</p>
      <p>Body text: the quick brown fox jumps over the lazy dog, 1 250 ₽.</p>
      <p class="text-sm">Small text, text-sm. <span class="text-muted-foreground">Muted text beside it.</span></p>
      <p class="flex flex-wrap gap-4 text-sm font-medium">
        <span class="text-primary">text-primary</span>
        <span class="text-success">text-success</span>
        <span class="text-warning">text-warning</span>
        <span class="text-destructive">text-destructive</span>
      </p>
      <div class="flex flex-wrap gap-2">
        <span v-for="[name, colors] in grounds" :key="name" class="rounded-md border px-3 py-2 text-sm" :class="colors">{{ name }}</span>
      </div>
      <div class="flex gap-2"><span v-for="chart in charts" :key="chart" class="size-8 rounded-md" :class="chart" /></div>
    </section>

    <section id="header" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">The head of a screen: one main action, the rest under More</h2>
      <div class="flex flex-wrap items-start justify-between gap-3">
        <h3 class="flex-1 basis-64 text-2xl font-semibold">A long name of a thing is shown in full, on two lines if it has to</h3>
        <div class="flex gap-2">
          <Button><Plus />New report</Button>
          <DropdownMenu>
            <DropdownMenuTrigger as-child><Button variant="outline" size="icon" aria-label="More"><Ellipsis /></Button></DropdownMenuTrigger>
            <DropdownMenuContent align="end">
              <DropdownMenuLabel>Report</DropdownMenuLabel>
              <DropdownMenuItem><Pencil />Rename</DropdownMenuItem>
              <DropdownMenuItem><Copy />Copy</DropdownMenuItem>
              <DropdownMenuItem disabled><Archive />Archive</DropdownMenuItem>
              <DropdownMenuCheckboxItem v-model="pinned">Pinned</DropdownMenuCheckboxItem>
              <DropdownMenuSeparator />
              <DropdownMenuItem variant="destructive"><Trash2 />Delete</DropdownMenuItem>
            </DropdownMenuContent>
          </DropdownMenu>
        </div>
      </div>
    </section>

    <section id="button" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Button</h2>
      <div class="flex flex-wrap items-center gap-2"><Button v-for="variant in buttons" :key="variant" :variant="variant">{{ variant }}</Button></div>
      <div class="flex flex-wrap items-center gap-2"><Button v-for="variant in buttons" :key="variant" :variant="variant" disabled>{{ variant }}</Button></div>
      <div class="flex flex-wrap items-center gap-2"><Button v-for="size in sizes" :key="size" :size="size" variant="outline"><Plus />size {{ size }}</Button></div>
      <div class="flex flex-wrap items-center gap-2"><Button v-for="size in iconSizes" :key="size" :size="size" variant="outline" :aria-label="size"><Pencil /></Button></div>
    </section>

    <section id="badge" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Badge</h2>
      <div class="flex flex-wrap gap-2"><Badge v-for="variant in badges" :key="variant" :variant="variant">{{ variant }}</Badge></div>
    </section>

    <section id="form" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Field, Input, Textarea, Select, Checkbox, Switch</h2>
      <form class="grid gap-8 lg:grid-cols-2" @submit.prevent>
        <FieldGroup>
          <Field>
            <FieldLabel for="ui-name">Name</FieldLabel>
            <Input id="ui-name" placeholder="What is it called?" />
            <FieldDescription>Everybody sees it.</FieldDescription>
          </Field>
          <Field data-invalid="true">
            <FieldLabel for="ui-mail">Email</FieldLabel>
            <Input id="ui-mail" type="email" model-value="anna@" aria-invalid="true" aria-describedby="ui-mail-error" />
            <FieldError id="ui-mail-error">Write the whole address, with what comes after the @.</FieldError>
          </Field>
          <Field>
            <FieldLabel for="ui-about">About</FieldLabel>
            <Textarea id="ui-about" placeholder="A few words" />
          </Field>
          <Field>
            <FieldLabel for="ui-kind">Kind</FieldLabel>
            <Select>
              <SelectTrigger id="ui-kind"><SelectValue placeholder="Choose one" /></SelectTrigger>
              <SelectContent>
                <SelectGroup>
                  <SelectLabel>Kinds</SelectLabel>
                  <SelectItem value="one">Report</SelectItem>
                  <SelectItem value="two">Invoice</SelectItem>
                  <SelectItem value="three" disabled>Letter</SelectItem>
                </SelectGroup>
              </SelectContent>
            </Select>
          </Field>
          <Field orientation="horizontal">
            <Button type="submit">Save</Button>
            <Button type="button" variant="ghost">Cancel</Button>
          </Field>
        </FieldGroup>
        <FieldGroup>
          <Field data-disabled="true">
            <FieldLabel for="ui-off">Disabled</FieldLabel>
            <Input id="ui-off" model-value="Cannot be changed" disabled />
          </Field>
          <Field>
            <FieldLabel for="ui-file">File</FieldLabel>
            <Input id="ui-file" type="file" />
          </Field>
          <FieldSet>
            <FieldLegend variant="label">Tell me about</FieldLegend>
            <FieldGroup data-slot="checkbox-group">
              <Field orientation="horizontal"><Checkbox id="ui-c1" :default-value="true" /><FieldLabel for="ui-c1">Answers</FieldLabel></Field>
              <Field orientation="horizontal"><Checkbox id="ui-c2" /><FieldLabel for="ui-c2">News</FieldLabel></Field>
              <Field orientation="horizontal" data-disabled="true"><Checkbox id="ui-c3" disabled /><FieldLabel for="ui-c3">Nothing at all</FieldLabel></Field>
            </FieldGroup>
          </FieldSet>
          <Field orientation="horizontal">
            <FieldContent>
              <FieldLabel for="ui-s1">Public link</FieldLabel>
              <FieldDescription>Anybody with the link can read it.</FieldDescription>
            </FieldContent>
            <Switch id="ui-s1" :default-value="true" />
          </Field>
          <div class="flex items-center gap-3"><Switch id="ui-s2" /><Label for="ui-s2">Off</Label><Switch id="ui-s3" disabled /><Label for="ui-s3">Disabled</Label></div>
        </FieldGroup>
      </form>
    </section>

    <section id="card" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Card</h2>
      <Card class="max-w-md">
        <CardHeader>
          <CardTitle>Monthly report</CardTitle>
          <CardDescription>Sent on the first day of the month.</CardDescription>
          <CardAction><Badge variant="success">Ready</Badge></CardAction>
        </CardHeader>
        <CardContent><p class="text-3xl font-semibold tabular-nums">1 284</p></CardContent>
        <Separator />
        <CardFooter><Button variant="outline">Open</Button></CardFooter>
      </Card>
    </section>

    <section id="item" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Item: a row of a list</h2>
      <Card class="py-0">
        <ItemGroup>
          <template v-for="(name, index) in ['Contract with the landlord', 'Notes of the meeting']" :key="name">
            <ItemSeparator v-if="index > 0" />
            <Item role="listitem">
              <ItemMedia variant="icon"><FileText /></ItemMedia>
              <ItemContent>
                <ItemTitle>{{ name }}</ItemTitle>
                <ItemDescription>Changed yesterday</ItemDescription>
              </ItemContent>
              <ItemActions><Button variant="ghost" size="icon" aria-label="More"><Ellipsis /></Button></ItemActions>
            </Item>
          </template>
        </ItemGroup>
      </Card>
      <div class="grid gap-2">
        <Item v-for="variant in items" :key="variant" as="button" :variant="variant" size="sm" class="text-left">
          <ItemContent><ItemTitle>{{ variant }}, sm, pressed whole</ItemTitle></ItemContent>
        </Item>
      </div>
    </section>

    <section id="empty" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Empty: a list with nothing in it</h2>
      <Empty>
        <EmptyHeader>
          <EmptyMedia variant="icon"><Inbox /></EmptyMedia>
          <EmptyTitle>No reports yet</EmptyTitle>
          <EmptyDescription>A report gathers the numbers of a month on one page.</EmptyDescription>
        </EmptyHeader>
        <EmptyContent><Button><Plus />New report</Button></EmptyContent>
      </Empty>
    </section>

    <section id="alert" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Alert</h2>
      <Alert v-for="[variant, icon, title] in alerts" :key="variant" :variant="variant" role="note">
        <component :is="icon" />
        <AlertTitle>{{ title }}</AlertTitle>
        <AlertDescription>What it means and what to do about it.</AlertDescription>
      </Alert>
    </section>

    <section id="window" class="space-y-4">
      <h2 class="text-sm text-muted-foreground">Dialog and Sheet</h2>
      <div class="flex flex-wrap gap-2">
        <Dialog>
          <DialogTrigger as-child><Button variant="outline">Open a dialog</Button></DialogTrigger>
          <DialogContent>
            <DialogHeader>
              <DialogTitle>Delete the report?</DialogTitle>
              <DialogDescription>It goes for everybody, and it does not come back.</DialogDescription>
            </DialogHeader>
            <DialogFooter>
              <DialogClose as-child><Button variant="outline">Keep</Button></DialogClose>
              <DialogClose as-child><Button variant="destructive">Delete</Button></DialogClose>
            </DialogFooter>
          </DialogContent>
        </Dialog>
        <Sheet v-for="side in ['right', 'bottom'] as const" :key="side">
          <SheetTrigger as-child><Button variant="outline">Open a sheet, {{ side }}</Button></SheetTrigger>
          <SheetContent :side="side">
            <SheetHeader>
              <SheetTitle>Filter</SheetTitle>
              <SheetDescription>Only what matches is shown.</SheetDescription>
            </SheetHeader>
            <div class="px-4"><Field><FieldLabel :for="`ui-${side}`">Name</FieldLabel><Input :id="`ui-${side}`" /></Field></div>
            <SheetFooter><Button>Apply</Button></SheetFooter>
          </SheetContent>
        </Sheet>
      </div>
    </section>
  </div>
</template>
