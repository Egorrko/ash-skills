# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

# No server render: the dead render carries the mount point and the browser draws the
# component. QuickJS (LiveVue.SSR.QuickBEAM) has no Intl, and screens that format a date or
# a number answered 500 in prod. Turn it on only after a dead-render test of every screen
# in prod mode.
config :live_vue, ssr: false, shared_props: []

config :phoenix_vite, PhoenixVite.Npm,
  assets: [args: [], cd: Path.expand("..", __DIR__)],
  vite: [
    args: ~w(exec -- vite),
    cd: Path.expand("../assets", __DIR__),
    env: %{"MIX_BUILD_PATH" => Mix.Project.build_path()}
  ]

config :ash_oban, pro?: false

config :app_template,
       Oban,
       engine: Oban.Engines.Basic,
       notifier: Oban.Notifiers.Postgres,
       queues: [default: 10],
       lifeline: [rescue_after: {2, :hours}],
       pruner: [max_age: {1, :day}],
       repo: AppTemplate.Repo,
       cron: [crontab: []]

# These enable behaviors that will become the default in the next major
# version of Ash. Setting them now opts your application into the new
# behavior and ensures a seamless upgrade. See the backwards compatibility
# guide for an explanation of each setting:
# https://hexdocs.pm/ash/backwards-compatibility-config.html
config :ash,
  allow_forbidden_field_for_relationships_by_default: true,
  include_embedded_source_by_default?: false,
  show_keysets_for_all_actions?: false,
  default_page_type: :keyset,
  policies: [no_filter_static_forbidden_reads?: false],
  keep_read_action_loads_when_loading?: false,
  default_actions_require_atomic?: true,
  read_action_after_action_hooks_in_order?: true,
  bulk_actions_default_to_errors?: true,
  transaction_rollback_on_error?: true,
  redact_sensitive_values_in_errors?: true,
  default_string_length_count: :codepoints,
  infer_generic_action_reactors?: false,
  many_to_many_destroy_destination_on_match?: true,
  known_types: [AshPostgres.Timestamptz, AshPostgres.TimestamptzUsec]

config :spark,
  formatter: [
    remove_parens?: true,
    "Ash.Resource": [
      section_order: [
        :postgres,
        :resource,
        :code_interface,
        :actions,
        :policies,
        :pub_sub,
        :preparations,
        :changes,
        :validations,
        :multitenancy,
        :attributes,
        :relationships,
        :calculations,
        :aggregates,
        :identities
      ]
    ],
    "Ash.Domain": [section_order: [:resources, :policies, :authorization, :domain, :execution]]
  ]

config :app_template,
  ecto_repos: [AppTemplate.Repo],
  generators: [timestamp_type: :utc_datetime],
  ash_domains: []

# Configure the endpoint
config :app_template, AppTemplateWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: AppTemplateWeb.ErrorHTML, json: AppTemplateWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: AppTemplate.PubSub,
  # a screen idle 3 s (not 15) sheds the garbage of its last burst: a mount that loads a
  # page of data leaves a heap many times its assigns until the process hibernates
  live_view: [signing_salt: "5QvN2Odi", hibernate_after: 3_000]

# Content-Security-Policy of every page (AppTemplateWeb.CSP); dev.exs reports instead of
# blocking and adds the Vite dev server
config :app_template, AppTemplateWeb.CSP, mode: :enforce, sources: []

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# The look of the project: a file of assets/css/looks (docs/ui.md). In dev `?look=<name>` tries another.
config :app_template, look: "workbench"

# screens whose events are Ash actions (use AshLiveVue)
config :ash_live_vue, pubsub: AppTemplate.PubSub, repo: AppTemplate.Repo

config :live_vue_contract,
  vue_root: ["assets/vue", "lib/app_template_web"],
  # what an act answers, checked in tests and dev against the type its page was promised
  types: ["assets/lib/screens/*-live.ts"],
  strict: true

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
