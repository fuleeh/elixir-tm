defmodule ElixirTm.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ElixirTmWeb.Telemetry,
      ElixirTm.Repo,
      {DNSCluster, query: Application.get_env(:elixir_tm, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: ElixirTm.PubSub},
      # Start a worker by calling: ElixirTm.Worker.start_link(arg)
      # {ElixirTm.Worker, arg},
      # Start to serve requests, typically the last entry
      ElixirTmWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: ElixirTm.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ElixirTmWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
