defmodule Cool.Music.Pattern do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {LiveVue.Encoder, only: [:id, :name, :tempo, :bars, :public_id]}
  schema "patterns" do
    field :name, :string
    field :tempo, :integer, default: 120
    field :bars, :integer, default: 2
    field :public_id, :string

    has_many :tracks, Cool.Music.Track

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(pattern, attrs) do
    pattern
    |> cast(attrs, [:name, :tempo, :bars])
    |> validate_required([:name, :tempo, :bars])
    |> validate_number(:tempo, greater_than: 60, less_than_or_equal_to: 200)
    |> validate_number(:bars, greater_than: 0, less_than_or_equal_to: 8)
    |> put_public_id()
  end

  defp put_public_id(changeset) do
    if get_field(changeset, :public_id) do
      changeset
    else
      put_change(changeset, :public_id, generate_public_id())
    end
  end

  defp generate_public_id do
    :crypto.strong_rand_bytes(8) |> Base.url_encode64(padding: false)
  end
end
