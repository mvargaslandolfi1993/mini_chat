defmodule MiniChat.Chat do
  @moduledoc """
  The Chat context - handles all logic related to messages and rooms.
  """

  import Ecto.Query, warn: false
  alias MiniChat.Repo
  alias MiniChat.Chat.Message

  @doc """
  Lists all messages (for admin or debugging).
  """
  def list_messages do
    Repo.all(Message)
  end

  @doc """
  Lists messages from a specific room, ordered by date (most recent first).
  Limits to the last N messages (default: 100).
  """
  def list_messages_by_room(room, limit \\ 100) do
    Message
    |> where([m], m.room == ^room)
    |> order_by([m], desc: m.inserted_at)
    |> limit(^limit)
    |> Repo.all()
    |> Enum.reverse()  # Reverse to show oldest first
  end

  @doc """
  Gets the last N messages from a room (for initial load).
  """
  def get_recent_messages(room, limit \\ 50) do
    list_messages_by_room(room, limit)
  end

  @doc """
  Lists all active rooms (with at least one message).
  """
  def list_active_rooms do
    Message
    |> select([m], m.room)
    |> distinct(true)
    |> order_by([m], asc: m.room)
    |> Repo.all()
  end

  @doc """
  Counts messages in a room.
  """
  def count_messages_in_room(room) do
    Message
    |> where([m], m.room == ^room)
    |> Repo.aggregate(:count)
  end

  @doc """
  Gets a message by ID.
  """
  def get_message!(id), do: Repo.get!(Message, id)

  @doc """
  Creates a message and saves it to the database.
  """
  def create_message(attrs) do
    %Message{}
    |> Message.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a message (in case we want to edit/moderate).
  """
  def update_message(%Message{} = message, attrs) do
    message
    |> Message.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a message (in case we want to moderate).
  """
  def delete_message(%Message{} = message) do
    Repo.delete(message)
  end

  @doc """
  Returns a changeset for tracking message changes.
  """
  def change_message(%Message{} = message, attrs \\ %{}) do
    Message.changeset(message, attrs)
  end

  @doc """
  Subscribes the current process to a room's PubSub topic.
  This allows receiving messages in real-time.
  """
  def subscribe(room) do
    Phoenix.PubSub.subscribe(MiniChat.PubSub, "room:#{room}")
  end

  @doc """
  Broadcasts a new message to all subscribers of a room.
  """
  def broadcast_message({:ok, message}, event) do
    Phoenix.PubSub.broadcast(
      MiniChat.PubSub,
      "room:#{message.room}",
      {event, message}
    )

    {:ok, message}
  end

  def broadcast_message({:error, _changeset} = error, _event), do: error

  @doc """
  Broadcasts a user typing event to all subscribers of a room.
  """
  def broadcast_typing(room, username) do
    Phoenix.PubSub.broadcast(
      MiniChat.PubSub,
      "room:#{room}",
      {:user_typing, username}
    )
  end
end
