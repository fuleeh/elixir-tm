defmodule ElixirTm.Repo do
  use Ecto.Repo,
    otp_app: :elixir_tm,
    adapter: Ecto.Adapters.Postgres
end
