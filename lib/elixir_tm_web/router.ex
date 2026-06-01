defmodule ElixirTmWeb.Router do
  use ElixirTmWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :auth do
    plug ElixirTmWeb.Plugs.AuthPlug
  end

  scope "/api", ElixirTmWeb do
    pipe_through :api

    post "/auth/signup", AuthController, :signup
    post "/auth/signin", AuthController, :signin
  end

  scope "/api", ElixirTmWeb do
    pipe_through [:api, :auth]

    get "/tasks", TaskController, :index
    get "/tasks/:id", TaskController, :show
    post "/tasks", TaskController, :create
    patch "/tasks/:id/status", TaskController, :update_status
    delete "/tasks/:id", TaskController, :delete
  end

  if Application.compile_env(:elixir_tm, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: ElixirTmWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
