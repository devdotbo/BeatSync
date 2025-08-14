defmodule Cool.MusicTest do
  use Cool.DataCase

  alias Cool.Music

  describe "patterns" do
    alias Cool.Music.Pattern

    import Cool.MusicFixtures

    @invalid_attrs %{name: nil, tempo: nil, bars: nil}

    test "list_patterns/0 returns all patterns" do
      pattern = pattern_fixture()
      assert Music.list_patterns() == [pattern]
    end

    test "get_pattern!/1 returns the pattern with given id" do
      pattern = pattern_fixture()
      assert Music.get_pattern!(pattern.id) == pattern
    end

    test "create_pattern/1 with valid data creates a pattern" do
      valid_attrs = %{name: "some name", tempo: 120, bars: 2}

      assert {:ok, %Pattern{} = pattern} = Music.create_pattern(valid_attrs)
      assert pattern.name == "some name"
      assert pattern.tempo == 120
      assert pattern.bars == 2
    end

    test "create_pattern/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Music.create_pattern(@invalid_attrs)
    end

    test "update_pattern/2 with valid data updates the pattern" do
      pattern = pattern_fixture()
      update_attrs = %{name: "some updated name", tempo: 140, bars: 4}

      assert {:ok, %Pattern{} = pattern} = Music.update_pattern(pattern, update_attrs)
      assert pattern.name == "some updated name"
      assert pattern.tempo == 140
      assert pattern.bars == 4
    end

    test "update_pattern/2 with invalid data returns error changeset" do
      pattern = pattern_fixture()
      assert {:error, %Ecto.Changeset{}} = Music.update_pattern(pattern, @invalid_attrs)
      assert pattern == Music.get_pattern!(pattern.id)
    end

    test "delete_pattern/1 deletes the pattern" do
      pattern = pattern_fixture()
      assert {:ok, %Pattern{}} = Music.delete_pattern(pattern)
      assert_raise Ecto.NoResultsError, fn -> Music.get_pattern!(pattern.id) end
    end

    test "change_pattern/1 returns a pattern changeset" do
      pattern = pattern_fixture()
      assert %Ecto.Changeset{} = Music.change_pattern(pattern)
    end
  end

  describe "tracks" do
    alias Cool.Music.Track

    import Cool.MusicFixtures

    @invalid_attrs %{position: nil, color: nil, instrument: nil}

    test "list_tracks/0 returns all tracks" do
      track = track_fixture()
      assert Music.list_tracks() == [track]
    end

    test "get_track!/1 returns the track with given id" do
      track = track_fixture()
      assert Music.get_track!(track.id) == track
    end

    test "create_track/1 with valid data creates a track" do
      valid_attrs = %{position: 3, color: "some color", instrument: "some instrument"}

      assert {:ok, %Track{} = track} = Music.create_track(valid_attrs)
      assert track.position == 3
      assert track.color == "some color"
      assert track.instrument == "some instrument"
    end

    test "create_track/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Music.create_track(@invalid_attrs)
    end

    test "update_track/2 with valid data updates the track" do
      track = track_fixture()

      update_attrs = %{
        position: 5,
        color: "some updated color",
        instrument: "some updated instrument"
      }

      assert {:ok, %Track{} = track} = Music.update_track(track, update_attrs)
      assert track.position == 5
      assert track.color == "some updated color"
      assert track.instrument == "some updated instrument"
    end

    test "update_track/2 with invalid data returns error changeset" do
      track = track_fixture()
      assert {:error, %Ecto.Changeset{}} = Music.update_track(track, @invalid_attrs)
      assert track == Music.get_track!(track.id)
    end

    test "delete_track/1 deletes the track" do
      track = track_fixture()
      assert {:ok, %Track{}} = Music.delete_track(track)
      assert_raise Ecto.NoResultsError, fn -> Music.get_track!(track.id) end
    end

    test "change_track/1 returns a track changeset" do
      track = track_fixture()
      assert %Ecto.Changeset{} = Music.change_track(track)
    end
  end

  describe "notes" do
    alias Cool.Music.Note

    import Cool.MusicFixtures

    @invalid_attrs %{active: nil, beat: nil, pitch: nil}

    test "list_notes/0 returns all notes" do
      note = note_fixture()
      assert Music.list_notes() == [note]
    end

    test "get_note!/1 returns the note with given id" do
      note = note_fixture()
      assert Music.get_note!(note.id) == note
    end

    test "create_note/1 with valid data creates a note" do
      valid_attrs = %{active: true, beat: 15, pitch: "some pitch"}

      assert {:ok, %Note{} = note} = Music.create_note(valid_attrs)
      assert note.active == true
      assert note.beat == 15
      assert note.pitch == "some pitch"
    end

    test "create_note/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Music.create_note(@invalid_attrs)
    end

    test "update_note/2 with valid data updates the note" do
      note = note_fixture()
      update_attrs = %{active: false, beat: 20, pitch: "some updated pitch"}

      assert {:ok, %Note{} = note} = Music.update_note(note, update_attrs)
      assert note.active == false
      assert note.beat == 20
      assert note.pitch == "some updated pitch"
    end

    test "update_note/2 with invalid data returns error changeset" do
      note = note_fixture()
      assert {:error, %Ecto.Changeset{}} = Music.update_note(note, @invalid_attrs)
      assert note == Music.get_note!(note.id)
    end

    test "delete_note/1 deletes the note" do
      note = note_fixture()
      assert {:ok, %Note{}} = Music.delete_note(note)
      assert_raise Ecto.NoResultsError, fn -> Music.get_note!(note.id) end
    end

    test "change_note/1 returns a note changeset" do
      note = note_fixture()
      assert %Ecto.Changeset{} = Music.change_note(note)
    end
  end
end
