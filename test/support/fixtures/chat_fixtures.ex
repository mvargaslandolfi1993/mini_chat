defmodule MiniChat.ChatFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `MiniChat.Chat` context.
  """

  @doc """
  Generate a message.
  """
  def message_fixture(attrs \\ %{}) do
    {:ok, message} =
      attrs
      |> Enum.into(%{
        content: "some content",
        room: "some room",
        username: "some username"
      })
      |> MiniChat.Chat.create_message()

    message
  end
end
