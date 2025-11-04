defmodule MiniChatWeb.PageController do
  use MiniChatWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
