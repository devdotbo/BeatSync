# Changelog

All notable changes to BeatSync will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2025-08-15

### Added
- Master volume control (0-100%) with Web Audio API gain node
- Floating-point arithmetic for precise beat calculation

### Fixed
- Continuous playback flow - eliminated pause between cycles
  - Changed default pattern to 1 bar (16 beats) for seamless looping
  - Improved tick scheduling to align with actual beat timing
- Generate Mix functionality now creates persistent Note records in database
- Noise generation scheduling to prevent continuous playback
- Removed broken Vue imports that caused JavaScript errors

### Known Issues
- Vue components (`BeatVisualizer`, `CircularBeatIndicator`) temporarily disabled
- `live_vue` package needs to be installed for Vue integration

## [0.1.1] - 2025-01-14

### Added
- LiveVue integration for Vue.js components within Phoenix LiveView
- Animated beat visualizer component with particle effects and waveform display
- Circular beat indicator showing current position and active beats
- Real-time visual feedback synchronized with music playback
- Enhanced visual effects including glow, particles, and pulse animations

### Changed
- Removed Phoenix framework header (logo, navigation, theme toggle)
- Made BeatSync fullscreen with fixed positioning
- Simplified app layout for cleaner, distraction-free interface
- Optimized screen space usage with reduced padding

## [0.1.0] - 2025-01-14

### Added
- Initial release of BeatSync - Real-time Collaborative Music Sequencer
- Real-time collaboration using Phoenix PubSub
- Synchronized playback across all connected clients
- Individual mute controls per user
- Web Audio API integration for browser-based sound synthesis
- 6 instrument tracks: Kick, Snare, Hi-hat, Clap, Crash, Ride
- Interactive 16-beat grid with visual feedback
- Pattern generator for creating musical beats
- Continuous looping without pauses
- Shareable pattern URLs for collaboration
- Tempo control (60-200 BPM)
- TypeScript support for enhanced type safety
- Responsive design with Tailwind CSS

### Changed
- BeatSync is now the default homepage (root path `/`)
- Removed default Phoenix welcome page

### Fixed
- Fixed continuous noise issue when starting playback
- Improved audio buffer management to prevent audio glitches

### Technical Details
- Built with Phoenix 1.8 and LiveView 1.1.0
- Elixir-based backend with Ecto/PostgreSQL
- TypeScript-enabled frontend with ESBuild
- Tailwind CSS for styling
- Bandit web server

## Features Comparison

Why BeatSync is "easy with Phoenix/Elixir and hard with something else":

| Feature | Phoenix/Elixir Implementation | Traditional Stack Complexity |
|---------|------------------------------|------------------------------|
| Real-time Sync | Built-in PubSub, single line broadcast | Requires WebSocket server, state management, sync logic |
| Collaborative State | Automatic via LiveView | Complex state reconciliation, conflict resolution |
| Server-Rendered UI | LiveView handles everything | Separate API + frontend framework + state sync |
| Latency Compensation | System.system_time synchronization | Custom time sync protocol implementation |
| Concurrent Users | BEAM VM handles millions | Thread pool management, scaling concerns |
| Pattern Persistence | Ecto + LiveView integration | Separate API layer, frontend data fetching |
| Hot Code Reloading | Built into BEAM/Phoenix | Complex deployment strategies |

## Development Setup

```bash
# Install dependencies
mix setup

# Start Phoenix server
mix phx.server

# Run tests
mix test

# Run pre-commit checks
mix precommit
```

Visit [`localhost:4000`](http://localhost:4000) to start creating beats!

## License

This project is licensed under the MIT License.