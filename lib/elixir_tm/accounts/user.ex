defmodule ElixirTm.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :username, :string
    field :password, :string, redact: true
    has_many :tasks, ElixirTm.Tasks.Task

    timestamps(type: :utc_datetime)
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:username, :password])
    |> validate_required([:username, :password])
    |> validate_length(:username, min: 4, max: 20)
    |> validate_length(:password, min: 8, max: 32)
    |> validate_password_strength()
    |> unique_constraint(:username, name: :users_username_index)
  end

  defp validate_password_strength(changeset) do
    password = get_field(changeset, :password)

    if password && (
      !String.match?(password, ~r/(?=.*[a-z])/) or
      !String.match?(password, ~r/(?=.*[A-Z])/) or
      !String.match?(password, ~r/(?=.*\d)|(?=.*\W+)/)
    ) do
      add_error(changeset, :password, "must include uppercase, lowercase, and a digit or special character")
    else
      changeset
    end
  end
end
