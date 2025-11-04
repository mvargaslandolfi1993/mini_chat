defmodule MiniChat.Repo.Migrations.CreateMessages do
  use Ecto.Migration

  def change do
    create table(:messages) do
      add :username, :string, null: false
      add :content, :text, null: false
      add :room, :string, default: "lobby", null: false

      timestamps(type: :utc_datetime)
    end

    # Índice para consultas por sala (para obtener mensajes de una sala rápidamente)
    create index(:messages, [:room])
    # Índice para consultas ordenadas por fecha
    create index(:messages, [:inserted_at])
  end
end
