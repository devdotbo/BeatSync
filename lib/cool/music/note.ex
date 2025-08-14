defmodule Cool.Music.Note do
  use Ecto.Schema
  import Ecto.Changeset

  schema "notes" do
    field :beat, :integer
    field :active, :boolean, default: false
    field :pitch, :string

    belongs_to :track, Cool.Music.Track

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(note, attrs) do
    note
    |> cast(attrs, [:beat, :active, :pitch, :track_id])
    |> validate_required([:beat, :active])
    |> validate_number(:beat, greater_than_or_equal_to: 0, less_than: 32)
  end
end
