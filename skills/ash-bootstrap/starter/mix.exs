defmodule AppTemplate.MixProject do
  use Mix.Project

  def project do
    [
      app: :app_template,
      version: "0.1.0",
      elixir: "~> 1.17",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      compilers:
        [:boundary, :live_vue_contract, :phoenix_live_view] ++ Mix.compilers() ++ [:ash_live_vue],
      # the typed clients of the screens, written by mix compile and committed
      ash_live_vue: [out: "assets/lib/screens"],
      listeners: [Phoenix.CodeReloader],
      consolidate_protocols: Mix.env() != :dev,
      usage_rules: usage_rules()
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {AppTemplate.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  def cli do
    [
      preferred_envs: [precommit: :test]
    ]
  end

  defp usage_rules do
    [
      skills: [
        location: ".claude/skills",
        build: [
          "ash-framework": [
            description:
              "Use this skill working with Ash Framework or any of its extensions. Always consult this when making any domain, resource, action, policy or migration change.",
            usage_rules: [:ash, ~r/^ash_(?!live_vue)/]
          ],
          "phoenix-framework": [
            description:
              "Use this skill working with Phoenix Framework: router, controllers, LiveView, components, Vite assets.",
            usage_rules: [:phoenix, ~r/^phoenix_/]
          ],
          "live-vue": [
            description:
              "Use this skill when working with a screen: a LiveView with use AshLiveVue (data, act, state, run, upload), its Vue component, useScreen, props, forms, uploads, screen tests.",
            usage_rules: [:ash_live_vue, :live_vue, ~r/^live_vue/]
          ]
        ]
      ]
    ]
  end

  # Specifies which paths to compile per environment.
  # dev/ holds code that never ships: dev-only mix tasks, generators, demo data
  defp elixirc_paths(:test), do: ["lib", "dev", "test/support"]
  defp elixirc_paths(:dev), do: ["lib", "dev"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      # 1.2.3 with fixes that Hex does not have yet: no update is lost or applied twice
      {:live_vue,
       github: "Egorrko/live_vue", ref: "6284a38c03c52aa8a75c5b6b42e8843c84ad6156", override: true},
      # a commit, not a release: 0.5.6 of Hex cannot check the answers of the acts yet
      {:live_vue_contract,
       github: "Egorrko/live_vue_contract", ref: "35520f856fe774f016592150fdea434927abf98a"},
      # screens on Ash actions, no handle_event; an early version, so an exact commit
      {:ash_live_vue,
       github: "Egorrko/ash_live_vue", ref: "d4afe1900b3c48fca2b713a2db88dc5c174dd0ad"},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:sobelow, "~> 0.19", only: [:dev, :test], runtime: false},
      {:mix_audit, "~> 2.1", only: [:dev, :test], runtime: false},
      {:boundary, "~> 0.12", runtime: false},
      {:sourceror, "~> 1.8", only: [:dev, :test]},
      {:oban, "~> 2.0"},
      {:oban_web, "~> 2.0"},
      {:ash_oban, "~> 0.10"},
      {:usage_rules, "~> 1.0", only: [:dev, :test]},
      # the running app for an agent: evaluate code, query the dev database, read the log
      {:tidewave, "~> 0.9", only: :dev},
      {:ash_postgres, "~> 2.0"},
      {:ash_phoenix, "~> 2.0"},
      {:ash, "~> 3.0"},
      # the SAT solver policies need: without one the first resource with a policy fails to compile
      {:picosat_elixir, "~> 0.2"},
      {:igniter, "~> 0.6", only: [:dev, :test]},
      {:phoenix, "~> 1.8.17"},
      {:phoenix_ecto, "~> 4.5"},
      {:ecto_sql, "~> 3.13"},
      {:postgrex, ">= 0.0.0"},
      {:phoenix_html, "~> 4.1"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:phoenix_live_view, "~> 1.2.0"},
      {:lazy_html, ">= 0.1.0", only: :test},
      {:phoenix_live_dashboard, "~> 0.8.3"},
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:req, "~> 0.5"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:gettext, "~> 1.0"},
      {:jason, "~> 1.2"},
      {:dns_cluster, "~> 0.2.0"},
      {:bandit, "~> 1.5"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ash.setup", "assets.setup", "assets.build", "run priv/repo/seeds.exs"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ash.setup --quiet", "test"],
      "assets.setup": ["phoenix_vite.npm assets install"],
      "assets.build": ["phoenix_vite.npm vite build --manifest --emptyOutDir true"],
      "assets.deploy": [
        "assets.build"
      ],
      precommit: [
        "compile --warnings-as-errors",
        "deps.unlock --unused",
        # known advisories of the lock: Hex's own database (EEF, GHSA) online; a registry
        # timeout falls back to the cache that deps.get refreshes, an advisory fails both.
        # An accepted advisory goes to hex: [ignore_advisories: [...]] in project/0, each
        # with the reason it does not reach the app.
        "cmd --shell mix hex.audit || HEX_OFFLINE=1 mix hex.audit",
        # mix_audit's database (mirego/elixir-security-advisories) on top
        "deps.audit",
        # the Ash, Phoenix and LiveVue skills follow the installed versions of the libraries:
        # an update of a dependency brings its rules, commit what changed
        "usage_rules.sync --yes",
        "format",
        "credo --strict",
        # Phoenix security checks, every confidence: false positives are skipped in place
        # with a reason (.sobelow-conf)
        "sobelow",
        # names the files near the length limit of Checks.FileLength; never fails
        "app_template.file_length",
        # INSTALLER_DEFECTS: the root layout reads the Vite manifest, so tests need a build
        "assets.build",
        "cmd npx vue-tsc --noEmit",
        "cmd npm run -s lint:all",
        "cmd npx vitest run",
        "test"
      ]
    ]
  end
end
