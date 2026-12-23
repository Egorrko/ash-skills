defmodule AppTemplateWeb.VueDemo do
  @moduledoc "The domain of the demo screen. Deleted with it when the first real screen is there."
  use Boundary, deps: [], exports: [Todo]
  use Ash.Domain, validate_config_inclusion?: false

  resources do
    resource AppTemplateWeb.VueDemo.Todo do
      define :list_todos, action: :read
    end
  end
end
