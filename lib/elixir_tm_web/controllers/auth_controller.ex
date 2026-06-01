defmodule ElixirTmWeb.AuthController do
  use ElixirTmWeb, :controller

  alias ElixirTm.Accounts

  def signup(conn, %{"username" => username, "password" => password}) do
    case Accounts.create_user(%{username: username, password: password}) do
      {:ok, _user} ->
        conn
        |> put_status(201)
        |> json(%{message: "User created"})

      {:error, changeset} ->
        errors = Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)

        if has_unique_error?(changeset) do
          conn
          |> put_status(409)
          |> json(%{error: "Username already exists"})
        else
          conn
          |> put_status(422)
          |> json(%{error: "Validation failed", details: errors})
        end
    end
  end

  def signup(conn, _) do
    conn
    |> put_status(422)
    |> json(%{error: "Username and password required"})
  end

  def signin(conn, %{"username" => username, "password" => password}) do
    case Accounts.token_auth(username, password) do
      {:ok, token} ->
        json(conn, %{accessToken: token})

      {:error, message} ->
        conn
        |> put_status(401)
        |> json(%{error: message})
    end
  end

  def signin(conn, _) do
    conn
    |> put_status(422)
    |> json(%{error: "Username and password required"})
  end

  defp has_unique_error?(changeset) do
    Enum.any?(changeset.errors, fn {field, {msg, _}} ->
      field == :username and String.contains?(msg, "has already been taken")
    end)
  end
end
