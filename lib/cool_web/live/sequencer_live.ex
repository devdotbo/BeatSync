defmodule CoolWeb.SequencerLive do
  use CoolWeb, :live_view
  alias Cool.Music
  alias Phoenix.PubSub

  @beats_per_bar 16
  @instruments [
    {"Kick", "kick", "#ef4444"},
    {"Snare", "snare", "#f59e0b"},
    {"Hi-hat", "hihat", "#84cc16"},
    {"Clap", "clap", "#06b6d4"},
    {"Crash", "crash", "#8b5cf6"},
    {"Ride", "ride", "#ec4899"}
  ]

  @impl true
  def mount(%{"id" => public_id}, _session, socket) do
    pattern = Music.get_pattern_by_public_id!(public_id)

    if connected?(socket) do
      PubSub.subscribe(Cool.PubSub, "pattern:#{pattern.id}")
      Process.send_after(self(), :tick, 0)
    end

    notes = load_notes(pattern)
    notes_map = build_notes_map(notes)

    {:ok,
     socket
     |> assign(:pattern, pattern)
     |> assign(:tracks, load_tracks(pattern))
     |> assign(:playing, false)
     |> assign(:current_beat, 0)
     |> assign(:tempo, pattern.tempo)
     |> assign(:bars, pattern.bars)
     |> assign(:beats_per_bar, @beats_per_bar)
     |> assign(:collaborators, 1)
     |> assign(:notes_map, notes_map)
     |> assign(:muted, false)
     |> assign(:volume, 50)
     |> assign(:sync_time, System.system_time(:millisecond))}
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok, pattern} =
      Music.create_pattern(%{
        name: "New Beat",
        tempo: 120,
        bars: 1
      })

    create_default_tracks(pattern)

    {:ok, push_navigate(socket, to: ~p"/#{pattern.public_id}")}
  end

  @impl true
  def handle_params(_params, _url, socket) do
    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_note", %{"track" => track_id, "beat" => beat}, socket) do
    track_id = String.to_integer(track_id)
    beat = String.to_integer(beat)
    pattern = socket.assigns.pattern
    key = {track_id, beat}
    notes_map = socket.assigns.notes_map

    case Map.get(notes_map, key) do
      nil ->
        {:ok, note} =
          Music.create_note(%{
            track_id: track_id,
            beat: beat,
            active: true
          })

        socket = update(socket, :notes_map, &Map.put(&1, key, note))
        broadcast_note_change(pattern.id, :created, note)
        {:noreply, socket}

      note ->
        new_active = !note.active
        {:ok, updated_note} = Music.update_note(note, %{active: new_active})
        socket = update(socket, :notes_map, &Map.put(&1, key, updated_note))
        broadcast_note_change(pattern.id, :updated, updated_note)
        {:noreply, socket}
    end
  end

  @impl true
  def handle_event("toggle_play", _params, socket) do
    playing = !socket.assigns.playing
    sync_time = System.system_time(:millisecond)

    socket =
      socket
      |> assign(:playing, playing)
      |> assign(:sync_time, sync_time)
      |> assign(:current_beat, 0)

    broadcast_play_state(socket.assigns.pattern.id, playing, sync_time)
    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_mute", _params, socket) do
    {:noreply, update(socket, :muted, &(!&1))}
  end

  @impl true
  def handle_event("generate_mix", _params, socket) do
    pattern = socket.assigns.pattern
    tracks = socket.assigns.tracks

    # Generate a good-sounding beat pattern
    generated_beats = generate_beat_pattern(tracks)

    # Clear existing notes in database
    Music.clear_pattern_notes(pattern)

    # Create actual note records and build new notes map
    new_notes_map = 
      Enum.reduce(generated_beats, %{}, fn {{track_id, beat}, _note_data}, acc ->
        {:ok, note} = Music.create_note(%{
          track_id: track_id,
          beat: beat,
          active: true
        })
        Map.put(acc, {track_id, beat}, note)
      end)

    socket = assign(socket, :notes_map, new_notes_map)
    broadcast_mix_generated(pattern.id, new_notes_map)
    {:noreply, socket}
  end

  @impl true
  def handle_event("change_tempo", %{"tempo" => tempo}, socket) do
    tempo = String.to_integer(tempo)
    pattern = socket.assigns.pattern
    {:ok, updated_pattern} = Music.update_pattern(pattern, %{tempo: tempo})

    socket = assign(socket, :pattern, updated_pattern) |> assign(:tempo, tempo)
    broadcast_tempo_change(pattern.id, tempo)
    {:noreply, socket}
  end

  @impl true
  def handle_event("change_volume", %{"volume" => volume}, socket) do
    volume = String.to_integer(volume)
    socket = assign(socket, :volume, volume)
    # Push volume change to client
    {:noreply, push_event(socket, "volume_changed", %{volume: volume})}
  end

  @impl true
  def handle_event("clear_pattern", _params, socket) do
    pattern = socket.assigns.pattern
    Music.clear_pattern_notes(pattern)

    socket = assign(socket, :notes_map, %{})
    broadcast_clear(pattern.id)
    {:noreply, socket}
  end

  @impl true
  def handle_info(:tick, socket) do
    if socket.assigns.playing do
      # Calculate beat based on sync_time for all clients
      sync_time = socket.assigns.sync_time
      current_time = System.system_time(:millisecond)
      ms_per_beat = 60_000 / (socket.assigns.tempo * 4)
      elapsed = current_time - sync_time
      total_beats = socket.assigns.bars * @beats_per_bar
      
      # Use floating point for more accurate beat calculation
      beat_float = elapsed / ms_per_beat
      current_beat = rem(trunc(beat_float), total_beats)

      # Only trigger play event when beat changes
      prev_beat = socket.assigns.current_beat
      socket = assign(socket, :current_beat, current_beat)

      socket =
        if current_beat != prev_beat do
          # Only play sound if not muted and beat has changed
          if !socket.assigns.muted do
            push_event(socket, "play_beat", %{beat: current_beat, volume: socket.assigns.volume})
          else
            socket
          end
        else
          socket
        end

      # Calculate precise time until next beat for smoother playback
      next_beat_time = (trunc(beat_float) + 1) * ms_per_beat
      time_until_next = max(5, round(next_beat_time - elapsed))
      
      # Schedule next tick just before the next beat
      Process.send_after(self(), :tick, min(time_until_next, 20))
      {:noreply, socket}
    else
      Process.send_after(self(), :tick, 100)
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:note_changed, action, note}, socket) do
    key = {note.track_id, note.beat}

    socket =
      case action do
        :created -> update(socket, :notes_map, &Map.put(&1, key, note))
        :updated -> update(socket, :notes_map, &Map.put(&1, key, note))
        :deleted -> update(socket, :notes_map, &Map.delete(&1, key))
      end

    {:noreply,
     push_event(socket, "note_changed", %{
       track: note.track_id,
       beat: note.beat,
       active: note.active
     })}
  end

  @impl true
  def handle_info({:play_state_changed, playing, sync_time}, socket) do
    socket =
      socket
      |> assign(:playing, playing)
      |> assign(:sync_time, sync_time)
      |> assign(:current_beat, 0)

    {:noreply, socket}
  end

  @impl true
  def handle_info({:mix_generated, new_notes_map}, socket) do
    {:noreply, assign(socket, :notes_map, new_notes_map)}
  end

  @impl true
  def handle_info({:tempo_changed, tempo}, socket) do
    pattern = socket.assigns.pattern
    {:ok, updated_pattern} = Music.update_pattern(pattern, %{tempo: tempo})
    {:noreply, assign(socket, :pattern, updated_pattern) |> assign(:tempo, tempo)}
  end

  @impl true
  def handle_info({:pattern_cleared}, socket) do
    {:noreply, assign(socket, :notes_map, %{})}
  end

  @impl true
  def handle_info({:collaborator_joined}, socket) do
    {:noreply, update(socket, :collaborators, &(&1 + 1))}
  end

  @impl true
  def handle_info({:collaborator_left}, socket) do
    {:noreply, update(socket, :collaborators, &max(&1 - 1, 0))}
  end

  defp load_tracks(pattern) do
    Music.list_tracks_for_pattern(pattern.id)
  end

  defp load_notes(pattern) do
    Music.list_notes_for_pattern(pattern.id)
  end

  defp create_default_tracks(pattern) do
    @instruments
    |> Enum.with_index()
    |> Enum.map(fn {{_name, instrument, color}, index} ->
      Music.create_track(%{
        pattern_id: pattern.id,
        instrument: instrument,
        color: color,
        position: index
      })
    end)
  end

  defp broadcast_note_change(pattern_id, action, note) do
    PubSub.broadcast(Cool.PubSub, "pattern:#{pattern_id}", {:note_changed, action, note})
  end

  defp broadcast_play_state(pattern_id, playing, sync_time) do
    PubSub.broadcast(
      Cool.PubSub,
      "pattern:#{pattern_id}",
      {:play_state_changed, playing, sync_time}
    )
  end

  defp broadcast_mix_generated(pattern_id, notes_map) do
    PubSub.broadcast(Cool.PubSub, "pattern:#{pattern_id}", {:mix_generated, notes_map})
  end

  defp broadcast_tempo_change(pattern_id, tempo) do
    PubSub.broadcast(Cool.PubSub, "pattern:#{pattern_id}", {:tempo_changed, tempo})
  end

  defp broadcast_clear(pattern_id) do
    PubSub.broadcast(Cool.PubSub, "pattern:#{pattern_id}", {:pattern_cleared})
  end

  defp build_notes_map(notes) do
    Enum.reduce(notes, %{}, fn note, acc ->
      Map.put(acc, {note.track_id, note.beat}, note)
    end)
  end

  def build_active_notes_for_beat(beat, notes_map, tracks) do
    Enum.reduce(tracks, %{}, fn track, acc ->
      key = {track.id, beat}
      note = Map.get(notes_map, key)
      active = note && note.active
      Map.put(acc, "#{beat}-#{track.instrument}", active)
    end)
  end

  def get_active_beats(notes_map) do
    notes_map
    |> Enum.filter(fn {_key, note} -> note && note.active end)
    |> Enum.map(fn {{_track_id, beat}, _note} -> beat end)
    |> Enum.uniq()
  end

  defp generate_beat_pattern(tracks) do
    # Add some randomization for variation
    random_patterns = %{
      "kick" =>
        Enum.random([
          # Four on the floor
          [0, 4, 8, 12],
          # Syncopated
          [0, 3, 8, 11],
          # Double kick
          [0, 2, 8, 10]
        ]),
      "snare" =>
        Enum.random([
          # Standard backbeat
          [4, 12],
          # Extra snare
          [4, 7, 12],
          # Fill
          [4, 11, 12, 15]
        ]),
      "hihat" =>
        Enum.random([
          # 8th notes
          [0, 2, 4, 6, 8, 10, 12, 14],
          # 16th notes
          [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15],
          # Off-beat
          [2, 6, 10, 14],
          # Syncopated
          [0, 3, 4, 7, 8, 11, 12, 15]
        ]),
      "clap" =>
        Enum.random([
          # With snare
          [4, 12],
          # No clap
          [],
          # Off-beat
          [7, 15]
        ]),
      "crash" =>
        Enum.random([
          # Downbeat only
          [0],
          # No crash
          [],
          # Every 8 beats
          [0, 8]
        ]),
      "ride" =>
        Enum.random([
          # No ride
          [],
          # Off-beats
          [1, 3, 5, 7, 9, 11, 13, 15],
          # Quarter notes
          [0, 4, 8, 12]
        ])
    }

    # Build the notes map
    Enum.reduce(tracks, %{}, fn track, acc ->
      beats = Map.get(random_patterns, track.instrument, [])

      Enum.reduce(beats, acc, fn beat, inner_acc ->
        Map.put(inner_acc, {track.id, beat}, %{
          track_id: track.id,
          beat: beat,
          active: true
        })
      end)
    end)
  end
end
