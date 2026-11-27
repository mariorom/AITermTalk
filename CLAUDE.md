# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

AITermTalk is an interactive terminal chat client for OpenAI models, written in Ruby (3.4.7, see `.ruby-version`). There is no test suite, linter config, or build step.

## Commands

```bash
bundle install
export OPENAI_ACCESS_TOKEN=sk-...       # required; the app exits immediately without it
bundle exec ruby aitermtalk.rb          # run (or ./aitermtalk.rb)
ruby -c aitermtalk.rb lib/*.rb          # quick syntax check
```

The app needs a real TTY: input is read in raw mode, so it can't be driven by piped stdin.

## Architecture

- `aitermtalk.rb`: entry point. Forces UTF-8 on stdin/stdout, adds `lib/` to `$LOAD_PATH`, checks the API key, and runs `App.new(api_key).run`.
- `lib/models_data.rb`: the `MODELS` constant, an array of hashes. Each model's flags drive behavior elsewhere:
  - `responses_api: true` sends requests through OpenAI's stateful **Responses API**.
  - `responses_api: false` sends them through the stateless **Chat Completions API**.
  - `web_search_capable` controls web search.
  - `supports_temperature: true` sends `temperature: 0`. The GPT-6 models reject `temperature` unless reasoning effort is `none`, so they all have it set to false.
  - `shutdown_date` (optional, `YYYY-MM-DD`) marks deprecated models. The model picker shows it as a warning, in yellow before the date and red after.
  - The first entry is the fallback model for saved chats whose model is no longer listed.
- `lib/app.rb`: the whole UI and the API calls, in one `App` class.
  - **Custom line editor.** `read_input`, `redraw_input`, and `read_escape_seq` implement history, cursor movement, Ctrl+J newlines, Ctrl+C to clear, and wrap-aware redraw over `io/console` raw mode. They don't use TTY::Reader. Typing `/` at the start of a line opens `pick_command`, a filtered `TTY::Prompt` select.
  - **Adding a slash command takes three edits:** add the name to `COMMANDS`, add a description to `COMMAND_DESC`, and add a `when` branch in `handle_command` that calls a `cmd_*` method. Also update the README's command table.
  - **API calls.** `call_openai` picks the API based on `@model[:responses_api]`.
    - Responses API path: sends only the new message plus `previous_response_id` (stored on the session). If that ID has expired, it retries with the full history. Web search is enabled through the `web_search` tool.
    - Chat Completions path: sends the full history each time. No current model uses this path.
    - Both paths are wrapped in `with_rate_limit_retry`, which applies exponential backoff on 429 responses.
  - `send_message` saves the user message before the API call. On error, it pops that message and saves again.
- `lib/chat_session.rb`: `ChatSession` persists to `chats/YYYYMMDD_HHMMSS.json` (gitignored). It saves on every `add_message`. Files are listed newest first, and the newest one is restored at startup. The JSON stores `model_id`, `web_search_enabled`, `last_response_id`, and `messages`.
- `lib/html_exporter.rb`: `HtmlExporter` (module functions) turns a session JSON into a standalone `.html` file next to it, for `/view_in_browser`.
  - It converts markdown with kramdown and highlights code with Rouge. It first rewrites the ```` ``` ```` fences that models emit into the `~~~` fences kramdown understands.
  - It strips script, style, and iframe tags, event-handler attributes, and `javascript:` links.
  - It opens the file with `open`, `xdg-open`, or `start`, depending on the OS.
