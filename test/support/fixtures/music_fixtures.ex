defmodule Cool.MusicFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Cool.Music` context.
  """

  @doc """
  Generate a pattern.
  """
  def pattern_fixture(attrs \\ %{}) do
    {:ok, pattern} =
      attrs
      |> Enum.into(%{
        bars: 2,
        name: "some name",
        tempo: 120
      })
      |> Cool.Music.create_pattern()

    pattern
  end

  @doc """
  Generate a track.
  """
  def track_fixture(attrs \\ %{}) do
    {:ok, track} =
      attrs
      |> Enum.into(%{
        color: "some color",
        instrument: "some instrument",
        position: 3
      })
      |> Cool.Music.create_track()

    track
  end

  @doc """
  Generate a note.
  """
  def note_fixture(attrs \\ %{}) do
    {:ok, note} =
      attrs
      |> Enum.into(%{
        active: true,
        beat: 15,
        pitch: "some pitch"
      })
      |> Cool.Music.create_note()

    note
  end
end
