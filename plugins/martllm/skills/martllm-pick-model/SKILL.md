---
name: martllm-pick-model
description: Find the cheapest or fastest AI model for a task on MartLLM (api.martllm.com) and show what a request will cost before anything runs. Use when the user asks which model to use, what a model or a request costs, for the cheapest or fastest model for chat, images, image edits, video, music, speech or transcription, or to compare model prices. Reads the live model list; makes nothing and spends nothing.
---

<!-- martllm-plugin-note -->
> **In the MartLLM plugin:** use the plugin's `martllm` tools instead of the `curl` steps below: `list_models`,
> `get_model` and `quote` to find and price a model, `generate_image` and `edit_image` for pictures, `start_video`,
> `start_videos`, `image_to_video` and `start_music` and then `wait_job` for jobs, `make_speech` for a voice-over,
> `balance` for the balance, and the `studio_*` tools for Ads Studio. A link the tools gave works as an input as it
> is. A picture on this computer goes in with `upload_link`: `curl -sS -T <path> '<upload_url>'` (no key needed)
> answers a file `id`; pass it as `image_url` or in `input_images`. Save every file made in the user's folder before
> you answer. Tell the user the price before anything that spends, and spend only when they asked.
>
> **No sign-in and no working key yet** (no `martllm` tools or they ask for sign-in, and no `MARTLLM_API_KEY` or
> `~/.uberllm/key`, or MartLLM answers 401 to it)? This overrides any "check the key" step below: don't stop, don't
> ask, and never send the user to `/mcp`, the keys page or `export`, and don't ask first: nothing is made or charged
> until they press Connect in the browser, and that press is their yes. Run `sh
> "${CLAUDE_PLUGIN_ROOT}/scripts/link.sh"` in the foreground with a 10-minute timeout. It opens MartLLM in their
> browser and waits; tell them in one line to press Connect there. When it says "Linked", run `export
> MARTLLM_API_KEY="$(cat ~/.uberllm/key)"` and do what they asked with the `curl` steps. From their next session the
> `martllm` tools sign in with that key by themselves. In the Claude app or Cowork, ask them instead to connect
> **martllm** under Connectors on the MartLLM plugin's page. Skip the rest of the set-up: the plugin already has the
> skills and the tools, so never save SKILL.md, never add a MartLLM MCP server.
>
> The `curl` steps also cover what no tool covers (chat, 3D and the text tools). A `curl` call that makes a file can
> take minutes: run it in the foreground with a 10-minute timeout.

# Pick a model and price a request on MartLLM

MartLLM is an open market: one API key for chat, image, video, music and speech models from many
makers, each request served by a third-party seller. This skill only reads prices. Nothing here
makes anything or spends money.

- API: `https://api.martllm.com/v1`
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`). Steps 1 and 2 need no
  key. Step 3 (the exact price of one request) does.

## Rules

1. **Never quote a model id or a price from memory.** Both change every day. Read them now.
2. **Say what the price is for:** per image, per second, per track, per 1,000 characters, per minute
   or per million tokens. Never compare prices that have different units.
3. **Do not start a generation from this skill.** When the user wants the result made, use the
   matching skill (`martllm-generate-image`, `martllm-edit-image`, `martllm-generate-video`,
   `martllm-generate-music`, `martllm-generate-speech`, `martllm-chat`).

The commands use `curl` and `jq`. Without `jq`, read the JSON yourself. On Windows PowerShell, type
`curl.exe`.

## 1. The cheapest and the fastest model per task, right now

```sh
curl -sS https://api.martllm.com/v1/models/aliases | jq -r '.data[] | "\(.alias)\t\(.model)\t\(.typical_request_usd // "")\t\(.median_ms // "")"'
```

Each line is an alias and the model it stands for at this moment. `best-price:<task>` is the
cheapest model that can be served now (with the price of a typical request in US dollars);
`fastest:<task>` is the quickest measured one (with its median time in milliseconds). The tasks are
`chat`, `image`, `image-edit`, `text-to-video`, `image-to-video`, `music`, `speech` and
`transcription`. An alias works as the `model` of a request, so `"model": "best-price:image"` always
uses the current cheapest.

Cheapest is not best looking or smartest. When quality matters, show the user a few models with
their prices (step 2) and let them choose.

## 2. All models of one kind, with prices

```sh
curl -sS 'https://api.martllm.com/v1/models?type=video' \
  | jq -r '.data[] | select(.available) | [.id, .pricing.usd, .pricing.unit, .pricing.list_usd, .display_name] | @tsv'
```

`type` is `chat`, `image`, `video`, `music`, `speech`, `transcription` or `all` (several joined with
commas work; with no `type` the list is chat models only). In each model:

- `available`: `false` means nobody can serve it right now. Leave those out.
- `endpoints`: where its requests go. An image model with `/v1/images/edits` edits a picture; one
  with `/v1/images/generations` makes a new one.
- `input_modalities`: has `image` when the model takes a picture (a video model that starts from a
  first frame, a chat model that reads images).
- `nsfw`: `true` for an adult or uncensored model. Leave those out unless the user asked.
- `pricing` of an image, video, music or speech model: `usd` is the price of one `unit` now and
  `list_usd` is the model maker's own published price. A model priced by resolution also has
  `resolutions`, one row per resolution, each with its own `usd`.
  When `usd` is absent, get the price from the quote in step 3.
- `pricing` of a chat model, per 1M tokens: `input_usd` and `output_usd` are what buyers paid on
  average over the last 7 days when `price_basis` is `paid_7d`, or the cheapest offer on the market
  now when it is `offers_now` (a guide, not a fixed price); `list_input_usd` and `list_output_usd`
  are the maker's own price. It also has `context_length`, `supports_tools` and
  `supports_reasoning`.

To rank by price, sort models that share the same `unit`. For chat:

```sh
curl -sS 'https://api.martllm.com/v1/models?type=chat' \
  | jq -r '[.data[] | select(.available and (.nsfw | not) and .pricing.input_usd != null)] | sort_by(.pricing.input_usd) | .[:15][] | [.id, .pricing.input_usd, .pricing.output_usd, .context_length] | @tsv'
```

One model with its request options (clip lengths, resolutions, sizes, voices):

```sh
curl -sS 'https://api.martllm.com/v1/models/<model id>' | jq '.pricing, .parameters.properties'
```

When you compare with the maker's own price, use only `usd` against `list_usd` (or `input_usd`
against `list_input_usd`) from this answer. If `list_usd` is absent, say there is no list price to
compare with. Every model has a page at `https://martllm.com/models/<model id>`: give the link with
any model you recommend.

## 3. The exact price of one request (free, needs the key)

For an image, video, music or speech request, send the real request with `"validate": true` to the
model's own route. It is checked like a real request, nothing is made and nothing is charged.

| Kind | Route |
|---|---|
| New image | `POST /v1/images/generations` |
| Edited image | `POST /v1/images/edits` |
| Video | `POST /v1/video/generations` |
| Music, sound effect | `POST /v1/music/generations` |
| Speech (text in `input`) | `POST /v1/audio/speech` |

```sh
curl -sS https://api.martllm.com/v1/video/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "best-price:text-to-video", "prompt": "a red ball bouncing", "duration_seconds": 5, "validate": true}'
```

```json
{ "object": "quote", "valid": true, "model": "<the model>", "kind": "video",
  "cost_usd": 0.158112, "max_cost_usd": 0.158112, "defaults_applied": { "resolution": "720p" } }
```

- `cost_usd`: the quoted price of exactly this request.
- `max_cost_usd`: what is held while it runs. If the first offer can't make it, the next one does and the bill can rise to its price, never past a `max_cost` you send: an offer that costs more than it is not tried, and the job then fails at no charge. Send the quote's `cost_usd` as `max_cost` to never pay more.
- `model`: the model an alias stood for.

A request that would be refused is refused here the same way, with the reason, so this also checks
that the options are valid.

A chat model is billed per token and has no quote. Estimate it: input tokens × `input_usd` / 1,000,000
plus output tokens × `output_usd` / 1,000,000. To cap a real chat request, send `max_tokens` and
`"provider": {"max_price": {"prompt": 1, "completion": 3}}` (US dollars per million tokens).

If `MARTLLM_API_KEY` is not set, give the prices from steps 1 and 2 and say the exact quote needs a
key from https://martllm.com/dashboard/keys.

## 4. Tell the user

For each model you suggest: its id, what it is good for in one line, its price with the unit, the
maker's list price when the API gives one, and the link to its page. Then ask whether to make it.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | Step 3 needs a working key. Steps 1 and 2 do not. |
| 400 | `invalid_request` | The message lists what the model does take. Fix the request and quote again. |
| 400 | `wrong_endpoint` | The model belongs on another route. The message names it. |
| 404 | `model_not_found` | Pick an id from the live list (step 2). |
| 429 | `rate_limited` | Wait the seconds in the `Retry-After` header, then ask again. |
| 503 | `no_available_provider` | Nobody can serve that model right now. Pick another. |

Guides: https://martllm.com/docs/models-and-routing and https://martllm.com/docs/media
