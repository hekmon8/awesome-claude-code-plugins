---
name: martllm-generate-3d
description: Generate a 3D model with MartLLM (api.martllm.com) from a text prompt, from a picture or several views of one object, or change a 3D model the user has (new textures, remesh, rig, convert to another file type). Use when the user asks to make, create or generate a 3D model, a mesh, a GLB, OBJ, FBX, STL or USDZ file, a 3D asset for a game, AR or 3D printing, or to turn a picture into 3D. Finds the model on the live list, shows the price before spending, starts the job, waits for it and saves the file locally.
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

# Generate a 3D model with MartLLM

MartLLM is an open market: one API key, 3D models from many makers (Meshy, Tripo, Rodin,
Hunyuan3D, TRELLIS, Seed3D, Hitem3D), each job made by a third-party seller. A 3D model is a
job: start it, wait for it, download it. Each model has one price per 3D model made. A job that
fails, is canceled or expires costs nothing.

- API: `https://api.martllm.com/v1`
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`)

## Rules

1. **Spend only when the user asked for a 3D model.** Listing models, uploading a file and pricing
   a request are free. Starting the job in step 5 is the only call that costs money.
2. **Never write a model id from memory.** Read the live list.
3. **Tell the user the price before step 5**, and send `max_cost` so it cannot cost more.
4. **Start a job once.** Send an `Idempotency-Key` and reuse it when you retry the same request, so
   a retry returns the same job and never a second charge.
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

List the 3D models with their price and what each one does (no key needed):

```sh
curl -sS 'https://api.martllm.com/v1/models?type=3d' \
  | jq -r '.data[] | select(.available) | "\(.id)\t$\(.pricing.usd)/\(.pricing.unit)\t\((.media_options.features // []) | join(","))\t\(.display_name)"'
```

| The user has | Pick a model whose features include |
|---|---|
| Only a description | `text-to-3d` |
| One picture of the object | `image-to-3d` |
| Several pictures of the same object (front, side, back) | `multi-image-to-3d` |
| A 3D file to change (new textures, fewer polygons, a skeleton, another file type) | `3d-tool` (pick by name: retexture, remesh, rig, convert) |

Leave out models with `"nsfw": true` unless the user asked for one. The cheapest model is rarely
the best looking one: when the user cares about quality, show them a few models with prices and let
them choose.

## 2. Read the model's options

```sh
curl -sS 'https://api.martllm.com/v1/models/<model id>' | jq '.parameters.properties, .pricing'
```

`parameters` is a JSON Schema of the request: which input it needs (`prompt`, `image_url`,
`images` or `model_url`) and the model's own settings (polygon count, texture size and the like)
with the values it takes. Send only fields it lists, with values it allows.

Already have code for another media API? Keep its field names: MartLLM reads the usual other names for each
setting (listed per model as `also_accepts` on each property in `GET /v1/models/<id>` `parameters`).

## 3. The input

- **Words:** put them in `prompt`.
- **One picture:** a public `https://` link in `image_url`.
- **Several views of one object:** a list of links in `images`, in the order the schema gives.
- **A 3D file to change:** an `https://` link to a GLB, FBX or OBJ file in `model_url`. A retexture
  model also takes a `prompt` describing the new look.
- **A local file** (a picture or a 3D file): upload it once. The upload is free and kept for 24
  hours. Put the id it prints (`file_…`) where the link would go.

  ```sh
  curl -sS https://api.martllm.com/v1/files \
    -H "Authorization: Bearer $MARTLLM_API_KEY" -F file=@chair.glb | jq -r .id
  ```

## 4. Get the price (free)

Before the first real call, send it with `"validate": true` (free): you get the corrected request and the price.

```sh
BODY='{"model": "<model id>", "prompt": "a red vintage car"}'
# from a picture:     {"model": "<model id>", "image_url": "<link or file id>"}
# change a 3D file:   {"model": "<model id>", "model_url": "<link or file id>", "prompt": "dark walnut wood"}
curl -sS https://api.martllm.com/v1/3d/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d "$(printf '%s' "$BODY" | jq '. + {validate: true}')"
```

The answer is a quote: `model`, `cost_usd` (the quoted price, one per 3D model) and `max_cost_usd`
(what is held while it runs). Nothing was made or charged. Tell the user the model and the price. If
the user has not yet asked you to go ahead at that price, ask.

## 5. Start the job

Same body without `validate`, with `max_cost` set to the quote's `max_cost_usd`.

```sh
TMP=$(mktemp -d)
KEY=$(uuidgen)   # keep it: a retry of this same request must send the same value
curl -sS https://api.martllm.com/v1/3d/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -H "Idempotency-Key: $KEY" -o "$TMP/job.json" -w '%{http_code}\n' \
  -d "$(printf '%s' "$BODY" | jq '. + {max_cost: <max_cost_usd from the quote>}')"
JOB=$(jq -r .id "$TMP/job.json")
```

HTTP 202 answers `{"id": "<job id>", "kind": "3d", "status": "queued", "estimated_cost_usd": …}`.
Tell the user the job id. Any other status: print `jq -r .error.message "$TMP/job.json"` and see
Errors below.

## 6. Wait for it

Ask every 10 seconds.

```sh
END=$(( $(date +%s) + 900 ))
while :; do
  curl -sS -H "Authorization: Bearer $MARTLLM_API_KEY" \
    "https://api.martllm.com/v1/3d/generations/$JOB" -o "$TMP/job.json"
  S=$(jq -r .status "$TMP/job.json")
  case $S in succeeded|failed|canceled|expired) break ;; esac
  [ "$(date +%s)" -ge "$END" ] && break
  sleep 10
done
echo "$S"
```

The only statuses are `queued`, `running`, `succeeded`, `failed`, `canceled` and `expired`.

- `succeeded`: go to step 7.
- `failed`: show `jq -r .error.message "$TMP/job.json"`. It cost nothing.
- `canceled` or `expired`: it cost nothing. Tell the user.
- still `queued` or `running` after 15 minutes: give the user the job id and ask whether to keep
  waiting or stop it:
  `curl -sS -X DELETE -H "Authorization: Bearer $MARTLLM_API_KEY" "https://api.martllm.com/v1/3d/generations/$JOB"`.
  Stopping is a request: a model the seller had already made ends `succeeded` and is billed.

Never start a second job because the first is slow.

## 7. Save the file

The link needs the same key. The file is kept about 3 hours after the job ends. Name it by its
`content_type`:

| `content_type` | Extension |
|---|---|
| `model/gltf-binary` | `.glb` |
| `model/gltf+json` | `.gltf` |
| `model/obj` | `.obj` |
| `model/stl` | `.stl` |
| `model/vnd.usdz+zip` | `.usdz` |
| `application/zip` | `.zip` |
| `model/x-fbx` | `.fbx` |
| `model/3mf` | `.3mf` (a 3D print file) |
| `application/x-ply` | `.ply` |

```sh
jq -r '.results[] | "\(.artifact_index)\t\(.content_type)\t\(.url)"' "$TMP/job.json"
curl -sS -L -H "Authorization: Bearer $MARTLLM_API_KEY" -o model.glb "<url of result 0>"
```

A job can make more than one file: save every entry of `results`. Do not overwrite a file that
already exists: pick a new name.

## 8. Tell the user

- where the file is and its type,
- which model made it (`model` on the job),
- what it cost: `usage.cost_usd` on the job. If it is `null` with `"cost_pending": true`, ask the job
  again after 30 seconds; until then give `estimated_cost_usd`,
- the job id. It is listed at https://martllm.com/dashboard/logs.

Then delete `$TMP`.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | The key is wrong or revoked. Ask the user for a new one (step 0). |
| 402 | `insufficient_credits` | The balance cannot cover the job. The message says how much it needs. The user adds credit at https://martllm.com/dashboard/account#add-credit. |
| 400 | `invalid_request` | The message says what is wrong (a missing input, a setting the model does not take). Fix it from step 2. |
| 400 | `max_cost_too_low` | It can cost more than `max_cost`. Nothing was charged. Quote again and tell the user. |
| 400 | `wrong_endpoint` | That model is not a 3D model. The message names the right route. |
| 404 | `model_not_found` | Pick an id from the live list (step 1). |
| 404 | `artifact_expired` | The file is no longer kept. The model has to be made again, at the user's say. |
| 409 | `idempotency_key_reused` | That `Idempotency-Key` was used for a different request. Use a new one for a new request. |
| 429 | `rate_limited` | Wait the seconds in the `Retry-After` header, then send it again. |
| 503 | `no_available_provider` | Nobody can make it right now. Try again in a minute or pick another model. |

Full guide: https://martllm.com/docs/3d
