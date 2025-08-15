# BeatSync - Real-time Collaborative Music Sequencer

A Phoenix LiveView application for creating and sharing beat patterns in real-time with multiple collaborators.

## Features

- **Real-time Collaboration**: Multiple users can edit the same pattern simultaneously
- **6-Track Sequencer**: Kick, Snare, Hi-hat, Clap, Crash, and Ride tracks
- **Pattern Generator**: Automatically generate good-sounding beat patterns
- **Volume Control**: Adjustable master volume (0-100%)
- **Tempo Control**: Adjustable BPM (60-200)
- **Shareable URLs**: Each pattern has a unique URL for collaboration
- **Web Audio Synthesis**: Browser-based sound generation using Web Audio API

## Setup

To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

## Usage

1. Visit the home page to create a new pattern
2. Click on the grid to add/remove beats
3. Use the Play/Stop button to start playback
4. Adjust tempo and volume with the sliders
5. Click "Generate Mix" for an auto-generated pattern
6. Share the URL with others to collaborate in real-time

## Technical Stack

- **Phoenix Framework 1.8**: Web framework
- **Phoenix LiveView**: Real-time UI updates
- **PostgreSQL**: Database for patterns and notes
- **TypeScript**: Type-safe JavaScript for audio hooks
- **Web Audio API**: Browser-based sound synthesis
- **Tailwind CSS**: Styling

## Development

### Commands

- `mix phx.server` - Start development server
- `mix test` - Run tests
- `mix format` - Format code
- `mix assets.build` - Build assets
- `mix ecto.reset` - Reset database

### Project Structure

- `lib/cool_web/live/sequencer_live.ex` - Main LiveView module
- `lib/cool_web/live/sequencer_live.html.heex` - Sequencer template
- `assets/js/hooks/sequencer_hook.ts` - Audio synthesis and playback
- `lib/cool/music.ex` - Music context for database operations

## Changelog

### 2025-08-15
- Fixed continuous playback flow - eliminated pause between cycles
- Improved beat timing calculation using floating-point arithmetic
- Changed default pattern to 1 bar (16 beats) for seamless looping
- Fixed Generate Mix to create persistent Note records in database
- Added master volume control (0-100%)
- Fixed noise generation scheduling to prevent continuous playback
- Removed broken Vue imports to fix JavaScript errors

## Known Issues

- Vue components are temporarily disabled pending `live_vue` package installation
- Visual components (BeatVisualizer, CircularBeatIndicator) are not currently rendered

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://hexdocs.pm/phoenix/overview.html
* Docs: https://hexdocs.pm/phoenix
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
