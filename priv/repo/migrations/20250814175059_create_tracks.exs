defmodule Cool.Repo.Migrations.CreateTracks do
  use Ecto.Migration

  def change do
    create table(:tracks) do
      add :instrument, :string
      add :color, :string
      add :position, :integer
      add :pattern_id, references(:patterns, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:tracks, [:pattern_id])
  end
end
