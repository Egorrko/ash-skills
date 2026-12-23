defmodule AppTemplateWeb.VueDemo.Todo do
  @moduledoc "A todo of the demo screen, in memory: a real resource takes AshPostgres.DataLayer."
  use Ash.Resource,
    domain: AppTemplateWeb.VueDemo,
    data_layer: Ash.DataLayer.Ets,
    authorizers: [Ash.Policy.Authorizer],
    notifiers: [AshLiveVue.Notifier]

  actions do
    defaults [:read, :destroy, create: [:text]]

    update :complete do
      accept [:completed]
    end
  end

  policies do
    # the demo has no users; a real resource says who may do what
    policy always() do
      authorize_if always()
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :text, :string do
      allow_nil? false
      public? true
      constraints max_length: 50
    end

    attribute :completed, :boolean, allow_nil?: false, default: false, public?: true
    create_timestamp :inserted_at
  end
end
