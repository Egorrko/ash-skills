defmodule AppTemplate.Accounts.PasswordSize do
  @moduledoc """
  A password that bcrypt reads whole: it stops after 72 bytes and at a NUL, so of a longer one the
  beginning alone would let in.
  """
  use Ash.Resource.Validation

  @impl true
  def validate(changeset, _opts, _context) do
    if changeset |> Ash.Changeset.get_argument(:password) |> fits?(),
      do: :ok,
      else: {:error, field: :password, message: "must be at most 72 bytes, without a NUL"}
  end

  @impl true
  def atomic(changeset, opts, context), do: validate(changeset, opts, context)

  def fits?(nil), do: true
  def fits?(password), do: byte_size(password) <= 72 and not String.contains?(password, <<0>>)
end
