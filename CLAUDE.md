# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Approach

### Before Writing Code
1. **Always use context7 MCP server** to search for latest documentation and best practices for Phoenix Framework and Elixir
2. **Think deeply and plan thoroughly** before implementation - understand the full scope and implications
3. **Break down complex tasks** into smaller, manageable steps
4. **Review existing patterns** in the codebase before adding new code

## Commands

### Development
- `mix setup` - Install and setup dependencies (runs deps.get, ecto.setup, assets.setup, assets.build)
- `mix phx.server` - Start Phoenix development server
- `iex -S mix phx.server` - Start Phoenix server in interactive Elixir shell for debugging

### Testing
- `mix test` - Run all tests
- `mix test test/specific_test.exs` - Run specific test file
- `mix test test/specific_test.exs:42` - Run test at specific line
- `mix test --failed` - Run only previously failed tests

### Database
- `mix ecto.create` - Create database
- `mix ecto.migrate` - Run migrations
- `mix ecto.reset` - Drop, create, migrate, and seed database
- `mix run priv/repo/seeds.exs` - Run seed data

### Code Quality
- `mix precommit` - Run pre-commit checks (compile with warnings as errors, unlock unused deps, format, test)
- `mix format` - Format code
- `mix compile --warning-as-errors` - Compile with warnings as errors

### Assets
- `mix assets.build` - Build Tailwind CSS and ESBuild assets
- `mix assets.deploy` - Build and minify assets for production

## Architecture

### Phoenix v1.8 Application Structure

This is a Phoenix v1.8 web application using:
- **Phoenix LiveView 1.1.0** for interactive UI without custom JavaScript
- **Ecto** with PostgreSQL for database operations
- **Tailwind CSS** for styling
- **ESBuild** for JavaScript bundling
- **TypeScript** for type-safe JavaScript hooks
- **Web Audio API** for browser-based sound synthesis
- **Req** library for HTTP requests (preferred over httpoison/tesla)
- **Bandit** as the web server

### Module Organization

**Core Application (`lib/cool/`)**
- `Cool.Application` - OTP application supervisor
- `Cool.Repo` - Ecto repository for database access
- `Cool.Mailer` - Email delivery via Swoosh

**Web Layer (`lib/cool_web/`)**
- `CoolWeb` - Web interface macros providing `use CoolWeb, :controller`, `:html`, `:live_view`, etc.
- `CoolWeb.Router` - Route definitions with `:browser` and `:api` pipelines
- `CoolWeb.Endpoint` - HTTP endpoint configuration
- `CoolWeb.Telemetry` - Metrics and monitoring

**Components & Layouts**
- `CoolWeb.CoreComponents` - Reusable UI components (`<.input>`, `<.icon>`, `<.form>`, etc.)
- `CoolWeb.Layouts` - Application layouts with `<Layouts.app>` wrapper

### Key Patterns

**Module Usage Pattern**
When you use `use CoolWeb, :controller` or similar, it injects the appropriate imports and aliases defined in `lib/cool_web.ex`. This provides:
- Route helpers via `~p` sigil
- Component imports from CoreComponents
- Gettext for translations
- Layout aliases

**Router Scoping**
The router uses scoped aliases - within `scope "/", CoolWeb do`, controller modules are automatically prefixed with `CoolWeb`:
```elixir
scope "/", CoolWeb do
  get "/", PageController, :home  # References CoolWeb.PageController
end
```

**LiveView Conventions**
- LiveViews named with `Live` suffix: `CoolWeb.SomethingLive`
- Always wrap content with `<Layouts.app flash={@flash}>`
- Use streams for collections to avoid memory issues
- Prefer `push_navigate`/`push_patch` over deprecated `live_redirect`/`live_patch`

**Form Handling**
Always use `to_form/2` in LiveViews and `<.form for={@form}>` in templates:
```elixir
# In LiveView
assign(socket, form: to_form(changeset))

# In template
<.form for={@form} id="unique-id">
  <.input field={@form[:field]} />
</.form>
```

## Critical Rules from AGENTS.md

### Elixir
- Lists don't support index access `list[0]` - use `Enum.at(list, 0)`
- Variables are immutable but rebindable - assign block expression results
- Never use map access syntax on structs - use dot notation
- Use built-in Date/Time/DateTime modules, not external packages
- Never nest multiple modules in same file

### Phoenix HTML/HEEx
- Use `~H` sigil or `.html.heex` files only
- Use `{...}` for attribute interpolation, `<%= ... %>` for body content
- Class lists must use array syntax: `class={["class1", condition && "class2"]}`
- Use `<%!-- comment --%>` for template comments
- Never use `<% Enum.each %>` - always use `<%= for item <- @items do %>`

### LiveView
- Use streams for collections: `stream(socket, :items, items)`
- Template must have `phx-update="stream"` and proper ID structure
- Never use changeset directly in templates - always use `to_form/2`
- Forms need unique DOM IDs for testing
- Test with `Phoenix.LiveViewTest` functions, not raw HTML

### Development Practices
- Run `mix precommit` before committing changes
- Use Req library for HTTP requests (already included)
- Add DOM IDs to key elements for testing
- Focus on testing outcomes, not implementation details

## BeatSync Application

### Overview
BeatSync is a real-time collaborative music sequencer built with Phoenix LiveView. It allows multiple users to create and edit beat patterns together in real-time.

### Key Features
- 6-track drum sequencer (kick, snare, hihat, clap, crash, ride)
- Real-time collaboration via Phoenix PubSub
- Web Audio API synthesis for sound generation
- Pattern generation with musical presets
- Volume and tempo controls
- Shareable pattern URLs

### Known Issues
- Vue components (`BeatVisualizer`, `CircularBeatIndicator`) are temporarily disabled
- The `live_vue` package needs to be installed to enable Vue integration

### Recent Fixes (2025-08-15)
- Fixed `generate_mix` to create persistent Note records in database
- Added master volume control with gain node
- Fixed noise generation scheduling to prevent continuous playback
- Removed broken Vue imports to fix JavaScript errors