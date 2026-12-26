defmodule AppTemplate.Accounts.User do
  # [open]
  @moduledoc "A person who signs in by email and password. Anybody may register."
  # [/open]
  # [closed]
  @moduledoc """
  A person who signs in by email and password. Nobody registers: whoever runs the application adds
  a person with `AppTemplate.Release.give_password/1`.
  """
  # [/closed]
  use Ash.Resource,
    otp_app: :app_template,
    domain: AppTemplate.Accounts,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer],
    extensions: [AshAuthentication]

  alias AppTemplate.Accounts.Attempts

  authentication do
    add_ons do
      # a changed password ends every session of the person
      log_out_everywhere do
        apply_on_password_change? true
      end
    end

    tokens do
      enabled? true
      token_resource AppTemplate.Accounts.Token
      signing_secret AppTemplate.Accounts.Secrets
      store_all_tokens? true
      require_token_presence_for_authentication? true
    end

    # its actions are those of the library: sign_in_with_password, and register_with_password when anybody may
    strategies do
      password :password do
        identity_field :email
        # [closed]
        registration_enabled? false
        # [/closed]
        # the page sends its form to the server: no token for a second step
        sign_in_tokens_enabled? false
      end
    end
  end

  postgres do
    table "users"
    repo AppTemplate.Repo
  end

  actions do
    defaults [:read]

    create :add do
      description "Add a person with a password: from the console, not from a page."
      accept [:email]
      argument :password, :string, allow_nil?: false, sensitive?: true, constraints: [min_length: 8]
      change {AshAuthentication.Strategy.Password.HashPasswordChange, strategy_name: :password}
    end

    update :set_password do
      description "Another password without the old one: from the console, not from a page."
      require_atomic? false
      accept []
      argument :password, :string, allow_nil?: false, sensitive?: true, constraints: [min_length: 8]
      change {AshAuthentication.Strategy.Password.HashPasswordChange, strategy_name: :password}
    end

    update :change_password do
      description "A person changes their own password, and says the old one."
      require_atomic? false
      accept []
      argument :current_password, :string, allow_nil?: false, sensitive?: true
      argument :password, :string, allow_nil?: false, sensitive?: true, constraints: [min_length: 8]

      # counted before bcrypt, and every change, the good ones too: nobody needs ten in 15 minutes
      change before_action(&count_change/2)
      # of two changes at once the second is checked against the password of the first
      change get_and_lock_for_update()

      validate {AshAuthentication.Strategy.Password.PasswordValidation,
                strategy_name: :password, password_argument: :current_password},
               before_action?: true

      change {AshAuthentication.Strategy.Password.HashPasswordChange, strategy_name: :password}
    end
  end

  policies do
    bypass AshAuthentication.Checks.AshAuthenticationInteraction do
      authorize_if always()
    end

    # who else sees a person is the product's decision; until it is made, nobody
    policy action([:read, :change_password]) do
      authorize_if expr(id == ^actor(:id))
    end
  end

  validations do
    validate AppTemplate.Accounts.PasswordSize
  end

  attributes do
    uuid_primary_key :id

    attribute :email, :ci_string do
      allow_nil? false
      public? true
      # ASCII, as a browser sends it: no invisible letters and no Cyrillic "a" for a Latin one
      constraints max_length: 254, match: {Spark.Regex, :cache, ["^[!-?A-~]+@[!-?A-~]+$", ""]}
    end

    attribute :hashed_password, :string do
      allow_nil? false
      sensitive? true
    end
  end

  identities do
    identity :unique_email, [:email]
  end

  defp count_change(changeset, _context) do
    if Attempts.take([{{:change_password, changeset.data.id}, 10}]),
      do: changeset,
      else: Ash.Changeset.add_error(changeset, AshLiveVue.Refusal.new(:too_many, "Too many attempts"))
  end
end
