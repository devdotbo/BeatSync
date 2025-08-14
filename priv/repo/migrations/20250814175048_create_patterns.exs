defmodule Cool.Repo.Migrations.CreatePatterns do
  use Ecto.Migration

  def change do
    create table(:patterns) do
      add :name, :string
      add :tempo, :integer
      add :bars, :integer
      add :public_id, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:patterns, [:public_id])
  end
end
