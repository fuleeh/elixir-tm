defmodule ElixirTmWeb.TaskController do
  use ElixirTmWeb, :controller

  alias ElixirTm.Tasks

  def index(conn, params) do
    user_id = conn.assigns.current_user_id
    filters = %{
      status: params["status"],
      search: params["search"]
    }

    tasks = Tasks.list_tasks(user_id, filters)
    json(conn, tasks)
  end

  def show(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user_id

    task = Tasks.get_task!(id, user_id)
    json(conn, task)
  rescue
    Ecto.NoResultsError ->
      conn
      |> put_status(404)
      |> json(%{error: "Task not found"})
  end

  def create(conn, %{"title" => title, "description" => description}) do
    user_id = conn.assigns.current_user_id

    case Tasks.create_task(%{title: title, description: description}, user_id) do
      {:ok, task} ->
        conn
        |> put_status(201)
        |> json(task)

      {:error, changeset} ->
        errors = Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)

        conn
        |> put_status(422)
        |> json(%{error: "Validation failed", details: errors})
    end
  end

  def create(conn, _) do
    conn
    |> put_status(422)
    |> json(%{error: "Title and description required"})
  end

  def update_status(conn, %{"id" => id, "status" => status}) do
    user_id = conn.assigns.current_user_id

    task = Tasks.get_task!(id, user_id)

    case Tasks.update_task_status(task, status) do
      {:ok, task} ->
        json(conn, task)

      {:error, changeset} ->
        errors = Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)

        conn
        |> put_status(422)
        |> json(%{error: "Invalid status", details: errors})
    end
  rescue
    Ecto.NoResultsError ->
      conn
      |> put_status(404)
      |> json(%{error: "Task not found"})
  end

  def delete(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user_id

    task = Tasks.get_task!(id, user_id)
    Tasks.delete_task(task)
    send_resp(conn, 204, "")
  rescue
    Ecto.NoResultsError ->
      conn
      |> put_status(404)
      |> json(%{error: "Task not found"})
  end
end
