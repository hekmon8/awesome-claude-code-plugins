---
name: martllm-generate-speech
description: Turn text into spoken audio (text to speech, a voice-over, narration) with MartLLM (api.martllm.com). Use when the user asks to read a text aloud, make a voice-over or narration, or generate speech or a voice from text. Finds the model and its voices on the live list, shows the price before spending, then saves the audio file locally.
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

# Generate speech with MartLLM

MartLLM is an open market: one API key, text-to-speech models from many makers, each request made by
a third-party seller. Text goes in, an audio file comes back in the same answer. A failed request
costs nothing.

- API: `https://api.martllm.com/v1`
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`)

For music or sound effects, use the `martllm-generate-music` skill instead.

## Rules

1. **Spend only when the user asked for the audio.** Listing models and pricing a request are free.
   The real request in step 4 is the only call that costs money.
2. **Never write a model id or a voice name from memory.** Read the live list and the model's schema.
3. **Tell the user the price before step 4**, and send `max_cost` so it cannot cost more.
4. **Never print the key**, and never write it into a file in the project.
5. **When the API refuses, show its own `error.message`.**

The commands use `curl` and `jq`. Without `jq`, read the JSON yourself. On Windows PowerShell, type
`curl.exe`.

## 0. Get the key

```sh
[ -n "$MARTLLM_API_KEY" ] && echo "key is set" || { [ -s ~/.uberllm/key ] && echo "key saved" || echo "no key"; }
```

- `key is set`: use `$MARTLLM_API_KEY`.
- `key saved` (MartLLM was set up on this computer before): `export MARTLLM_API_KEY="$(cat ~/.uberllm/key)"`.
  Never print the key.
- `no key`: link one now; the user only presses Connect in the browser. Follow section 1 of
  https://martllm.com/SKILL.md: start the link, give the user the page to open, wait in the foreground,
  then save the key to `~/.uberllm/key` (`chmod 600`) so every tool on this computer can use it. Never
  ask the user to create, copy or paste a key.

If a request answers HTTP 402, ask the user to add credit at https://martllm.com/dashboard/account#add-credit.

## 1. Pick the model

- **The user named none:** use `"model": "best-price:speech"`, the cheapest speech model that can be
  made right now (`fastest:speech` is the quickest). The quote in step 3 names it.
- **The user named a model, a maker or a voice:** find the exact id (no key needed):

  ```sh
  curl -sS 'https://api.martllm.com/v1/models?type=speech' \
    | jq -r '.data[] | select(.available) | "\(.id)\t\(.pricing.usd // "-") USD per \(.pricing.unit)\t\(.display_name)"'
  ```

Prices are per started 1,000 characters of the text. A model that shows `-` here still takes requests: the
quote in step 3 gives its price.

## 2. Read the model's voices and options

```sh
curl -sS 'https://api.martllm.com/v1/models/<model id>' | jq '.parameters.properties'
```

`voice.enum` lists the voices that model has. You can also send `response_format` (for example
`mp3` or `wav`) and `speed` (1 is normal) when the schema lists them. With `best-price:speech` or
`fastest:speech` you do not know the model in advance: leave `voice` out and the model's first voice
is used, or run the quote first, then read that model's voices and name it.

Already have code for another media API? Keep its field names: MartLLM reads the usual other names for each
setting (listed per model as `also_accepts` on each property in `GET /v1/models/<id>` `parameters`).

## 3. Get the price (free)

Before the first real call, send it with `"validate": true` (free): you get the corrected request and the price.

The text goes in `input`. Put the request in a file so quotes and line breaks in the text survive.

```sh
TMP=$(mktemp -d)
jq -n --arg text "Hello from MartLLM." '{model: "best-price:speech", input: $text}' > "$TMP/body.json"
jq '. + {validate: true}' "$TMP/body.json" | curl -sS https://api.martllm.com/v1/audio/speech \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" -d @-
```

```json
{ "object": "quote", "valid": true, "model": "<the model>", "kind": "speech",
  "cost_usd": 0.003136, "max_cost_usd": 0.004312, "unit": "1K characters", "units": 1 }
```

Nothing was made or charged. Tell the user the model, `cost_usd` (the quoted price) and
`max_cost_usd` (what is held; if the first offer can't make it the next one does and the bill can rise to its price, never past a `max_cost` you send: an offer that costs more than it is not tried, and the job then fails at no charge. Send the quote's `cost_usd` as `max_cost` to never pay more). If the user has not yet asked you to go ahead at that
price, ask.

## 4. Make it

Same body without `validate`, with `model` set to the one the quote named and `max_cost` set to the
quote's `max_cost_usd`. The answer is the audio file itself, so check the status before you trust
the file.

```sh
jq '. + {model: "<model from the quote>", max_cost: <max_cost_usd from the quote>}' "$TMP/body.json" \
  | curl -sS https://api.martllm.com/v1/audio/speech \
      -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" -d @- \
      -D "$TMP/headers" -o "$TMP/speech.out" -w '%{http_code} %{content_type}\n'
```

- **HTTP 200:** `$TMP/speech.out` is the audio. Move it into the project under a name that does not
  exist yet, with the extension that fits the content type printed (`audio/mpeg` is `.mp3`,
  `audio/wav` is `.wav`).
- **Any other status:** `$TMP/speech.out` holds the error, not audio. Print
  `jq -r .error.message "$TMP/speech.out"` and see Errors below. Do not save it as an audio file.

## 5. Tell the user

- where the file is,
- which model and voice made it,
- what it cost: the `X-UberLLM-Cost-USD` header in `$TMP/headers` (the audio answer has no JSON, so
  the header is the only place),
- the request id, from the `X-Request-Id` header (listed at https://martllm.com/dashboard/logs).

Then delete `$TMP`.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | The key is wrong or revoked. Ask the user for a new one (step 0). |
| 402 | `insufficient_credits` | Ask the user to add credit at https://martllm.com/dashboard/account#add-credit. |
| 400 | `invalid_request` | The message says what is wrong (often a voice the model does not have). Fix it from step 2. |
| 400 | `max_cost_too_low` | It can cost more than `max_cost`. Nothing was charged. Quote again and tell the user. |
| 400 | `wrong_endpoint` | That model does not make speech. The message names the right route. |
| 404 | `model_not_found` | Pick an id from the live list (step 1). |
| 429 | `rate_limited` | Wait the seconds in the `Retry-After` header, then send it again. |
| 503 | `no_available_provider` | Nobody can make it right now. Try again in a minute or pick another model. |

A request that failed was not charged, so it is safe to send again.

To turn a recording into text instead (transcription), see https://martllm.com/docs/media.
