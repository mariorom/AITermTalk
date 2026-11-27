# frozen_string_literal: true

require 'json'
require 'time'
require 'cgi'
require 'kramdown'
require 'rouge'

# Turns a stored chat JSON file into a standalone, self-contained HTML file
# (same basename, .html extension) that can be opened in any browser.
module HtmlExporter
  module_function

  # Returns the path of the written HTML file.
  def export(json_path)
    data      = JSON.parse(File.read(json_path), symbolize_names: true)
    html_path = json_path.sub(/\.json\z/, '') + '.html'
    File.write(html_path, render(data, json_path))
    html_path
  end

  # Opens `path` with the OS default application (the browser, for .html).
  # Returns true when the launcher command was spawned successfully.
  def open_in_browser(path)
    cmd =
      case RbConfig::CONFIG['host_os']
      when /darwin/                     then ['open', path]
      when /mswin|mingw|cygwin/         then ['cmd', '/c', 'start', '', path]
      else                                   ['xdg-open', path]
      end

    system(*cmd, out: File::NULL, err: File::NULL)
  end

  # ── Rendering ───────────────────────────────────────────────────────────────

  def render(data, json_path)
    name     = data[:name].to_s.empty? ? File.basename(json_path, '.json') : data[:name].to_s
    model    = data[:model_name] || data[:model_id] || 'unknown model'
    messages = data[:messages] || []
    saved_at = format_time(data[:saved_at])

    meta = [
      model,
      "#{messages.length} message#{'s' unless messages.length == 1}",
      data[:web_search_enabled] ? 'web search on' : nil,
      saved_at ? "saved #{saved_at}" : nil
    ].compact.join('  ·  ')

    <<~HTML
      <!DOCTYPE html>
      <html lang="en">
      <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>#{esc(name)} — AITermTalk</title>
      <style>
      #{stylesheet}
      </style>
      </head>
      <body>
      <header>
        <h1>#{esc(name)}</h1>
        <p class="meta">#{esc(meta)}</p>
      </header>
      <main>
      #{messages.map { |m| message_html(m) }.join("\n")}
      </main>
      <footer>#{esc(File.basename(json_path))}</footer>
      </body>
      </html>
    HTML
  end

  def message_html(msg)
    role  = msg[:role].to_s
    body  = msg[:content].to_s
    label = case role
            when 'user'      then 'You'
            when 'assistant' then 'Assistant'
            else role.empty? ? 'Message' : role.capitalize
            end

    # User text is shown verbatim (it is what was typed); assistant replies are
    # markdown, exactly as they are rendered in the terminal.
    rendered = role == 'assistant' ? markdown_to_html(body) : "<pre class=\"plain\">#{esc(body)}</pre>"

    <<~HTML
      <article class="msg #{esc(role.empty? ? 'other' : role)}">
        <div class="role">#{esc(label)}</div>
        <div class="body">#{rendered}</div>
      </article>
    HTML
  end

  def markdown_to_html(text)
    sanitize(
      Kramdown::Document.new(
        normalize_fences(text),
        input:              'kramdown',
        syntax_highlighter: 'rouge',
        auto_ids:           false,
        smart_quotes:       %w[apos apos quot quot]
      ).to_html
    )
  rescue StandardError
    "<pre class=\"plain\">#{esc(text)}</pre>"
  end

  # kramdown's parser only understands `~~~` fences, while models overwhelmingly
  # emit ``` fences — rewrite the fence lines (tracking open/close so ``` inside
  # a block is left alone).
  def normalize_fences(text)
    inside = false
    text.lines.map do |line|
      if line =~ /\A {0,3}```([^\n]*)\n?\z/
        info   = Regexp.last_match(1).strip
        line   = inside ? "~~~\n" : "~~~#{info}\n"
        inside = !inside
      end
      line
    end.join
  end

  # The HTML is opened from disk, so drop the obvious script vectors a model
  # reply could contain rather than trusting raw HTML passed through by kramdown.
  def sanitize(html)
    html
      .gsub(%r{<\s*(script|style|iframe|object|embed|form)\b[^>]*>.*?<\s*/\s*\1\s*>}mi, '')
      .gsub(%r{<\s*/?\s*(?:script|style|iframe|object|embed|link|meta|form)\b[^>]*>}i, '')
      .gsub(/\son[a-z]+\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]+)/i, '')
      .gsub(/(?:href|src)\s*=\s*(?:"\s*javascript:[^"]*"|'\s*javascript:[^']*')/i, 'href="#"')
  end

  def format_time(raw)
    return nil if raw.to_s.empty?

    Time.parse(raw.to_s).strftime('%Y-%m-%d %H:%M')
  rescue StandardError
    raw.to_s
  end

  def esc(str)
    CGI.escapeHTML(str.to_s)
  end

  # ── Styles ──────────────────────────────────────────────────────────────────

  def stylesheet
    <<~CSS
      :root {
        --bg: #f7f7f8; --panel: #ffffff; --ink: #1f2328; --dim: #6b7280;
        --line: #e5e7eb; --user: #0969da; --assistant: #1a7f37; --code-bg: #f6f8fa;
      }
      @media (prefers-color-scheme: dark) {
        :root {
          --bg: #0d1117; --panel: #161b22; --ink: #e6edf3; --dim: #8b949e;
          --line: #30363d; --user: #58a6ff; --assistant: #3fb950; --code-bg: #161b22;
        }
      }
      * { box-sizing: border-box; }
      body {
        margin: 0; padding: 2.5rem 1rem 4rem; background: var(--bg); color: var(--ink);
        font: 16px/1.6 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      }
      header, main, footer { width: 100%; margin: 0 auto; }
      header { border-bottom: 1px solid var(--line); padding-bottom: 1rem; margin-bottom: 2rem; }
      h1 { margin: 0 0 .35rem; font-size: 1.5rem; }
      .meta { margin: 0; color: var(--dim); font-size: .85rem; }
      /* Phone-chat layout: each block takes 80% of the width, assistant hugging
         the left edge, your own prompts pushed to the right. */
      .msg {
        width: 80%; margin: 0 auto 1rem 0;   /* anything but a prompt leans left */
        background: var(--panel); border: 1px solid var(--line);
        border-left: 3px solid var(--line); border-radius: 12px;
        border-top-left-radius: 4px; padding: 1rem 1.25rem;
      }
      .msg.assistant { border-left-color: var(--assistant); }
      .msg.user {
        margin: 0 0 1rem auto; border-left: 1px solid var(--line);
        border-right: 3px solid var(--user);
        border-top-left-radius: 12px; border-top-right-radius: 4px;
      }
      .role {
        font-size: .72rem; font-weight: 700; letter-spacing: .08em; text-transform: uppercase;
        color: var(--dim); margin-bottom: .5rem;
      }
      .msg.user .role { color: var(--user); text-align: right; }
      .msg.assistant .role { color: var(--assistant); }
      .body > :first-child { margin-top: 0; }
      .body > :last-child { margin-bottom: 0; }
      pre.plain { margin: 0; white-space: pre-wrap; word-wrap: break-word; font: inherit; }
      code {
        background: var(--code-bg); border: 1px solid var(--line); border-radius: 4px;
        padding: .1em .35em; font-size: .875em;
        font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
      }
      pre { overflow-x: auto; }
      pre code, .highlight pre { background: none; border: 0; padding: 0; }
      .highlight, div.highlighter-rouge {
        background: var(--code-bg); border: 1px solid var(--line); border-radius: 6px;
        padding: .85rem 1rem; overflow-x: auto; margin: 1rem 0;
      }
      div.highlighter-rouge .highlight { border: 0; padding: 0; margin: 0; }
      blockquote {
        margin: 1rem 0; padding: .1rem 1rem; border-left: 3px solid var(--line); color: var(--dim);
      }
      table { border-collapse: collapse; margin: 1rem 0; display: block; overflow-x: auto; }
      th, td { border: 1px solid var(--line); padding: .4rem .7rem; text-align: left; }
      th { background: var(--code-bg); }
      img { max-width: 100%; }
      a { color: var(--user); }
      hr { border: 0; border-top: 1px solid var(--line); margin: 1.5rem 0; }
      footer { margin-top: 2.5rem; color: var(--dim); font-size: .75rem; text-align: center; }
      #{rouge_css(:light)}
      @media (prefers-color-scheme: dark) {
      #{rouge_css(:dark)}
      }
    CSS
  end

  def rouge_css(mode)
    theme = mode == :dark ? Rouge::Themes::Github.mode(:dark) : Rouge::Themes::Github
    theme.render(scope: '.highlight')
  rescue StandardError
    ''
  end
end
