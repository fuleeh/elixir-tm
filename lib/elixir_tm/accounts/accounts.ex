defmodule ElixirTm.Accounts do
  import Ecto.Query, warn: false
  import Ecto.Changeset, only: [put_change: 3]
  alias ElixirTm.Repo
  alias ElixirTm.Accounts.User

  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> put_password_hash()
    |> Repo.insert()
  end

  def token_auth(username, password) do
    user = Repo.get_by(User, username: username)

    cond do
      user && Bcrypt.verify_pass(password, user.password) ->
        {:ok, generate_jwt(user)}

      user ->
        {:error, "Invalid credentials"}

      true ->
        {:error, "Invalid credentials"}
    end
  end

  def get_user!(id), do: Repo.get!(User, id)

  defp put_password_hash(changeset) do
    case changeset do
      %Ecto.Changeset{valid?: true, changes: %{password: password}} ->
        put_change(changeset, :password, Bcrypt.hash_pwd_salt(password))

      _ ->
        changeset
    end
  end

  defp generate_jwt(user) do
    secret = Application.fetch_env!(:elixir_tm, :jwt_secret)
    expires_in = Application.fetch_env!(:elixir_tm, :jwt_expires_in)

    jwk = JOSE.JWK.from_oct(secret)
    payload = %{
      "username" => user.username,
      "sub" => user.id,
      "iat" => System.system_time(:second),
      "exp" => System.system_time(:second) + expires_in
    }

    {_, signed} = JOSE.JWT.sign(jwk, payload) |> JOSE.JWS.compact()
    signed
  end
end
