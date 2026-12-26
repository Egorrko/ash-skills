# The design kit

A screen is put together from the parts of `assets/components/ui` on the tokens of a look. Open
`/dev/ui` first: every part in every variant and state, the same parts on a phone, and under them
every screen of the project on its sample. `?look=<name>` and `?theme=dark` work on any page in dev;
`/dev/ui?compare` shows the screens alone, each in every look.

## Where things are

| Path | What it holds |
| --- | --- |
| `assets/css/tokens.css` | the names: colour roles, corners, shadows, the height of a control |
| `assets/css/looks/<name>.css` | the values of one look: letters, shape, density, colours of both themes |
| `assets/css/fonts/`, `assets/fonts/` | the `@font-face` of a font; its files and licence, put there by `bin/font` |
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
is in it by itself; `bin/walk /orders/1` opens one page, `--as <name>` signs in (a page that sends away
whoever is in, the sign-in, is then walked as a stranger), `--look <name>` takes another look. A line is
a page, a size, a theme, an element, what is wrong and how to mend it:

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
   section to add to `UiParts.vue`. Then give it the shape of the look: `rounded-control` on what is
   pressed, `border-(length:--line)` on a surface, `border-(length:--control-line)` on a control.
3. An element to press that is drawn smaller than a finger gets `touch-target`, a row of a menu `min-h-touch`.

A part the project has already is edited in place: `add --overwrite` takes these changes away.
A treatment that a part lacks becomes its variant, not classes on one screen.

## The look

`config :app_template, look: "<name>"` in `config/config.exs` names a file of `assets/css/looks`. A look is
an idea first and values second. `workbench` and `playground` are samples: they show what a file holds. A
product stands on a look of its own, and `looks.test.ts` is red until it does.

### The idea

Four lines in `docs/product/ui.md`, "The look":

- **Like:** one thing from the world of the people who will use it, named so exactly that its colours and
  letters can be looked up. "A tide table on the wall of a harbour office", not "clean and modern".
- **Mood:** two words that are not synonyms.
- **Remembered:** the one thing a person would describe to a friend. Everything else keeps quiet.
- **Never:** three things this look does not have, the first one your own habit (below).

Answer these before you write them; the answers are in `docs/product/`, or with the owner:

1. Where is the person when it is open: in what light, with what in the hands, for a minute or for a day?
2. What did they use for this before a program: a book, a board, a tag, a ticket? How was it printed or
   painted?
3. What do they touch all day, and what colour is it really? Name the material, not the mood.
4. What must be found in one second? That gets the strong colour, and nothing else does.
5. How does every other product of this kind look? Write it down: that is your habit speaking.

The habit is what comes first to anyone: teal, blue or violet for the main action, Inter, white cards with a
soft shadow on pale grey, everything rounded alike. It goes into **Never** unless an answer above asks for
it by name.

### Three looks, one is chosen

1. **Start from the main screen** of the product with its `.sample.ts`: a look is judged on it, not on
   buttons.
2. **Take three ideas from three different answers**, say the place, the old tool and the material: one idea
   in three colours is one look. Any two of them differ in at least four rows of the table below.
3. **Write each** as `assets/css/looks/<name>.css`, the name from its idea: copy a sample for the list of
   the names, change its `[data-look=...]` in every block, import it in `app.css`, and decide every value
   again from the idea.
4. `npx vitest run assets/css/looks.test.ts` names a missing value and a text that is hard to read;
   `bin/walk --look <name>` says what the look broke on a screen.
5. **Look at `/dev/ui?compare`**, light and dark, with your eyes half closed. If two could be taken for one
   another, or a look would suit another trade as well, go back to its **Like**.
6. **The owner names one.** Give the link and the three ideas in a line each. With no owner to ask, choose
   the one that answers question 4 best and write it to `docs/product/questions.md` as
   `decision-to-confirm`, with the two others in words.
7. **Leave only that one**: its name in `config/config.exs`, its idea in `docs/product/ui.md`. Delete the
   other files of `looks/`, the samples too, their `@import` in `app.css` and the fonts only they used; the
   test names what is left over.

### From the idea to the values

| What | Names | From one end to the other |
| --- | --- | --- |
| Letters of the text | `--font-sans`, `--text-*`, `--font-weight-medium`, `--font-weight-semibold` | narrow and matter-of-fact, wide and friendly, a serif to read |
| Letters of headings | `--heading-font`, `-weight`, `-tracking`, `-case`; `--text-2xl` and the like, `--text-2xl--line-height` | the same as the text, or a voice of its own: a slab, a stencil, capitals, 400 or 900 |
| What parts a surface from the page | `--line`, `--card` against `--background`, `--shade-low` | one of: a line, a fill, a shadow, nothing. All three at once is the habit |
| A row of a list | `--row-line` | `1px` a box, `0 0 1px` a ruled line (with `--radius: 0`), `0 0 0 4px` an edge, `0` only its fill |
| Controls | `--control-radius`, `--control-line`, `--field`, `--shade-control` | square, or a pill by `999px`; an outline, or a filled field; flat, or raised by a hard shadow |
| Badges | `--badge-fill`, `--badge-line`, `--badge-radius` | `100%` a solid plate, some `12%` a tint, `0%` a stamp with its line, or bare words without |
| Density | `--spacing`, `--control`, `--radius` | a table for a day of work, or a page for one minute |
| Colour | the roles, in both themes | the ground first: it covers the most and may have a colour. Then the main action, then the rest quieter |

- **The dark theme is the same thing at night**, not the light one inverted: the ground keeps its hue.
- **`success`, `warning` and `destructive` keep their meaning**: green, amber and red, tuned to the ground.
  A main action in one of these hues takes its meaning away.
- **`--border` and `--input` are colours too**: a line in the colour of the text is ink, a pale one is a
  hint.
- A denser look gets roomier under a finger: the last two blocks of `workbench.css`.
- An idea that needs what no name gives is a new name: here, in every look, in `SHAPE` of `looks.test.ts`,
  and read by the parts. A class on one screen is not a look.

### A font

`bin/font` lists the open fonts that have Cyrillic, by kind; `bin/font <name>` takes one with its licence
into the project and says what to write. A page asks no other server for it. One font is enough, two is the
most: the second is for the headings. Choose by the idea and read the longest words of the product in it on
the screen: some fonts draw the Bulgarian letters, where a Russian "д" looks like a "g".

## An exception

A rule in the way most often means a missing part or a missing token. When the code is right as it
is, the exception is a block at the end of `eslint.config.mjs`: the file, the rule, the reason.
