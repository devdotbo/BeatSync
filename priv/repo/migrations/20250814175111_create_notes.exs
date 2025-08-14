defmodule Cool.Repo.Migrations.CreateNotes do
  use Ecto.Migration

  def change do
    create table(:notes) do
      add :beat, :integer
      add :active, :boolean, default: false, null: false
      add :pitch, :string
      add :track_id, references(:tracks, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:notes, [:track_id])
  end
end
