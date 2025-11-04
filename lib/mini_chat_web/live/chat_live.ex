defmodule MiniChatWeb.ChatLive do
  use MiniChatWeb, :live_view

  alias MiniChat.Chat

  @impl true
  def mount(%{"room" => room}, _session, socket) do
    # Suscribirse al topic de la sala para recibir mensajes en tiempo real
    if connected?(socket) do
      Chat.subscribe(room)
    end

    # Obtener username de la sesión (lo implementaremos después)
    username = get_connect_params(socket)["username"] || "Anónimo"

    # Cargar mensajes recientes de la sala
    messages = Chat.get_recent_messages(room, 50)

    {:ok,
     socket
     |> assign(:room, room)
     |> assign(:username, username)
     |> assign(:messages, messages)
     |> assign(:form, to_form(Chat.change_message(%Chat.Message{})))}
  end

  # Mount para la ruta sin sala específica (redirige a lobby)
  @impl true
  def mount(_params, _session, socket) do
    {:ok, push_navigate(socket, to: ~p"/chat/lobby")}
  end

  @impl true
  def handle_event("send_message", %{"message" => message_params}, socket) do
    # Construir el mensaje con username y room actuales
    attrs = %{
      username: socket.assigns.username,
      content: message_params["content"],
      room: socket.assigns.room
    }

    case Chat.create_message(attrs) do
      {:ok, message} ->
        # Broadcast el mensaje a todos en la sala
        Chat.broadcast_message({:ok, message}, :new_message)

        # Limpiar el formulario
        {:noreply,
         socket
         |> assign(:form, to_form(Chat.change_message(%Chat.Message{})))}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  @impl true
  def handle_event("change_username", %{"username" => new_username}, socket) do
    {:noreply, assign(socket, :username, new_username)}
  end

  # Recibir mensajes nuevos vía PubSub
  @impl true
  def handle_info({:new_message, message}, socket) do
    {:noreply, update(socket, :messages, fn messages -> messages ++ [message] end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="h-screen flex flex-col bg-gray-50">
      <!-- Header -->
      <div class="bg-gradient-to-r from-blue-600 to-purple-600 text-white shadow-lg">
        <div class="max-w-4xl mx-auto px-4 py-4">
          <div class="flex items-center justify-between">
            <div>
              <h1 class="text-2xl font-bold">💬 Mini Chat</h1>
              <p class="text-blue-100 text-sm">Sala: #{@room}</p>
            </div>
            <div class="text-right">
              <p class="text-sm text-blue-100">Usuario:</p>
              <p class="font-semibold">{@username}</p>
            </div>
          </div>
        </div>
      </div>

      <!-- Messages Area -->
      <div class="flex-1 overflow-y-auto max-w-4xl w-full mx-auto px-4 py-4">
        <div class="space-y-3" id="messages-container" phx-update="append">
          <%= for message <- @messages do %>
            <div 
              id={"message-#{message.id}"} 
              class={"flex #{if message.username == @username, do: "justify-end", else: "justify-start"}"}
            >
              <div class={[
                "max-w-xs lg:max-w-md px-4 py-2 rounded-lg shadow",
                if message.username == @username do
                  "bg-blue-500 text-white"
                else
                  "bg-white text-gray-800"
                end
              ]}>
                <p class="text-xs opacity-75 mb-1">
                  <span class="font-semibold">{message.username}</span>
                  <span class="ml-2">{format_time(message.inserted_at)}</span>
                </p>
                <p class="text-sm whitespace-pre-wrap break-words">{message.content}</p>
              </div>
            </div>
          <% end %>
        </div>
      </div>

      <!-- Input Area -->
      <div class="border-t bg-white shadow-lg">
        <div class="max-w-4xl mx-auto px-4 py-4">
          <.form for={@form} phx-submit="send_message" class="flex gap-2">
            <.input
              field={@form[:content]}
              type="text"
              placeholder="Escribe un mensaje..."
              autocomplete="off"
              phx-hook="ScrollToBottom"
              class="flex-1"
            />
            <.button type="submit" class="px-6">
              Enviar
            </.button>
          </.form>
        </div>
      </div>
    </div>
    """
  end

  # Helper para formatear tiempo
  defp format_time(datetime) do
    datetime
    |> DateTime.shift_zone!("America/Mexico_City")
    |> Calendar.strftime("%H:%M")
  end
end
