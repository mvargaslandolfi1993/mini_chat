defmodule MiniChatWeb.ChatLive do
  use MiniChatWeb, :live_view

  alias MiniChat.Chat

  @impl true
  def mount(params, _session, socket) do
    case params do
      %{"room" => room} ->
        # Subscribe to room topic for real-time messages
        if connected?(socket) do
          Chat.subscribe(room)
        end

        # Get username from URL params or assign "Anonymous"
        username = params["username"] || "Anónimo"

        # Load recent messages from the room
        messages = Chat.get_recent_messages(room, 50)

        {:ok,
         socket
         |> assign(:room, room)
         |> assign(:username, username)
         |> assign(:messages, messages)
         |> assign(:typing_user, nil)
         |> assign(:form, to_form(Chat.change_message(%Chat.Message{})))}

      _other ->
        # Redirect to lobby if no room specified
        {:ok, push_navigate(socket, to: ~p"/chat/lobby")}
    end
  end

  @impl true
  def handle_event("send_message", %{"message" => message_params}, socket) do
    content = String.trim(message_params["content"] || "")

    # Don't send empty messages
    if content == "" do
      {:noreply, socket}
    else
      # Build message with current username and room
      attrs = %{
        username: socket.assigns.username,
        content: content,
        room: socket.assigns.room
      }

      case Chat.create_message(attrs) do
        {:ok, message} ->
          # Broadcast message to everyone in the room
          Chat.broadcast_message({:ok, message}, :new_message)

          # Clear form and push scroll event
          {:noreply,
           socket
           |> assign(:form, to_form(Chat.change_message(%Chat.Message{})))
           |> push_event("scroll-to-bottom", %{})}

        {:error, changeset} ->
          {:noreply, assign(socket, :form, to_form(changeset))}
      end
    end
  end

  @impl true
  def handle_event("change_username", %{"username" => new_username}, socket) do
    {:noreply, assign(socket, :username, new_username)}
  end

  @impl true
  def handle_event("typing", _params, socket) do
    Chat.broadcast_typing(socket.assigns.room, socket.assigns.username)
    {:noreply, socket}
  end

  @impl true
  def handle_info({:user_typing, username}, socket) do
    if(username != socket.assigns.username) do
      Process.send_after(self(), {:clear_typing, username}, 3000)
      {:noreply, assign(socket, :typing_user, username)}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:clear_typing, username}, socket) do
    if(socket.assigns[:typing_user] == username) do
      {:noreply, assign(socket, :typing_user, nil)}
    else
      {:noreply, socket}
    end
  end
  # Receive new messages via PubSub
  @impl true
  def handle_info({:new_message, message}, socket) do
    {:noreply,
     socket
     |> update(:messages, fn messages -> messages ++ [message] end)
     |> push_event("scroll-to-bottom", %{})}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="h-screen flex flex-col bg-gradient-to-br from-gray-50 to-blue-50">
      <!-- Header -->
      <div class="bg-gradient-to-r from-blue-600 via-blue-700 to-purple-600 text-white shadow-xl">
        <div class="max-w-5xl mx-auto px-6 py-5">
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3">
              <div class="bg-white/20 rounded-full p-2 backdrop-blur-sm">
                <span class="text-2xl">💬</span>
              </div>
              <div>
                <h1 class="text-2xl font-bold tracking-tight">Mini Chat</h1>
                <p class="text-blue-100 text-sm flex items-center gap-2">
                  <span class="inline-block w-2 h-2 bg-green-400 rounded-full animate-pulse"></span>
                  <span class="font-medium">#{@room}</span>
                </p>
              </div>
            </div>
            <div class="flex items-center gap-3">
              <div class="text-left">
                <p class="text-xs text-blue-200 uppercase tracking-wide">User</p>
                <p class="font-semibold text-lg">{@username}</p>
              </div>
              <div class="bg-white/20 rounded-full p-2 backdrop-blur-sm">
                <span class="text-xl">👤</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Messages Area -->
      <div class="flex-1 overflow-y-auto max-w-5xl w-full mx-auto px-4 py-6" id="chat-scroll-container">
        <div class="space-y-4" id="messages-container" phx-update="append">
          <%= for message <- @messages do %>
            <div
              id={"message-#{message.id}"}
              class={"flex gap-3 #{if message.username == @username, do: "justify-end", else: "justify-start"} animate-fade-in"}
            >
              <%= if message.username != @username do %>
                <!-- Avatar for other users -->
                <div class="flex-shrink-0">
                  <div class="w-10 h-10 rounded-full bg-gradient-to-br from-purple-400 to-blue-500 flex items-center justify-center text-white font-bold shadow-md">
                    {String.first(message.username)}
                  </div>
                </div>
              <% end %>

              <div class={[
                "inline-block max-w-[50%] px-3 py-2 rounded-2xl shadow-lg transition-all hover:shadow-xl",
                if message.username == @username do
                  "bg-gradient-to-br from-blue-500 to-blue-600 text-white rounded-br-md"
                else
                  "bg-white text-gray-800 rounded-bl-md border border-gray-100"
                end
              ]}>
                <div class="flex items-end gap-2 mb-0.5">
                  <span class={[
                    "text-xs font-semibold whitespace-nowrap",
                    if message.username == @username do
                      "text-blue-100"
                    else
                      "text-gray-600"
                    end
                  ]}>
                    {message.username}
                  </span>
                  <span class={[
                    "text-xs whitespace-nowrap",
                    if message.username == @username do
                      "text-blue-200"
                    else
                      "text-gray-400"
                    end
                  ]}>
                    {format_time(message.inserted_at)}
                  </span>
                </div>
                <p class="text-sm py-1 leading-snug text-left break-words">
                  {message.content}
                </p>
              </div>

              <%= if message.username == @username do %>
                <!-- Avatar for current user -->
                <div class="flex-shrink-0">
                  <div class="w-10 h-10 rounded-full bg-gradient-to-br from-blue-500 to-purple-600 flex items-center justify-center text-white font-bold shadow-md">
                    {String.first(message.username)}
                  </div>
                </div>
              <% end %>
            </div>
          <% end %>
        </div>
        <!-- Element for auto-scroll -->
        <div id="scroll-anchor" phx-hook="ScrollToBottom"></div>
      </div>

      <div class="flex items-center justify-end max-w-5xl w-full mx-auto px-4 py-4">
        <%= if @typing_user do %>
            <span class="text-xs text-gray-500">
              {@typing_user} is typing... 💬
            </span>
          <% end %>
        </div>
      <!-- Input Area -->
      <div class="border-t border-gray-200 bg-white shadow-2xl">
        <div class="max-w-5xl mx-auto px-6 py-4">
          <.form for={@form} phx-submit="send_message" phx-hook="ChatForm" id="chat-form">
            <div class="flex gap-3 items-stretch">
              <input
                type="text"
                id="message-input"
                name="message[content]"
                value=""
                placeholder="Type your message here..."
                phx-change="typing"
                autocomplete="off"
                class="flex-1 rounded-2xl border-2 border-gray-300 focus:border-blue-500 focus:ring-2 focus:ring-blue-200 px-5 py-3 text-base transition-all outline-none"
              />
              <button
                type="submit"
                class="px-6 py-3 bg-gradient-to-r from-blue-500 to-purple-600 hover:from-blue-600 hover:to-purple-700 text-white font-semibold rounded-2xl shadow-lg hover:shadow-xl transition-all transform hover:scale-105 active:scale-95 whitespace-nowrap"
              >
                Send 📤
              </button>
            </div>
          </.form>
          <p class="text-xs text-gray-500 mt-2 text-center">
            Press Enter to send
          </p>
        </div>
      </div>
    </div>

    <style>
      @keyframes fade-in {
        from {
          opacity: 0;
          transform: translateY(10px);
        }
        to {
          opacity: 1;
          transform: translateY(0);
        }
      }

      .animate-fade-in {
        animation: fade-in 0.3s ease-out;
      }

      /* Smooth scroll for messages container */
      #chat-scroll-container {
        scroll-behavior: smooth;
      }

      /* Hide scrollbar but keep functionality */
      #chat-scroll-container::-webkit-scrollbar {
        width: 8px;
      }

      #chat-scroll-container::-webkit-scrollbar-track {
        background: transparent;
      }

      #chat-scroll-container::-webkit-scrollbar-thumb {
        background: rgba(156, 163, 175, 0.3);
        border-radius: 4px;
      }

      #chat-scroll-container::-webkit-scrollbar-thumb:hover {
        background: rgba(156, 163, 175, 0.5);
      }
    </style>
    """
  end

  # Helper para formatear tiempo
  defp format_time(datetime) do
    Calendar.strftime(datetime, "%H:%M")
  end
end
