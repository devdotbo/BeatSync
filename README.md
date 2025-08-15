# BeatSync

A real-time collaborative music sequencer built with Phoenix LiveView and Web Audio API.

![Phoenix](https://img.shields.io/badge/Phoenix-1.8-orange)
![LiveView](https://img.shields.io/badge/LiveView-1.1-purple)
![Elixir](https://img.shields.io/badge/Elixir-1.15+-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## 🎵 Features

- **Real-time Collaboration** - Multiple users can edit the same beat pattern simultaneously
- **6-Track Drum Sequencer** - Kick, Snare, Hi-hat, Clap, Crash, and Ride tracks
- **Auto-Pattern Generator** - Generate musically-pleasing beat patterns with one click
- **Adjustable Controls** - Master volume (0-100%) and tempo (60-200 BPM)
- **Shareable URLs** - Each pattern has a unique URL for instant collaboration
- **Browser-Based Synthesis** - No plugins required, all sounds generated via Web Audio API

## 🚀 Quick Start

### Prerequisites

- Elixir 1.15 or later
- Phoenix 1.8
- PostgreSQL
- Node.js 18+ (for assets)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/beatsync.git
cd beatsync
```

2. Install dependencies and setup database:
```bash
mix setup
```

3. Start the Phoenix server:
```bash
mix phx.server
```

4. Visit [`http://localhost:4000`](http://localhost:4000) in your browser

## 🎮 Usage

1. **Create a Pattern** - Visit the home page to start with a new pattern
2. **Add Beats** - Click on the grid cells to toggle beats on/off
3. **Control Playback** - Use Play/Stop button or spacebar
4. **Adjust Settings** - Modify tempo and volume with the sliders
5. **Generate Patterns** - Click "Generate Mix" for instant inspiration
6. **Collaborate** - Share your pattern URL with others for real-time jamming

## 🛠️ Technology Stack

- **[Phoenix Framework 1.8](https://www.phoenixframework.org/)** - Productive web framework
- **[Phoenix LiveView 1.1](https://hexdocs.pm/phoenix_live_view)** - Rich, interactive UIs without JavaScript
- **[PostgreSQL](https://www.postgresql.org/)** - Reliable database for patterns and notes
- **[TypeScript](https://www.typescriptlang.org/)** - Type-safe audio hooks
- **[Web Audio API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API)** - Browser-based sound synthesis
- **[Tailwind CSS](https://tailwindcss.com/)** - Utility-first CSS framework
- **[Vue 3](https://vuejs.org/)** - Progressive JavaScript framework (via LiveVue integration)

## 📁 Project Structure

```
beatsync/
├── lib/
│   ├── cool/             # Business logic
│   │   └── music.ex      # Music context for patterns/notes
│   └── cool_web/         # Web interface
│       └── live/         # LiveView modules
│           └── sequencer_live.ex
├── assets/
│   ├── js/
│   │   └── hooks/       # TypeScript hooks
│   │       └── sequencer_hook.ts
│   └── vue/              # Vue components
│       ├── BeatVisualizer.vue
│       └── CircularBeatIndicator.vue
└── priv/
    └── repo/            # Database migrations
```

## 🧑‍💻 Development

### Available Commands

```bash
# Development
mix phx.server           # Start development server
iex -S mix phx.server   # Start server in interactive shell

# Testing
mix test                # Run all tests
mix test --failed       # Run previously failed tests

# Code Quality
mix format              # Format code
mix precommit          # Run pre-commit checks

# Database
mix ecto.reset         # Reset database
mix ecto.migrate       # Run migrations

# Assets
mix assets.build       # Build assets
mix assets.deploy      # Build for production
```

### Vue Integration Status

BeatSync includes Vue 3 components through the LiveVue package (v0.7.2):
- ✅ LiveVue package installed and configured
- ✅ Vue 3 and TypeScript setup complete
- ⚠️ Vue components temporarily commented out in templates
- 📦 Components ready: `BeatVisualizer.vue`, `CircularBeatIndicator.vue`

To enable Vue components, uncomment the relevant sections in `sequencer_live.html.heex`.

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md) for a detailed version history.

## 🐛 Known Issues

- Vue visualizer components are temporarily disabled but can be re-enabled
- Pattern sharing requires database persistence (implemented)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Resources

- [Phoenix Framework Documentation](https://hexdocs.pm/phoenix)
- [LiveView Documentation](https://hexdocs.pm/phoenix_live_view)
- [Web Audio API Reference](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API)
- [Elixir Documentation](https://elixir-lang.org/docs.html)

## 🙏 Acknowledgments

Built with [Phoenix Framework](https://www.phoenixframework.org/) by the Elixir community.