defmodule ElixirTm.Tasks do
  import Ecto.Query, warn: false
  import Ecto.Changeset, only: [put_change: 3]
  alias ElixirTm.Repo
  alias ElixirTm.Tasks.Task

  def list_tasks(user_id, filters \\ %{}) do
    query = from t in Task, where: t.user_id == ^user_id, order_by: [desc: t.inserted_at]

    query
    |> filter_by_status(filters[:status])
    |> filter_by_search(filters[:search])
    |> Repo.all()
  end

  def get_task!(id, user_id) do
    Repo.get_by!(Task, id: id, user_id: user_id)
  end

  def create_task(attrs, user_id) do
    %Task{}
    |> Task.changeset(attrs)
    |> put_change(:user_id, user_id)
    |> Repo.insert()
  end

  def update_task_status(%Task{} = task, status) do
    task
    |> Task.changeset(%{status: status})
    |> Repo.update()
  end

  def delete_task(%Task{} = task), do: Repo.delete(task)

  defp filter_by_status(query, nil), do: query
  defp filter_by_status(query, status) do
    where(query, [t], t.status == ^status)
  end

  defp filter_by_search(query, nil), do: query
  defp filter_by_search(query, search) do
    like = "%#{search}%"
    where(query, [t], ilike(t.title, ^like) or ilike(t.description, ^like))
  end
end
