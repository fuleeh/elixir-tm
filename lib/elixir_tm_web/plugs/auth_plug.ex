defmodule ElixirTmWeb.Plugs.AuthPlug do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, _opts) do
    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         {:ok, claims} <- verify_jwt(token) do
      assign(conn, :current_user_id, claims["sub"])
    else
      _ ->
        conn
        |> put_resp_content_type("application/json")
        |> send_resp(401, Jason.encode!(%{error: "Invalid or missing token"}))
        |> halt()
    end
  end

  defp verify_jwt(token) do
    secret = Application.fetch_env!(:elixir_tm, :jwt_secret)
    jwk = JOSE.JWK.from_oct(secret)

    case JOSE.JWT.verify(jwk, token) do
      {true, %JOSE.JWT{fields: fields} = _jwt, _} ->
        {:ok, fields}

      _ ->
        :error
    end
  end
end
