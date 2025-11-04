defmodule MiniChat.Chat.Message do
  use Ecto.Schema
  import Ecto.Changeset

  schema "messages" do
    field :username, :string
    field :content, :string
    field :room, :string, default: "lobby"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(message, attrs) do
    message
    |> cast(attrs, [:username, :content, :room])
    |> validate_required([:username, :content])
    |> validate_length(:username, min: 2, max: 20)
    |> validate_length(:content, min: 1, max: 500)
    |> put_default_room()
  end

  defp put_default_room(changeset) do
    case get_field(changeset, :room) do
      nil -> put_change(changeset, :room, "lobby")
      "" -> put_change(changeset, :room, "lobby")
      _ -> changeset
    end
  end
end
