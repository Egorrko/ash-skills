# Credo: the default checks plus the architecture checks of the quality harness
# (STACK_POLICY.md). Custom checks live in credo/checks/, outside lib/, so the
# release never compiles them.
%{
  configs: [
    %{
      name: "default",
      files: %{included: ["lib/", "dev/", "test/"], excluded: [~r"/_build/", ~r"/deps/"]},
      requires: ["credo/checks/*.ex"],
      strict: true,
      checks: %{
        extra: [
          {Checks.RepoCall,
           [
             files: %{
               # Each entry says why this file may call Repo directly.
               excluded: [
                 # the Repo itself and the release tasks (migrations on start)
                 "lib/app_template/repo.ex",
                 "lib/app_template/release.ex"
               ],
               # tests may set up state with Repo; the rule guards the product code
               included: ["lib/"]
             }
           ]},
          {Checks.AuthorizeFalse,
           [
             files: %{
               # Each entry says why the file reads or writes past the policies.
               excluded: [],
               included: ["lib/app_template/", "lib/app_template_web/"]
             }
           ]},
          {Checks.DomainBoundary, []},
          # the prose of lib/ names no slice, archived section or audit item
          {Checks.HistoryRefs,
           [
             files: %{
               # Each entry says why the file may point at the history.
               excluded: [],
               included: ["lib/app_template/", "lib/app_template_web/"]
             }
           ]},
          {Checks.FileLength,
           [
             max_lines: 600,
             warn_lines: 570,
             # Each entry says why this file stays past the warning line instead of being split.
             excluded: %{}
           ]}
        ]
      }
    }
  ]
}
