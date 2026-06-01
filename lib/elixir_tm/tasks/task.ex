defmodule ElixirTm.Tasks.Task do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  @derive {Jason.Encoder, only: [:id, :title, :description, :status, :user_id]}

  schema "tasks" do
    field :title, :string
    field :description, :string
    field :status, :string, default: "OPEN"
    belongs_to :user, ElixirTm.Accounts.User

    timestamps(type: :utc_datetime)
  end

  def changeset(task, attrs) do
    task
    |> cast(attrs, [:title, :description, :status])
    |> validate_required([:title, :description])
    |> validate_length(:title, min: 3, max: 255)
    |> validate_inclusion(:status, ~w(OPEN IN_PROGRESS DONE))
  end
end
