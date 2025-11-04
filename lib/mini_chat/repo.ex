defmodule MiniChat.Repo do
  use Ecto.Repo,
    otp_app: :mini_chat,
    adapter: Ecto.Adapters.Postgres
end
