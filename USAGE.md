# Zotto Usage Guide

This guide describes how to use Zotto after you have built and launched the app.
Build instructions live in `BUILDING.md`.

Zotto is a read-only AI pair programmer for Xojo developers. It can inspect your
project, answer questions, suggest changes, and generate code snippets, but its
built-in IDE integration and built-in tools do not modify your project files.

## Contents

- [First Run](#first-run)
- [Configure An AI Provider](#configure-an-ai-provider)
- [Connect To The Xojo IDE](#connect-to-the-xojo-ide)
- [Start A Conversation](#start-a-conversation)
- [Chat Window](#chat-window)
- [Built-in Tools](#built-in-tools)
- [MCP Servers](#mcp-servers)
- [Slash Commands](#slash-commands)
- [Conversation Compaction](#conversation-compaction)
- [Settings](#settings)
- [Troubleshooting](#troubleshooting)
- [Privacy And Data Flow](#privacy-and-data-flow)

## First Run

1. Launch Zotto.
2. Open Settings.
3. Configure at least one AI provider.
4. Optional: launch the Xojo IDE and open a project so Zotto can connect to it.
5. Start a new chat and ask a question.

Zotto can answer general Xojo questions without an IDE connection. Project-aware
code analysis requires a running Xojo IDE with a supported text or XML project
open.

## Configure An AI Provider

Zotto needs at least one provider before it can chat.

| Provider | Type | Requirement |
|----------|------|-------------|
| Claude | Cloud | Anthropic API key |
| OpenAI | Cloud | OpenAI API key |
| Gemini | Cloud | Google AI Studio API key |
| Ollama | Local | Running Ollama server |
| LM Studio | Local | Running LM Studio server |

### Add A Provider

1. Open Settings.
2. Select the Providers panel.
3. Click Add.
4. Choose the provider type.
5. Enter the API key for cloud providers.
6. Check the endpoint.
7. Click Refresh to load available models.
8. Select a model.
9. Mark the provider/model as default if you want new chats to use it.

### API Keys

Cloud provider keys are available from the provider dashboards:

| Provider | API key page |
|----------|--------------|
| Claude | `https://console.anthropic.com/` |
| OpenAI | `https://platform.openai.com/api-keys` |
| Gemini | `https://aistudio.google.com/apikey` |

Keep API keys private. Anyone with a key can usually spend against that provider
account.

### Endpoints

Most users should keep the default endpoint. Custom endpoints are useful for
OpenAI-compatible providers, API proxies, self-hosted gateways, and enterprise
deployments.

For OpenAI-compatible providers, enter the base URL without `/v1`. Zotto appends
the provider-specific paths itself.

| Provider | Endpoint example |
|----------|------------------|
| OpenAI | `https://api.openai.com` |
| xAI | `https://api.x.ai` |
| OpenRouter | `https://openrouter.ai/api` |
| Together AI | `https://api.together.xyz` |
| Groq | `https://api.groq.com/openai` |
| Fireworks AI | `https://api.fireworks.ai/inference` |

### Ollama

1. Install Ollama from `https://ollama.com/`.
2. Pull a model, for example `ollama pull gpt-oss:20b`.
3. Make sure Ollama is running.
4. Add Ollama as a provider in Zotto.
5. Use the default endpoint, usually `http://localhost:11434`.
6. Click Refresh and select one of the downloaded models.

### LM Studio

1. Install LM Studio from `https://lmstudio.ai/`.
2. Download a model in LM Studio.
3. Start LM Studio's local server.
4. Add LM Studio as a provider in Zotto.
5. Use the endpoint shown by LM Studio, usually `http://localhost:1234`.
6. Click Refresh and select the loaded model.

## Connect To The Xojo IDE

Zotto connects to the running Xojo IDE over a local `IPCSocket`. The connection
is read-only. Zotto queries open projects and parses source files into an
in-memory project model.

### Supported Project Formats

| Format | Extension |
|--------|-----------|
| Text project | `.xojo_project` |
| XML project | `.xojo_xml_project` |

Xojo binary projects are not supported for codebase analysis.

### Connect

1. Launch the Xojo IDE.
2. Open a supported project.
3. Launch Zotto.
4. Wait for the IDE status indicator at the bottom of the sidebar.
5. If several projects are open, click the IDE status area and choose one.

### Connection Status

| Status | Meaning |
|--------|---------|
| Green | Connected to the Xojo IDE |
| Grey | IDE not detected |
| Red | Connection error |

### What Zotto Reads

When connected, Zotto can read:

- Project structure.
- Folders, classes, modules, windows, controls, menus, and toolbars.
- Methods, events, properties, constants, enums, and interfaces.
- Method and event code when requested by the assistant through a tool call.

The built-in tools cannot:

- Create, edit, move, or delete project files.
- Add project items.
- Execute arbitrary IDE scripts.
- Modify source code.

External MCP servers are different. They run as local processes and may have
whatever file, network, or system access their implementation provides.

### Refresh Project Context

Project parsing is not a live stream of every IDE change. If you restructure the
project while a conversation is open, type:

```text
/refresh
```

This asks the assistant to refresh its project overview.

## Start A Conversation

1. Click New Chat.
2. Type a message in the input field.
3. Press Enter or click Send.
4. Wait for the response to stream in.

Use Shift+Enter to insert a newline without sending.

Example prompts:

- `What does DesktopCanvas do?`
- `Write a method that validates an email address.`
- `Review my App.Opening event handler.`
- `Find where this class is used.`
- `How should I structure this window controller?`

When an IDE-connected project is available, the assistant can call tools to
inspect your code before answering.

## Chat Window

The main window has a sidebar and a chat area.

### Sidebar

The sidebar shows recent conversations, search, edit controls, and IDE status.

Conversation entries include:

- Title.
- Last updated time.
- Project association, when applicable.

Use New Chat to start a fresh conversation. Existing conversations are saved
automatically.

### Conversation Search

Use the search field in the sidebar to filter conversations by text.

To search within the current conversation, use Edit > Find or press Cmd+F on
macOS and Ctrl+F on Windows/Linux.

### Edit Mode

Use edit mode to select and delete multiple conversations from the sidebar.

### Project Mismatch Warning

Each conversation remembers the project it was created with. If you open a
conversation while connected to a different project, Zotto shows a warning. You
can continue, switch back to the original project, or start a new conversation.

### Message Types

| Message type | Meaning |
|--------------|---------|
| User message | Your message |
| Assistant message | AI response |
| System notice | Local status or command feedback |
| Thinking block | Model reasoning, when supported by the provider |
| Tool call block | A tool used by the assistant |

### Streaming

Responses stream as the provider returns tokens. While streaming, Send becomes
Stop. Click Stop to cancel the current response.

### Code Blocks

Code is rendered as Markdown and highlighted with Prism. Xojo code receives
Xojo-specific syntax highlighting. Hover over a code block to reveal the copy
button.

### Context Menus

Right-click conversations, links, and selected text for actions such as rename,
delete, copy, copy link, or open link in browser.

## Built-in Tools

Zotto includes built-in read-only tools for project exploration and Xojo
documentation lookup. The assistant chooses when to use them.

Tool calls appear in the conversation as collapsible blocks showing the tool
name, parameters, and status.

### Codebase Tools

These tools require an IDE-connected project.

| Tool | Purpose |
|------|---------|
| `ProjectOverview` | Show high-level project structure and item counts |
| `ListItems` | List children of a folder or code container |
| `GetSignatures` | Show method, event, property, and constant signatures |
| `ReadCode` | Read a specific method or event implementation |
| `SearchCode` | Search the project for a text pattern |

The assistant usually explores progressively:

1. Start with `ProjectOverview`.
2. Use `ListItems` to drill into relevant folders.
3. Use `GetSignatures` to understand a class or module.
4. Use `ReadCode` only when implementation detail matters.
5. Use `SearchCode` to find definitions and usages.

### Documentation Tool

`SearchDocs` searches the bundled Xojo documentation.

It can:

- Search by query, such as `DesktopCanvas` or `JSONItem`.
- Retrieve an overview for a documentation entry.
- Retrieve a specific member, such as a method, property, or event.
- Retrieve a full documentation page when needed.

`SearchDocs` can work without an IDE-connected project, as long as the bundled
docset is available in the build.

### Todo Tool

The `Todo` tool lets the assistant maintain a task list during multi-step work.
When used, Zotto shows a task panel in the sidebar with pending, in-progress,
and completed items. The list clears when a new conversation starts.

### Node IDs

Codebase tools refer to project items with node IDs. You normally do not need to
write these yourself, but they may appear in tool call details.

Examples:

```text
MyApp.Windows.MainWindow:Window
MyApp.Modules.Utils:Module
MyApp.Classes.Customer:Class
MyApp.Classes.Customer.Save:Method
```

## MCP Servers

Zotto can start MCP servers and expose their tools to the assistant.

MCP servers are external programs. They can provide access to databases, files,
issue trackers, documentation systems, web APIs, CI systems, or custom internal
tools.

### Add An MCP Server

1. Open Settings.
2. Select the Tools panel.
3. Click Add.
4. Enter a friendly name.
5. Enter the command to run.
6. Enter arguments, one per line.
7. Enter environment variables as `KEY=value`, one per line.
8. Click Add.

Zotto starts the server and discovers its tools. If discovery succeeds, those
tools appear in the tools list.

### Examples

Node.js filesystem server:

| Field | Value |
|-------|-------|
| Name | `Filesystem` |
| Command | `npx` |
| Arguments | `-y`, `@anthropic/mcp-server-filesystem`, `/path/to/allowed/directory` |

GitHub server:

| Field | Value |
|-------|-------|
| Name | `GitHub` |
| Command | `npx` |
| Arguments | `-y`, `@anthropic/mcp-server-github` |
| Environment | `GITHUB_TOKEN=your_token_here` |

SQLite server:

| Field | Value |
|-------|-------|
| Name | `SQLite` |
| Command | `uvx` |
| Arguments | `mcp-server-sqlite`, `--db-path`, `/path/to/database.db` |

Standalone executable:

| Field | Value |
|-------|-------|
| Name | `My Custom Server` |
| Command | `/usr/local/bin/my-mcp-server` |
| Arguments | `--config`, `/path/to/config.json` |

### Manage MCP Servers

Use the Tools panel to:

- Enable or disable tools.
- Edit MCP server configuration.
- Delete MCP servers.
- Inspect startup errors.

Built-in tools cannot be deleted.

### MCP Security

MCP servers run locally with your user permissions. They may be able to:

- Read and write files.
- Make network requests.
- Run other programs.
- Access environment variables.
- Use credentials you provide.

Only add MCP servers from sources you trust. Prefer environment variables for
secrets, limit filesystem servers to specific directories, and remove tools you
no longer need.

## Slash Commands

Type slash commands in the chat input.

| Command | Purpose |
|---------|---------|
| `/clear` | Clear the current conversation and start fresh |
| `/compact` | Manually trigger conversation compaction |
| `/refresh` | Ask the assistant to refresh project context |
| `/help` | Show available slash commands |

Most slash commands are processed locally and are not sent to the AI. `/refresh`
sends a message asking the assistant to call `ProjectOverview`, so it appears in
conversation history.

### `/clear`

Clears the current conversation view and resets conversation state.

```text
/clear
```

### `/compact`

Starts manual compaction for the current conversation.

```text
/compact
```

Zotto shows how much context is in use and how many messages will be archived
before asking for confirmation.

### `/refresh`

Asks the assistant to refresh its knowledge of the connected project.

```text
/refresh
```

Use this after adding, removing, renaming, or reorganizing project items in the
Xojo IDE.

### `/help`

Shows the available slash commands.

```text
/help
```

## Conversation Compaction

Long conversations consume more of the model context window. Compaction reduces
context usage by summarizing older messages while preserving recent exchanges.

### Why Compact

Compaction can help with:

- Very long conversations.
- Conversations with many tool calls.
- Slower responses caused by large context.
- Provider errors caused by context limits.
- Higher cloud provider token costs.

### How Compaction Works

When compaction runs:

1. Recent messages are preserved.
2. Older messages are summarized by the configured model.
3. The summary is injected into the conversation context.
4. Original messages are archived in the local database.
5. The conversation continues from the recent preserved messages.

Archived messages are not sent to the provider after compaction. They remain in
the database.

### Automatic Compaction

Automatic compaction can be enabled in Settings > General.

When context usage exceeds the configured threshold, Zotto shows a dialog asking
whether to compact. It does not silently compact without confirmation.

### Manual Compaction

Use `/compact` to start compaction yourself.

### What The Summary Includes

The summary tries to preserve:

- Main topics discussed.
- Decisions made.
- Requirements and constraints.
- Important code details.
- Tool calls and their purpose.

The summary does not preserve exact wording or full tool call results.

### Tips

- Start a new conversation for unrelated topics.
- Compact before a conversation reaches the provider limit.
- Use focused prompts.
- Let the assistant inspect signatures before reading large methods.

## Settings

Open Settings from the application menu.

### General

General settings control chat display and compaction behavior.

| Setting | Purpose |
|---------|---------|
| Expand thinking blocks by default | Start model thinking sections expanded |
| Expand tool calls by default | Start tool call blocks expanded |
| Automatically compact conversations | Prompt for compaction when context usage is high |
| Compaction threshold | Context percentage that triggers a compaction prompt |

### Providers

The Providers panel controls provider credentials, endpoints, models, and the
default provider/model for new conversations.

Use Refresh when:

- Adding a provider for the first time.
- A provider releases new models.
- A local model server starts or changes.
- Troubleshooting a model list failure.

### Tools

The Tools panel controls built-in tools and MCP servers.

You can:

- Enable or disable tools.
- Add MCP servers.
- Edit MCP server configuration.
- Delete MCP servers.
- Inspect tool descriptions and startup errors.

### Coding

The Coding panel controls how the assistant writes and discusses Xojo code.

| Setting | Purpose |
|---------|---------|
| Base system prompt | Defines the assistant's role |
| API version | Chooses API 2.0 or API 1.0 conventions |
| Comment style | Chooses `//` or apostrophe comments |
| Method documentation | Chooses `///` method docs or none |
| Custom instructions | Adds project or team-specific guidance |

The final system prompt combines the base prompt, coding rules, current project
context, and custom instructions.

Example custom instructions:

```text
Private properties start with m.
Use parameterized queries for all database access.
Prefer small methods with explicit error handling.
Generated methods should begin with a /// documentation comment.
```

### Appearance

The Appearance panel controls themes and syntax colors.

Zotto includes Dark and Light themes. You can:

- Switch themes.
- Follow the system light/dark appearance.
- Edit UI colors.
- Edit syntax highlighting colors.
- Restore defaults.
- Import and export theme JSON files.

Theme changes apply live.

## Troubleshooting

### No Models Appear

- Check the API key.
- Check the endpoint URL.
- Confirm internet access for cloud providers.
- Confirm the local server is running for Ollama or LM Studio.
- Confirm the local server port matches the endpoint.

### Authentication Failed

- Re-copy the API key.
- Check that the provider account is active.
- Check that the key has not been revoked.
- Confirm the endpoint matches the provider.

### Connection Refused

- For cloud providers, check network access.
- For local providers, start the local server.
- Confirm the configured host and port.

### IDE Does Not Connect

- Make sure the Xojo IDE is running.
- Open a supported project in the IDE.
- Restart Zotto.
- Check that local socket connections are not blocked.

### Tools Do Not Appear

- For built-in code tools, connect to a Xojo project.
- For `SearchDocs`, confirm the docset is bundled with the build.
- For MCP tools, check the server command, arguments, and startup errors.

### MCP Server Fails

Try running the same command in a terminal. Check:

- The executable exists.
- The package or script can be found.
- Required runtimes such as Node.js, Python, or `uvx` are installed.
- Required environment variables are set.
- The server supports MCP tool discovery.

## Privacy And Data Flow

Zotto stores preferences, provider configuration, tool configuration, and
conversation history locally on your machine.

When you send a message, Zotto sends conversation content to the selected AI
provider. If project-aware tools are used, relevant code snippets or project
metadata may also be sent to that provider as part of the conversation.

Zotto does not operate a server for your conversations. Review the privacy and
data retention policy for each AI provider you configure.

MCP servers are local processes configured by you. Their data access depends on
the server implementation and the permissions available to your user account.
