# The design kit

A screen is put together from the parts of `assets/components/ui` on the tokens of a look. Open
`/dev/ui` first: every part in every variant and state, the same parts on a phone, and under them
every screen of the project on its sample. `?look=<name>` and `?theme=dark` work on any page in dev.

## Where things are

| Path | What it holds |
| --- | --- |
| `assets/css/tokens.css` | the names: colour roles, corners, shadows, the height of a control |
| `assets/css/looks/<name>.css` | the values of one look: font, colours of both themes, sizes, density |
| `assets/components/ui/` | the parts: shadcn-vue, project code, edited in place |
| `assets/vue/<Screen>.sample.ts` | the props a screen is shown with on `/dev/ui`, by state |
| `assets/vue/dev/UiParts.vue` | the parts on `/dev/ui` |
| `eslint.config.mjs`, `kit` | what a screen may not write, and what to write instead |

The names are those of Tailwind and shadcn, only the values differ. Beyond them: `success` and
`warning` beside `destructive`. `text-<state>` is a text on the page, `bg-<state>` with
`text-<state>-foreground` is a fill. Spacing takes the steps 0, 0.5, 1, 2, 3, 4, 6, 8, 12, 16.

## A screen

- **One main action**: one `Button` of the default variant, the thing the screen is opened for. The
  others are `outline` or `ghost`.
- **The name is shown in full.** Beside it stand at most two actions; the rest go under "More", a
  `DropdownMenu` on an `Ellipsis` button, the one that deletes last. The head on `/dev/ui` is the pattern.
- **A list has its empty state**: `Empty` with what will be here and the action that fills it.
- **A row** is an `Item`; pressed whole, `<Item as="button">`.
- **A control has no height on a screen.** The part takes it from the token `--control`, and under a
  finger (`pointer: coarse`) it is 44 px or more.
- **An error stands at its field**: `Field` with `data-invalid`, the control with `aria-invalid`,
  `FieldError` under it. A refusal of the server names the input:

  ```ts
  const refused = ref<Refusal | null>(null)
  async function save() {
    const reply = await act.create_thing(input, { quiet: true })
    refused.value = reply.ok ? null : reply // refused.value?.field === "name"
  }
  ```

  A refusal without a `field` is shown beside the button that sent the form.

## The sample of a screen

`Orders.sample.ts` beside `Orders.vue`, the props by state; the type keeps it true to the screen:

```ts
import type Orders from "./Orders.vue"

type Props = InstanceType<typeof Orders>["$props"]
export default { filled: { orders: [{ id: "1", name: "Tea" }] }, empty: { orders: [] } } satisfies Record<string, Props>
```

There is no server behind a sample: an act is refused with "A sample: nothing is saved.", so the
place of an error can be seen too.

## The walk

`bin/walk`, with the dev server running, opens `/dev/ui`, every state of every sample and the pages whose
path has no parameter, at 1440x900 and at 390x844 under a finger, light and dark. A new sample or route
is in it by itself; `bin/walk /orders/1` opens one page, `--as <name>` signs in
(a page that sends away whoever is in, the sign-in, is then walked as a stranger). A line is a page, a
size, a theme, an element, what is wrong and how to mend it:

- a page that scrolls sideways; a table or code that scrolls by itself is right;
- text cut without an ellipsis, a heading cut at all (a cut that is meant has the whole text in
  `title`), text that runs out of its box;
- under a finger, less than 44 px to press, `touch-target` and the label counted in;
- WCAG A and AA by axe-core: contrast, names, labels;
- an error in the console, a page that does not answer or draw itself.

It clicks nothing: what is in a closed dialog or menu you open and look at yourself. It needs a server,
so `mix precommit` does not run it: run it before you show a screen.

## A new part

1. `npx shadcn-vue@latest add <name> --yes`, then
   `grep -rl 'from "cn"' assets/components | xargs -r sed -i 's#from "cn"#from "@/lib/utils"#'` and
   `npm uninstall cn`: the CLI writes a wrong import.
2. `npx vitest run assets/vue/samples.test.ts` names what is left: a height to put on the token, a
   section to add to `UiParts.vue`.
3. An element to press that is drawn smaller than a finger gets `touch-target`, a row of a menu `min-h-touch`.

A part the project has already is edited in place: `add --overwrite` takes these changes away.
A treatment that a part lacks becomes its variant, not classes on one screen.

## The look

- **Choose:** `config :app_template, look: "workbench"` in `config/config.exs`. `workbench` is dense, cool
  and square, for long work; `playground` is roomy, bright and round, for something to enjoy.
- **Change:** edit the values in its file; `assets/css/looks.test.ts` keeps every text at 4.5 to 1 on
  its ground.
- **Add:** copy a file of `looks/`, rename its `[data-look=...]`, import it in `app.css`. Fonts are
  `woff2` files in `assets/fonts` with their licence, Cyrillic included.

## An exception

A rule in the way most often means a missing part or a missing token. When the code is right as it
is, the exception is a block at the end of `eslint.config.mjs`: the file, the rule, the reason.
