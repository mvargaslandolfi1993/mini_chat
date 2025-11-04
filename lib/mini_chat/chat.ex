defmodule MiniChat.Chat do
  @moduledoc """
  The Chat context - maneja toda la lógica relacionada con mensajes y salas.
  """

  import Ecto.Query, warn: false
  alias MiniChat.Repo
  alias MiniChat.Chat.Message

  @doc """
  Lista todos los mensajes (para admin o debugging).
  """
  def list_messages do
    Repo.all(Message)
  end

  @doc """
  Lista mensajes de una sala específica, ordenados por fecha (más recientes primero).
  Limita a los últimos N mensajes (default: 100).
  """
  def list_messages_by_room(room, limit \\ 100) do
    Message
    |> where([m], m.room == ^room)
    |> order_by([m], desc: m.inserted_at)
    |> limit(^limit)
    |> Repo.all()
    |> Enum.reverse()  # Revertir para mostrar más antiguos arriba
  end

  @doc """
  Obtiene los últimos N mensajes de una sala (para cargar inicial).
  """
  def get_recent_messages(room, limit \\ 50) do
    list_messages_by_room(room, limit)
  end

  @doc """
  Lista todas las salas activas (con al menos un mensaje).
  """
  def list_active_rooms do
    Message
    |> select([m], m.room)
    |> distinct(true)
    |> order_by([m], asc: m.room)
    |> Repo.all()
  end

  @doc """
  Cuenta mensajes en una sala.
  """
  def count_messages_in_room(room) do
    Message
    |> where([m], m.room == ^room)
    |> Repo.aggregate(:count)
  end

  @doc """
  Obtiene un mensaje por ID.
  """
  def get_message!(id), do: Repo.get!(Message, id)

  @doc """
  Crea un mensaje y lo guarda en la BD.
  """
  def create_message(attrs) do
    %Message{}
    |> Message.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Actualiza un mensaje (por si queremos editar/moderar).
  """
  def update_message(%Message{} = message, attrs) do
    message
    |> Message.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Elimina un mensaje (por si queremos moderar).
  """
  def delete_message(%Message{} = message) do
    Repo.delete(message)
  end

  @doc """
  Retorna un changeset para trackear cambios en mensajes.
  """
  def change_message(%Message{} = message, attrs \\ %{}) do
    Message.changeset(message, attrs)
  end

  @doc """
  Suscribe el proceso actual al PubSub topic de una sala.
  Esto permite recibir mensajes en tiempo real.
  """
  def subscribe(room) do
    Phoenix.PubSub.subscribe(MiniChat.PubSub, "room:#{room}")
  end

  @doc """
  Publica un mensaje nuevo a todos los suscritos de una sala.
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
end
