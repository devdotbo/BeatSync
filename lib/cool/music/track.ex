defmodule Cool.Music.Track do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tracks" do
    field :instrument, :string
    field :color, :string
    field :position, :integer

    belongs_to :pattern, Cool.Music.Pattern
    has_many :notes, Cool.Music.Note

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(track, attrs) do
    track
    |> cast(attrs, [:instrument, :color, :position, :pattern_id])
    |> validate_required([:instrument, :color, :position])
    |> validate_number(:position, greater_than_or_equal_to: 0, less_than: 8)
  end
end
