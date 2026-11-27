# AITermTalk 🤖

A terminal ChatGPT client written in Ruby.

## Requirements

- Ruby 3.0+
- Bundler (`gem install bundler`)
- An OpenAI API key

## Setup

```bash
cd aitermtalk
bundle install
export OPENAI_ACCESS_TOKEN=sk-...
```

## Run

```bash
bundle exec ruby aitermtalk.rb
# or, after chmod +x:
./aitermtalk.rb
```

## Usage

### Model selection
On startup you'll see a scrollable list of models (↑↓ arrows, Enter to confirm).  
Models marked **🔍 web search** support live internet lookups.

### Prompt
The prompt shows your active model and web-search status:

```
gpt-6.2-sol 🔍on ❯ _
gpt-6.2-sol 🔍off ❯ _
```

### Commands
Type `/` to open the command picker — a live-filtered dropdown similar to IRB.  
Start typing letters to filter, use ↑↓ to navigate, Enter to run, Esc to cancel.

| Command              | Description                                       |
|----------------------|---------------------------------------------------|
| `/select_model`      | Switch to a different model                       |
| `/help`              | Show the command list in the terminal             |
| `/exit`              | Save and quit                                     |
| `/enable_websearch`  | Enable web search (requires a compatible model)   |
| `/disable_websearch` | Disable web search                                |
| `/clear`             | Clear the terminal                                |
| `/new`               | Start a fresh chat session                        |
| `/name`              | Rename the current session                        |
| `/chats`             | Browse saved sessions and load one                |
| `/delete`            | Delete the current session (with confirmation)    |
| `/delete_and_new`    | Delete the current session and start a fresh one  |
| `/view_in_browser`   | Render the current session as HTML and open it    |

### Keyboard shortcuts

| Key | Action |
|-----|--------|
| `Enter` | Send the prompt |
| `Ctrl+J` | Insert a newline (multi-line input) |
| `Alt+Enter` | Insert a newline (if terminal has Meta key enabled) |
| `↑` / `↓` | Navigate prompt history |
| `←` / `→` | Move cursor left / right |
| `Home` / `End` | Jump to start / end of input |
| `Delete` | Forward-delete character under cursor |
| `Backspace` | Delete character before cursor |
| `Ctrl+C` | Clear the current prompt |
| `Ctrl+D` | Save and exit (EOF) |
| `Esc` | Cancel current command menu |

### Multi-line input

Press **Ctrl+J** (or **Alt+Enter** with Meta key enabled in your terminal) to insert  
a newline inside your message. Press **Enter** to send.

> **macOS tip:** to enable Alt+Enter, go to  
> *Terminal → Settings → Profiles → Keyboard* and check **"Use Option as Meta key"**.  
> In iTerm2: *Preferences → Profiles → Keys → Left Option key → Esc+*.

## Chat storage

Every conversation is automatically saved to `chats/YYYYMMDD_HHMMSS.json`.  
The last session is restored automatically when you restart the app.  
Sessions with no messages are never written to disk.

`/view_in_browser` saves the session and writes a standalone
`chats/YYYYMMDD_HHMMSS.html` next to the JSON (same name, `.html` extension),
then opens it with your default browser. Assistant replies keep their markdown
formatting — headings, tables, and syntax-highlighted code blocks — and the page
follows your system light/dark preference. The file is regenerated on every run,
so it always reflects the current conversation.

## Web search

All listed models support web search. When enabled, requests include OpenAI's
`web_search` tool (Responses API), so replies can be grounded in real-time
internet results.

## Temperature

Models flagged `supports_temperature: true` in `lib/models_data.rb` are sent
`temperature: 0`. The current GPT-6 models reject `temperature` unless reasoning
is disabled, so it is not sent to them (nor to o3); GPT-4o and GPT-4o Mini use it.
