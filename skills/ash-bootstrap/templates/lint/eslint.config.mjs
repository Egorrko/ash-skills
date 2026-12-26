// ESLint: only what oxlint and vue-tsc do not check. oxlint reads the <script> of a
// .vue file but not its template, and oxlint's type-aware rules (oxlint-tsgolint) skip
// .vue files. So this file has the template rules of eslint-plugin-vue, the
// accessibility rules a template can break, and the type-aware rules for <script> in .vue.
import { plugin as shadcn } from "@shadcn/lint"
import vue from "eslint-plugin-vue"
import a11y from "eslint-plugin-vuejs-accessibility"
import vueParser from "vue-eslint-parser"
import tseslint from "typescript-eslint"

// The same promise and type rules .oxlintrc.types.json applies to .ts files.
const typeRules = {
  "@typescript-eslint/await-thenable": "error",
  "@typescript-eslint/no-floating-promises": "error",
  "@typescript-eslint/no-misused-promises": "error",
  "@typescript-eslint/switch-exhaustiveness-check": ["error", { considerDefaultExhaustiveForUnions: true }],
  "@typescript-eslint/no-for-in-array": "error",
  "@typescript-eslint/no-implied-eval": "error",
  "@typescript-eslint/no-base-to-string": "error",
  "@typescript-eslint/prefer-promise-reject-errors": "error",
  "@typescript-eslint/only-throw-error": "error",
  "@typescript-eslint/restrict-plus-operands": "error",
  "@typescript-eslint/no-unsafe-enum-comparison": "error",
  "@typescript-eslint/no-array-delete": "error",
  "@typescript-eslint/no-duplicate-type-constituents": "error",
  "@typescript-eslint/require-array-sort-compare": ["error", { ignoreStringArrays: true }],
  "@typescript-eslint/prefer-find": "error",
  "@typescript-eslint/no-unnecessary-template-expression": "error",
}

// The design kit (docs/ui.md): a screen is made of the parts of components/ui on the tokens of
// css/tokens.css. Each message names what to write instead. An exception is a block at the end of
// this file, with its reason.
const CONTROLS = "^(Button|Input|Textarea|SelectTrigger|SelectItem|Checkbox|Switch|DropdownMenuItem)$"
const BOXES = "^(Card|CardHeader|CardContent|CardFooter|DialogContent|SheetContent|Empty|EmptyContent|FieldSet|FieldGroup|ItemGroup)$"

/** The steps of spacing that are not in the row 0, 0.5, 1, 2, 3, 4, 6, 8, 12, 16, and their neighbours. */
const STEPS = { "1.5": "1 or 2", "2.5": "2 or 3", "3.5": "3 or 4", 5: "4 or 6", 7: "6 or 8", 9: "8", 10: "8 or 12", 11: "12", 13: "12", 14: "12 or 16", 15: "16", "[0-9]+.(25|75)": "the nearest of them" }

/** Finds a class by a regular expression in class="..." and in :class. */
const classes = (pattern, message) => ["VLiteral", "VExpressionContainer Literal", "VExpressionContainer TemplateElement"].map(node => ({
  selector: `VAttribute:matches([key.name='class'], [key.argument.name='class']) ${node}[${node.endsWith("TemplateElement") ? "value.raw" : "value"}=/${pattern}/]`,
  message,
}))

const kit = {
  "vue/no-restricted-syntax": ["error",
    { selector: "VElement[rawName='button']", message: "Take <Button> from @/components/ui/button; a row that is pressed whole is <Item as=\"button\">." },
    { selector: "VElement[rawName='input']:not(:has(VAttribute[key.name='type'][value.value='hidden']))", message: "Take <Input>, <Checkbox> or <Switch> from @/components/ui, inside a <Field>." },
    { selector: "VElement[rawName='textarea']", message: "Take <Textarea> from @/components/ui/textarea, inside a <Field>." },
    { selector: "VElement[rawName='select']", message: "Take <Select> from @/components/ui/select, inside a <Field>." },
    { selector: "VElement[rawName='dialog']", message: "Take <Dialog> or <Sheet> from @/components/ui." },
    { selector: "VAttribute[directive=false][key.name='style']", message: "Write Tailwind classes on the tokens of css/tokens.css instead of a style; a value that is computed goes in :style." },
    ...Object.entries(STEPS).flatMap(([step, near]) => classes(
      String.raw`(^|[\s:!-])([pm][trblxyse]?|gap|gap-[xy]|space-[xy])-${step.replace(".", "[.]")}(?![\d.])`,
      `Spacing ${/^[\d.]+$/.test(step) ? `step ${step}` : "in quarters"} is outside the row 0, 0.5, 1, 2, 3, 4, 6, 8, 12, 16: write ${near}.`,
    )),
    ...["destructive", "success", "warning"].flatMap(state => classes(
      `^(?!.*bg-${state}).*text-${state}-foreground`,
      `text-${state}-foreground is the text on a bg-${state} fill. On the page write text-${state}.`,
    )),
  ],
  "shadcn/no-restyle": ["error", {
    allow: ["layout"],
    contracts: [
      { pattern: CONTROLS, allow: ["layout"], deny: ["h-*", "min-h-*", "max-h-*", "size-*"], message: { layout: "<{{component}}> has its height from the token --control, 44 px under a finger: drop \"{{className}}\"; for another height take its size prop." } },
      { pattern: BOXES, allow: ["layout", "spacing"] },
    ],
  }],
  "shadcn/no-raw-colors": ["error", { message: "\"{{className}}\" is not a colour of the kit. Write bg-card, bg-muted, bg-primary, text-muted-foreground, text-destructive, text-success, text-warning (css/tokens.css); a new role is a token there and in every css/looks/*.css." }],
  // a grid says its columns in place
  "shadcn/no-arbitrary-values": ["error", { allow: ["grid-cols-*", "grid-rows-*"] }],
}

export default [
  { ignores: ["assets/vendor/**", "assets/lib/screens/**", "assets/node_modules/**", "assets/components/ui/**", "deps/**", "_build/**", "node_modules/**", "priv/**"] },
  {
    files: ["assets/**/*.vue"],
    plugins: { vue, "vuejs-accessibility": a11y },
    languageOptions: {
      parser: vueParser,
      parserOptions: { parser: tseslint.parser, sourceType: "module", ecmaVersion: "latest" },
    },
    linterOptions: { reportUnusedDisableDirectives: "error" },
    rules: {
      // Checks.FileLength of .credo.exs for the client: a file holds at most 600 lines, counted
      // as wc -l does (precommit names the ones past 570). oxlint counts a .vue file's <script>
      // only, so .vue is here and .ts, .js, .mjs in .oxlintrc.json. A longer file is split by
      // responsibility; squeezing code to fit is not a fix.
      "max-lines": ["error", { max: 600, skipBlankLines: false, skipComments: false }],
      "vue/no-parsing-error": "error",
      "vue/require-explicit-emits": "error",
      "vue/no-unused-emit-declarations": "error",
      "vue/no-unused-properties": ["error", { groups: ["props"] }],
      "vuejs-accessibility/alt-text": "error",
      "vuejs-accessibility/anchor-has-content": "error",
      "vuejs-accessibility/aria-props": "error",
      "vuejs-accessibility/aria-role": "error",
      "vuejs-accessibility/heading-has-content": "error",
      "vuejs-accessibility/iframe-has-title": "error",
      "vuejs-accessibility/no-access-key": "error",
      "vuejs-accessibility/no-distracting-elements": "error",
      "vuejs-accessibility/role-has-required-aria-props": "error",
      "vuejs-accessibility/tabindex-no-positive": "error",
    },
  },
  {
    // Root components take their props from <.vue> in HEEx, which live_vue_contract
    // checks; an unread prop there is a question for the LiveView, not the component.
    files: ["assets/vue/*.vue"],
    rules: { "vue/no-unused-properties": "off" },
  },
  {
    files: ["assets/vue/**/*.vue"],
    languageOptions: {
      parser: vueParser,
      parserOptions: {
        parser: tseslint.parser,
        projectService: true,
        extraFileExtensions: [".vue"],
        tsconfigRootDir: import.meta.dirname,
        sourceType: "module",
      },
    },
    plugins: { "@typescript-eslint": tseslint.plugin },
    rules: typeRules,
  },
  {
    files: ["assets/**/*.vue"],
    plugins: { shadcn },
    settings: { shadcn: { note: "How screens are made: docs/ui.md." } },
    rules: kit,
  },
]
