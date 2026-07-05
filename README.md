# Zotto

A cross-platform desktop AI chat client built in Xojo, designed specifically for Xojo developers. Zotto is a **read-only AI pair programmer** that provides a unified interface for interacting with multiple LLM providers and integrates with the Xojo IDE for codebase-aware conversations.

## Design Philosophy

Zotto is intentionally **read-only**. It can analyze your code, provide feedback, suggest improvements, and generate code snippets - but it **cannot modify your project files**. This ensures you maintain full control over your codebase. The LLM suggests, you decide what to implement.

**What Zotto Can Do:**
- Read and analyze your Xojo projects
- Provide code commentary and suggestions
- Help brainstorm solutions and architectures
- Generate Xojo code for you to copy into your project

**What Zotto Cannot Do:**
- Create, modify, or delete files in your project
- Execute arbitrary IDE scripts
- Make any changes to your codebase

## Features

### Multi-Provider Support

Zotto supports multiple LLM providers through a unified abstraction layer:

- **Claude** (Anthropic) - Including extended thinking support
- **OpenAI** - GPT-4, GPT-4o, and other models
- **Gemini** (Google) - Gemini Pro and other models
- **Ollama** - Local model hosting with embedding support
- **LM Studio** - Local model inference

Switch between providers seamlessly while maintaining conversation context and history.

### Xojo IDE Integration (Read-Only)

Zotto connects directly to the running Xojo IDE via IPC socket communication for **read-only** project analysis:

- **Automatic Project Detection** - Detects open projects in the IDE
- **Project Selection** - Choose which project to work with when multiple are open
- **Codebase-Aware Conversations** - Each conversation is linked to a specific Xojo project
- **AST Parsing** - XojoKit parses your project structure for intelligent code understanding
- **Project Context Injection** - LLM receives structured information about your codebase

All IDE communication is strictly read-only - Zotto queries project information but never modifies it.

### Model Context Protocol (MCP)

Extend Zotto's capabilities with MCP servers:

- **Built-in Tools** - Native Xojo functions for codebase exploration
- **External MCP Servers** - Spawn and manage MCP server processes
- **Tool Registry** - Central management of all available tools
- **Automatic Tool Discovery** - MCP servers expose their tools automatically

### Built-in Tools (Read-Only)

Zotto includes native **read-only** tools that LLMs can use during conversations. All tools can only read project data - none can modify files.

#### Codebase Exploration

| Tool | Description |
|------|-------------|
| **ProjectOverview** | Quick overview of project structure with folder and item counts |
| **ListItems** | List children of any node (folder, class, module) |
| **GetSignatures** | View method/property signatures without loading full code |
| **ReadCode** | Retrieve full implementation of a specific method or event |
| **SearchCode** | Find text patterns across the entire codebase |

These tools use a **progressive drilling** approach - start with a high-level overview, then drill down to specific areas of interest. This keeps token usage low while giving LLMs the context they need to help with your code.

#### Documentation Search

| Tool | Description |
|------|-------------|
| **SearchDocs** | Search and retrieve Xojo documentation from bundled docset |

The **SearchDocs** tool provides efficient access to the full Xojo documentation:

- **Search mode** - Find documentation entries by keyword (e.g., "DesktopCanvas", "JSONItem")
- **Overview mode** - Get class description and property/method/event tables (~2-5K chars)
- **Member mode** - Get documentation for a specific property, method, or event (~200-500 chars)
- **Full mode** - Get complete documentation including all detailed descriptions (~20-50K chars)

The tool automatically processes raw HTML into clean Markdown, stripping navigation chrome, scripts, and other non-content elements. For API reference pages, LLMs can request just what they need - avoiding the overhead of loading 40K+ of documentation when only a single member's details are required.

#### Task Tracking

| Tool | Description |
|------|-------------|
| **Todo** | Manage a task list displayed in the sidebar |

The **Todo** tool lets LLMs track progress on multi-step tasks. When used, a collapsible "Tasks" panel appears in the sidebar showing:
- **Pending tasks** (yellow indicator)
- **In-progress tasks** (blue pulsing indicator, shows active description)
- **Completed tasks** (green indicator, strikethrough text)

The panel displays a completion count (e.g., "2/5") and automatically clears when starting a new conversation.

### Modern Chat Interface

- **Customizable Themes** - Built-in Dark and Light themes, plus create your own
- **Live Theme Preview** - Theme changes apply instantly without page reload
- **Collapsible Sidebar** - Conversation history with project filtering
- **Task Panel** - Visual progress tracking for multi-step LLM tasks
- **Streaming Responses** - Real-time token streaming from all providers
- **Thinking Blocks** - Visualize Claude's extended thinking process
- **Tool Call Display** - See which tools the LLM is using
- **Markdown Rendering** - Full markdown support with syntax highlighting
- **Xojo Syntax Highlighting** - Native Xojo code highlighting via Prism

### Conversation Management

- **Auto-Save** - Conversations persist automatically to SQLite
- **Title Generation** - Automatic conversation titles after first exchange
- **Project Filtering** - View conversations by linked project
- **Soft Delete** - Safe conversation deletion with recovery option

### Conversation Compaction

Long conversations can approach context limits, reducing the LLM's ability to respond effectively. Zotto provides **conversation compaction** to address this:

- **Automatic Warning** - When context usage exceeds 80%, a banner prompts you to compact
- **Manual Trigger** - Type `/compact` to trigger compaction at any time
- **Smart Summarization** - Older messages are summarized by the LLM, preserving key context
- **Recent Messages Preserved** - The 3 most recent user/assistant exchanges remain intact
- **Seamless Reload** - Compacted conversations load correctly with full context

**How it works:**
1. When triggered, older messages are sent to the LLM for summarization
2. The summary is injected into the system prompt for continued context
3. Original messages are archived in the database (not deleted)
4. Token usage drops significantly while conversation coherence is maintained

### Slash Commands

Type commands starting with `/` for quick actions:

| Command | Description |
|---------|-------------|
| `/compact` | Manually compact the conversation to reduce context usage |
| `/help` | Show available slash commands |

Slash commands are processed locally and don't appear in the conversation history.

## Supported Platforms

- macOS (Intel and Apple Silicon)
- Windows
- Linux

## Requirements

- **Xojo IDE** - Version 2025.03 or later (for building from source)
- **Xojo IDE Communication** - Xojo IDE must be running for IDE integration features

### Provider Requirements

Each LLM provider requires its own API key or local server:

| Provider | Requirement |
|----------|-------------|
| Claude | Anthropic API key |
| OpenAI | OpenAI API key |
| Gemini | Google AI API key |
| Ollama | Local Ollama server running |
| LM Studio | Local LM Studio server running |

## Building from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/gkjpettet/Zotto.git
   cd Zotto
   ```

2. Open `src/Zotto.xojo_project` in Xojo IDE 2025.03+

3. Build the project for your target platform

This is a source-only release. Official binaries and installer packages are not provided.

For first-run setup and day-to-day usage, see [USAGE.md](USAGE.md).

## Configuration

### Preferences Location

| Platform | Location |
|----------|----------|
| macOS | `~/Library/Application Support/Zotto/preferences.toml` |
| Windows | `%APPDATA%\Zotto\preferences.toml` |
| Linux | `~/.config/Zotto/preferences.toml` |

### Database Location

Conversations and tool configurations are stored in an SQLite database alongside the preferences file.

### Adding LLM Providers

1. Open **Settings** from the application menu
2. Navigate to the **Providers** tab
3. Click **Add Provider** and enter your API key or server URL

### Configuring MCP Servers

1. Open **Settings** from the application menu
2. Navigate to the **Tools** tab
3. Click **Add MCP Server**
4. Enter the server command and any required arguments
5. Enable the server to make its tools available

### Customizing Themes

Zotto supports full UI color customization through themes:

1. Open **Settings** from the application menu
2. Navigate to the **Appearance** tab
3. Select a theme from the dropdown (Dark or Light built-in)
4. Click any color swatch to customize with the native color picker
5. Changes apply instantly with live preview

**Theme Options:**
- **Edit Built-in Themes** - Customize Dark or Light themes (changes saved as overrides)
- **Create Custom Themes** - Duplicate an existing theme to create your own
- **Import/Export** - Share themes as JSON files
- **Restore Defaults** - Reset built-in themes to factory colors

Each theme controls 20 color properties including backgrounds, text, accents, and syntax highlighting colors.

## Usage

### Starting a New Conversation

1. Launch Zotto
2. If the Xojo IDE is running, Zotto will connect automatically
3. Select a project if multiple are open (or skip for unlinked conversations)
4. Click **New Chat** to start a conversation
5. Type your message and press Enter or click Send

### Working with Your Codebase

When connected to a Xojo project, Zotto automatically:

- Parses your project structure into an AST (read-only)
- Provides project context to the LLM
- Links conversations to the active project
- Refreshes the project cache when you save in the IDE

The LLM can analyze your code and suggest changes, but you implement them manually. This keeps you in control of every change to your codebase.

### Using Tools

Tools are automatically available when configured:

1. The LLM can invoke tools based on your requests
2. Tool calls appear in the chat as collapsible blocks
3. Tool results are fed back to the LLM for continued processing

### Managing Long Conversations

As conversations grow, context usage increases. Zotto helps manage this:

1. **Monitor Usage** - Token usage displays in the UI
2. **Automatic Prompt** - At 80% context usage, a compaction dialog appears
3. **Manual Compaction** - Type `/compact` anytime to trigger compaction
4. **Review Summary** - After compaction, older messages are summarized and archived

The original messages remain in the database and can be restored if needed. Compaction typically reduces context usage by 50-80% depending on conversation length.

## Architecture Overview

```
src/
├── App & Preferences/    # Application lifecycle, TOML preferences, theming
│   ├── Theme.xojo_code       # Theme data model (20 color properties)
│   └── ThemeManager.xojo_code # Theme operations and caching
├── Database/             # SQLite persistence (DatabaseManager)
├── IDE Communication/    # Read-only Xojo IDE integration via IPCSocket
├── LLMKit/               # Multi-provider LLM abstraction
│   ├── Base Classes/     # Shared types (Conversation, Message, etc.)
│   ├── Base Interfaces/  # Provider contracts
│   ├── Claude/           # Anthropic Claude implementation
│   ├── Gemini/           # Google Gemini implementation
│   ├── LMStudio/         # LM Studio implementation
│   ├── Ollama/           # Ollama implementation
│   └── OpenAI/           # OpenAI implementation
├── MCP Servers/          # Model Context Protocol integration
├── Misc/                 # Utilities (LogKit, TOMLKit, SemanticVersion)
├── Notifications/        # Observer pattern event system
├── Windows/              # UI windows
│   ├── Settings Window/  # Provider, tool, and appearance configuration
│   └── WinChat           # Main chat interface
└── XojoKit/              # Read-only Xojo project AST parser
    └── Nodes/            # AST node types

web/                      # Embedded HTML/CSS/JS for chat UI
├── chat.html             # Main chat template
├── chat.css              # Theme-aware styling with CSS custom properties
├── chat.js               # Xojo ↔ HTMLViewer bridge (includes theme updates)
├── prism.js              # Syntax highlighting
└── prism-xojo.js         # Xojo language support
```

### Key Components

| Component | Purpose |
|-----------|---------|
| **LLMKit** | Strategy pattern abstraction for multiple LLM providers |
| **XojoKit** | Read-only AST parser for Xojo projects with visitor pattern support |
| **IDEClient** | Read-only IPC socket communication with Xojo IDE |
| **MCPRegistry** | Central tool registry and MCP server management |
| **BuiltInTools** | Read-only native tools (ProjectOverview, ListItems, SearchDocs, Todo, etc.) |
| **ThemeManager** | Theme operations, caching, and live UI updates |
| **NotificationCentre** | Loosely-coupled event propagation |
| **DatabaseManager** | SQLite persistence for conversations and settings |

## Adding a New LLM Provider

To add support for a new LLM provider:

1. Create a new folder under `src/LLMKit/`
2. Implement the required interfaces:
   - `LLMClient` - Client initialization and model listing
   - `LLMModel` - Model metadata
   - `LLMRunningModel` - Active model instance
   - `LLMStreamConnection` - Streaming communication
3. Follow the patterns established by existing providers

## Contributing

This source is being made available for inspection, building, and forks. It is not intended to become a heavily maintained community project. See [CONTRIBUTING.md](CONTRIBUTING.md) for setup notes, coding conventions, and read-only safety requirements.

## License

Zotto is released under the MIT License. See [LICENSE](LICENSE).

## Acknowledgments

- Built with [Xojo](https://www.xojo.com/)
- Markdown rendering by [Marked](https://marked.js.org/)
- Syntax highlighting by [Prism](https://prismjs.com/)
- TOML parsing via TOMLKit
