---
name: martllm-generate-image
description: Generate an image from a text prompt with MartLLM (api.martllm.com), one API key for image models from many makers. Use when the user asks to make, create, draw or generate an image, picture, illustration, logo, icon, mockup, banner or photo. Finds the model on the live list, shows the price before spending, then saves the file locally.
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

# Generate an image with MartLLM

MartLLM is an open market: one API key, image models from many makers, each request made by a
third-party seller. A failed request costs nothing.

- API: `https://api.martllm.com/v1`
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`)

## Rules

1. **Spend only when the user asked for an image.** Listing models and pricing a request are free.
   The real request in step 4 is the only call that costs money.
2. **Never write a model id from memory.** Models are added and removed every day. Read the live list.
3. **Tell the user the price before step 4**, and send `max_cost` so it cannot cost more.
4. **Never print the key**, and never write it into a file in the project.
5. **When the API refuses, show its own `error.message`.** Do not guess the reason.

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

- **The user named a model:** find its exact id on the live list (no key needed):

  ```sh
  curl -sS 'https://api.martllm.com/v1/models?type=image' \
    | jq -r '.data[] | select(.available and (.endpoints | index("/v1/images/generations"))) | "\(.id)\t$\(.pricing.usd)/\(.pricing.unit)\t\(.display_name)"'
  ```

- **The user named none:** use `"model": "best-price:image"`. MartLLM picks the cheapest image model
  that can be made right now (`fastest:image` picks the quickest). The quote in step 3 names the model
  it picked.

Leave out models with `"nsfw": true` unless the user asked for one. A model whose `endpoints` has
only `/v1/images/edits` changes an existing picture: use the `martllm-edit-image` skill for that.

## 2. Read the model's options

```sh
curl -sS 'https://api.martllm.com/v1/models/<model id>' | jq '.parameters.properties, .pricing'
```

`parameters` is a JSON Schema of the request. Send only fields it lists (for example `size`,
`aspect_ratio`, `resolution`, `n`) with values it allows. `n` is 1 to 10. Skip this step for
`best-price:image` when the user gave only a prompt.

Already have code for another media API? Keep its field names: MartLLM reads the usual other names for each
setting (listed per model as `also_accepts` on each property in `GET /v1/models/<id>` `parameters`).

## 3. Get the price (free)

Before the first real call, send it with `"validate": true` (free): you get the corrected request and the price.

Send the request with `"validate": true`. Nothing is made and nothing is charged.

```sh
BODY='{"model": "best-price:image", "prompt": "a red apple on a white table", "n": 1}'
curl -sS https://api.martllm.com/v1/images/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d "$(printf '%s' "$BODY" | jq '. + {validate: true}')"
```

```json
{ "object": "quote", "valid": true, "model": "<the model>", "kind": "image",
  "cost_usd": 0.0032, "max_cost_usd": 0.0032, "unit": "image", "units": 1 }
```

Tell the user: the model, `cost_usd` (the quoted price) and `max_cost_usd` (what is held; if the first offer can't make it the next one does and the bill can rise to its price, never past a `max_cost` you send: an offer that costs more than it is not tried, and the job then fails at no charge. Send the quote's `cost_usd` as `max_cost` to never pay more).
If the user has not yet asked you to go ahead at that price, ask.

## 4. Make it

Send the same body without `validate`. Set `model` to the one the quote named and `max_cost` to the
quote's `max_cost_usd`, so the request is refused, at no charge, if it could cost more.

```sh
TMP=$(mktemp -d)
curl -sS https://api.martllm.com/v1/images/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -D "$TMP/headers" -o "$TMP/answer.json" -w '%{http_code}\n' \
  -d "$(printf '%s' "$BODY" | jq '. + {model: "<model from the quote>", max_cost: 0.0032}')"
```

HTTP 200:

```json
{ "created": 1792429247, "data": [{ "url": "https://api.martllm.com/v1/media/artifacts/<id>/0" }],
  "usage": { "cost_usd": 0.0032, "max_cost_usd": 0.0032 } }
```

Any other status: print `jq -r .error.message "$TMP/answer.json"` and see Errors below.

## 5. Save the file

The link needs the same key. Download it now: a `/v1/media/artifacts/` link is kept about 15 minutes,
a `/v1/files/` link 24 hours.

```sh
curl -sS -L -H "Authorization: Bearer $MARTLLM_API_KEY" -o image.png -w '%{content_type}\n' \
  "$(jq -r '.data[0].url' "$TMP/answer.json")"
```

If the content type printed is `image/jpeg` or `image/webp`, rename the file to `.jpg` or `.webp`.
With `n` above 1, save every entry of `data`. Do not overwrite a file that already exists: pick a new
name.

## 6. Tell the user

- where the file is,
- which model made it,
- what it cost: `usage.cost_usd` in the answer (also the `X-UberLLM-Cost-USD` response header),
- the request id, from the `X-Request-Id` header in `$TMP/headers`. The request is listed with it at
  https://martllm.com/dashboard/logs.

Then delete `$TMP`.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | The key is wrong or revoked. Ask the user for a new one (step 0). |
| 402 | `insufficient_credits` | Ask the user to add credit at https://martllm.com/dashboard/account#add-credit. |
| 402 | `key_spend_cap_exceeded` | This key reached its spending limit. The user raises it at https://martllm.com/dashboard/keys. |
| 400 | `max_cost_too_low` | It can cost more than `max_cost`. Nothing was charged. Quote again and tell the user the new price. |
| 400 | `invalid_request` | The message says what is wrong (often an option the model does not take). Fix it from step 2. |
| 400 | `wrong_endpoint` | That model is not an image generation model. The message names the right route. |
| 404 | `model_not_found` | Pick an id from the live list (step 1). |
| 429 | `rate_limited` | Wait the seconds in the `Retry-After` header, then send it again. |
| 503 | `no_available_provider` | Nobody can make it right now. Try again in a minute or pick another model. |

A request that failed was not charged, so it is safe to send again.

Full guide: https://martllm.com/docs/media
