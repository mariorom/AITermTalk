# frozen_string_literal: true

# The first entry is the fallback used when a saved chat references a model
# that is no longer listed here.
#
# supports_temperature: when true, requests are sent with temperature 0 (the
# lowest/most deterministic). The GPT-6 models reject `temperature` unless
# reasoning effort is set to "none", so it is disabled for them (and for o3).
#
# shutdown_date: optional YYYY-MM-DD; shown as a warning in the model picker.
MODELS = [
  {
    id:                   'gpt-6.2-sol',
    short_name:           'gpt-6.2-sol',
    name:                 'GPT-6.2 Sol',
    description:          'Go-to model for everyday work',
    input_price:          '$2.00 / 1M tokens',
    output_price:         '$10.00 / 1M tokens',
    web_search_capable:   true,
    responses_api:        true,
    supports_temperature: false
  },
  {
    id:                   'gpt-6.2-astra',
    short_name:           'gpt-6.2-astra',
    name:                 'GPT-6.2 Astra',
    description:          'Most capable model, for the hardest problems',
    input_price:          '$8.00 / 1M tokens',
    output_price:         '$40.00 / 1M tokens',
    web_search_capable:   true,
    responses_api:        true,
    supports_temperature: false
  },
  {
    id:                   'gpt-6.1-terra',
    short_name:           'gpt-6.1-terra',
    name:                 'GPT-6.1 Terra',
    description:          'Fast, efficient model',
    input_price:          '$1.00 / 1M tokens',
    output_price:         '$5.00 / 1M tokens',
    web_search_capable:   true,
    responses_api:        true,
    supports_temperature: false
  },
  {
    id:                   'gpt-6-luna',
    short_name:           'gpt-6-luna',
    name:                 'GPT-6 Luna',
    description:          'Cheapest model, for focused high-volume tasks',
    input_price:          '$0.10 / 1M tokens',
    output_price:         '$0.50 / 1M tokens',
    web_search_capable:   true,
    responses_api:        true,
    supports_temperature: false
  },

  # ── Deprecated but still available — remove after their shutdown dates ──
  {
    id:                   'gpt-4o',
    short_name:           'gpt-4o',
    name:                 'GPT-4o',
    description:          'Previous-generation multimodal model',
    shutdown_date:        '2027-01-14',
    input_price:          '$2.50 / 1M tokens',
    output_price:         '$10.00 / 1M tokens',
    web_search_capable:   true,
    responses_api:        true,
    supports_temperature: true
  },
  {
    id:                   'gpt-4o-mini',
    short_name:           'gpt-4o-mini',
    name:                 'GPT-4o Mini',
    description:          'Previous-generation small, fast model',
    shutdown_date:        '2027-01-14',
    input_price:          '$0.15 / 1M tokens',
    output_price:         '$0.60 / 1M tokens',
    web_search_capable:   true,
    responses_api:        true,
    supports_temperature: true
  },
  {
    id:                   'o3',
    short_name:           'o3',
    name:                 'o3',
    description:          'Previous-generation reasoning model',
    shutdown_date:        '2026-12-11',
    input_price:          '$2.00 / 1M tokens',
    output_price:         '$8.00 / 1M tokens',
    web_search_capable:   true,
    responses_api:        true,
    supports_temperature: false
  }
].freeze
