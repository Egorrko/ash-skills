defmodule AppTemplate.Repo.Migrations.AddOnceMarks do
  @moduledoc "The table of AshLiveVue for acts with once: true."
  use Ecto.Migration

  def up, do: AshLiveVue.Once.create_table()
  def down, do: AshLiveVue.Once.drop_table()
end
