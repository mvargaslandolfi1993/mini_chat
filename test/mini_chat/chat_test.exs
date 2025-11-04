defmodule MiniChat.ChatTest do
  use MiniChat.DataCase

  alias MiniChat.Chat

  describe "messages" do
    alias MiniChat.Chat.Message

    import MiniChat.ChatFixtures

    @invalid_attrs %{username: nil, content: nil, room: nil}

    test "list_messages/0 returns all messages" do
      message = message_fixture()
      assert Chat.list_messages() == [message]
    end

    test "get_message!/1 returns the message with given id" do
      message = message_fixture()
      assert Chat.get_message!(message.id) == message
    end

    test "create_message/1 with valid data creates a message" do
      valid_attrs = %{username: "some username", content: "some content", room: "some room"}

      assert {:ok, %Message{} = message} = Chat.create_message(valid_attrs)
      assert message.username == "some username"
      assert message.content == "some content"
      assert message.room == "some room"
    end

    test "create_message/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Chat.create_message(@invalid_attrs)
    end

    test "update_message/2 with valid data updates the message" do
      message = message_fixture()
      update_attrs = %{username: "some updated username", content: "some updated content", room: "some updated room"}

      assert {:ok, %Message{} = message} = Chat.update_message(message, update_attrs)
      assert message.username == "some updated username"
      assert message.content == "some updated content"
      assert message.room == "some updated room"
    end

    test "update_message/2 with invalid data returns error changeset" do
      message = message_fixture()
      assert {:error, %Ecto.Changeset{}} = Chat.update_message(message, @invalid_attrs)
      assert message == Chat.get_message!(message.id)
    end

    test "delete_message/1 deletes the message" do
      message = message_fixture()
      assert {:ok, %Message{}} = Chat.delete_message(message)
      assert_raise Ecto.NoResultsError, fn -> Chat.get_message!(message.id) end
    end

    test "change_message/1 returns a message changeset" do
      message = message_fixture()
      assert %Ecto.Changeset{} = Chat.change_message(message)
    end
  end
end
