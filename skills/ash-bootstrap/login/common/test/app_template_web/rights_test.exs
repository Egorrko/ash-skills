defmodule AppTemplateWeb.RightsTest do
  @moduledoc """
  Who sees and does what. A new screen turns this red until it is in a table of rights here
  (`AshLiveVue.Rights.check!/2`; the skill live-vue has the whole test), and every `yes` and `sees` of
  the table is read before the commit.
  """
  use ExUnit.Case, async: true

  alias AppTemplateWeb.{AccountLive, VueDemoLive}

  test "every screen is in a table of rights" do
    AshLiveVue.Rights.every_screen!(
      except: [
        {AccountLive, "a person's own page: it takes no id and shows only them"},
        {VueDemoLive, "the demo of the starter, in memory and of nobody"}
      ]
    )
  end
end
