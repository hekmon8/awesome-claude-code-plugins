---
name: martllm-generate-music
description: Generate music, a song, a jingle, background audio or a sound effect from a text prompt with MartLLM (api.martllm.com). Use when the user asks to make, compose or generate music, a track, a soundtrack, a beat, ambience or a sound effect. Finds the model on the live list, shows the price before spending, starts the job, waits for it and saves the audio file locally.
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

# Generate music or a sound effect with MartLLM

MartLLM is an open market: one API key, music and sound models from many makers, each job made by a
third-party seller. A track is a job: start it, wait for it, download it. A job that fails, is
canceled or expires costs nothing.

- API: `https://api.martllm.com/v1`
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`)

For a voice reading a text, use the `martllm-generate-speech` skill instead.

## Rules

1. **Spend only when the user asked for the audio.** Listing models and pricing a request are free.
   Starting the job in step 4 is the only call that costs money.
2. **Never write a model id from memory.** Read the live list.
3. **Tell the user the price before step 4**, and send `max_cost` so it cannot cost more.
4. **Start a job once.** Send an `Idempotency-Key` and reuse it when you retry the same request.
5. **Never print the key**, and never write it into a file in the project.
6. **When the API refuses, show its own `error.message`.**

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

Music models and sound-effect models are all listed under `type=music` (no key needed):

```sh
curl -sS 'https://api.martllm.com/v1/models?type=music' \
  | jq -r '.data[] | select(.available) | "\(.id)\t$\(.pricing.usd)/\(.pricing.unit)\t\(.display_name)"'
```

Pick the one whose name fits the job (music or sound effects). Prices are per
`second` of audio or per `job` (one track), as the `unit` says. `"model": "best-price:music"` picks
the cheapest of them all, which may be a sound-effect model: for a song, choose a music model by name.

## 2. Read the model's options

```sh
curl -sS 'https://api.martllm.com/v1/models/<model id>' | jq '.parameters.properties, .pricing'
```

Send only fields the schema lists. Most take just `prompt`.

Already have code for another media API? Keep its field names: MartLLM reads the usual other names for each
setting (listed per model as `also_accepts` on each property in `GET /v1/models/<id>` `parameters`).

## 3. Get the price (free)

Before the first real call, send it with `"validate": true` (free): you get the corrected request and the price.

```sh
BODY='{"model": "<model id>", "prompt": "calm piano with soft rain, 80 bpm"}'
curl -sS https://api.martllm.com/v1/music/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d "$(printf '%s' "$BODY" | jq '. + {validate: true}')"
```

The answer is a quote: `model`, `cost_usd` (the quoted price), `max_cost_usd` (what is held; if the first offer can't make it the next one does and the bill can rise to its price, never past a `max_cost` you send: an offer that costs more than it is not tried, and the job then fails at no charge. Send the quote's `cost_usd` as `max_cost` to never pay more)
and, for a model priced per second, `duration_seconds`. Nothing was made or charged. Tell the user.
If the user has not yet asked you to go ahead at that price, ask.

## 4. Start the job

```sh
TMP=$(mktemp -d)
KEY=$(uuidgen)   # keep it: a retry of this same request must send the same value
curl -sS https://api.martllm.com/v1/music/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -H "Idempotency-Key: $KEY" -o "$TMP/job.json" -w '%{http_code}\n' \
  -d "$(printf '%s' "$BODY" | jq '. + {max_cost: <max_cost_usd from the quote>}')"
JOB=$(jq -r .id "$TMP/job.json")
```

HTTP 202 answers `{"id": "<job id>", "status": "queued", …}`. Any other status: print
`jq -r .error.message "$TMP/job.json"` and see Errors below.

## 5. Wait for it

```sh
END=$(( $(date +%s) + 600 ))
while :; do
  curl -sS -H "Authorization: Bearer $MARTLLM_API_KEY" \
    "https://api.martllm.com/v1/music/generations/$JOB" -o "$TMP/job.json"
  S=$(jq -r .status "$TMP/job.json")
  case $S in succeeded|failed|canceled|expired) break ;; esac
  [ "$(date +%s)" -ge "$END" ] && break
  sleep 5
done
echo "$S"
```

- `succeeded`: go to step 6.
- `failed`: show `jq -r .error.message "$TMP/job.json"`. It cost nothing.
- `canceled` or `expired`: it cost nothing. Tell the user.
- still running after 10 minutes: give the user the job id and ask whether to keep waiting or stop it
  (`curl -sS -X DELETE …/v1/music/generations/$JOB` with the same key). Never start a second job
  because the first is slow.

## 6. Save the file

The link needs the same key. The file is kept about 3 hours after the job ends. `-OJ` saves it under
the file name the API sends, in the current folder.

```sh
curl -sS -L -OJ -H "Authorization: Bearer $MARTLLM_API_KEY" "$(jq -r '.results[0].url' "$TMP/job.json")"
```

A job can make more than one file: save every entry of `results`.

## 7. Tell the user

- where the file is,
- which model made it,
- what it cost: `usage.cost_usd` on the job. If it is `null` with `"cost_pending": true`, ask the job
  again after 30 seconds; until then give `estimated_cost_usd`,
- the job id. It is listed at https://martllm.com/dashboard/logs.

Then delete `$TMP`.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | The key is wrong or revoked. Ask the user for a new one (step 0). |
| 402 | `insufficient_credits` | Ask the user to add credit at https://martllm.com/dashboard/account#add-credit. |
| 400 | `invalid_request` | The message says what is wrong. Fix it from step 2. |
| 400 | `max_cost_too_low` | It can cost more than `max_cost`. Nothing was charged. Quote again and tell the user. |
| 400 | `wrong_endpoint` | That model is not a music model. The message names the right route. |
| 404 | `model_not_found` | Pick an id from the live list (step 1). |
| 409 | `idempotency_key_reused` | That `Idempotency-Key` was used for a different request. Use a new one. |
| 429 | `rate_limited` | Wait the seconds in the `Retry-After` header, then send it again. |
| 503 | `no_available_provider` | Nobody can make it right now. Try again in a minute or pick another model. |

Full guide: https://martllm.com/docs/media
