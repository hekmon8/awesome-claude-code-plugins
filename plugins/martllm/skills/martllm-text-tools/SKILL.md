---
name: martllm-text-tools
description: Read a picture, a video, a recording, a 3D model or text with MartLLM (api.martllm.com) and get text back - caption a picture or video, read a document picture (OCR), answer a question about a picture or video, pull the burned-in subtitles out of a video as SRT, burn word-by-word captions into a video, find boxes, points or masks of an object, check text, a picture or a video for unsafe content (moderation), describe, name or transcribe a song, time each word of a transcript, check whether a 3D model is ready to print, write or continue song lyrics, turn a short idea into a detailed image or video prompt, or write a story. Also trains a LoRA on the user's own pictures and uses it on picture and video models. Use when the user asks for any of these with MartLLM. Finds the model on the live list, shows the price before spending, and returns the answer.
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

# Text tools with MartLLM

MartLLM is an open market: one API key, models from many makers (Molmo 2, Moondream 3,
PaddleOCR-VL, MiniCPM-V, SAM 3, MiniMax, Mureka, HeartMuLa, ElevenLabs, Meshy and MartLLM's own
tools), each answer made by a third-party seller. A text tool reads a picture, a video, a recording, a
3D model or text and writes text back. Most answers come back in the same call; a slow one is a job
you check on. One price per answer, per second of the video read, or (a LoRA trainer) per training
step. A request that fails costs nothing.

- API: `https://api.martllm.com/v1`
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`)

## Rules

1. **Spend only when the user asked for it.** Listing models, uploading a file and pricing a
   request are free. Sending the request in step 5 is the only call that costs money.
2. **Never write a model id from memory.** Read the live list.
3. **Tell the user the price before step 5**, and send `max_cost` so it cannot cost more.
4. **Send a request once.** Send an `Idempotency-Key` and reuse it when you retry the same request,
   so a retry returns the same answer and never a second charge.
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

List the text tools with their price and what each reads (no key needed):

```sh
curl -sS 'https://api.martllm.com/v1/models?type=answer' \
  | jq -r '.data[] | select(.available) | "\(.id)\t$\(.pricing.usd)/\(.pricing.unit)\t\((.media_options.features // []) | join(","))\t\(.display_name)"'
```

Pick by name and features: a captioner, `ocr`/`paddleocr` for documents, `qa` or `query` for a
question, `detect` / `point` / `sam3` to locate things, `moderator` for safety checks,
`subtitle-ocr` for a video's subtitles, `video-captioner` to burn captions in, `lyrics`,
`describe-song` / `recognize-song` / `transcribe-lyrics` for a song, `forced-alignment` for word
timestamps, `print-analyze` for a 3D print check, `lora-trainer` / `-trainer` to train a LoRA,
`prompt-optimizer`, `story-generator`.

| features | It reads |
|---|---|
| `reads-picture` | pictures (`min_images` = how many it needs, 0 = optional; `max_images` = how many it takes) |
| `reads-video` | a video in `video_url` |
| `needs-prompt` | words in `prompt` (`media_options.prompt_hint` says what for) |
| `takes-prompt` | optional words in `prompt` |
| `prompt-or-picture` | words or a picture, either one |
| `reads-audio` | a recording in `audio_url` |
| `reads-3d-model` | a 3D model in `model_url` |
| `trains-lora` | a `.zip` of training pictures or videos in `training_data`; `media_options.lora_for` = the models the LoRA is for |

A model with `pricing.unit` `second` bills each second of the video it reads (its page says the
shortest length billed and the longest video it takes). A model with `pricing.unit` `step` (a LoRA
trainer) bills each training step: the price is `pricing.usd` times `steps`.

## 2. Read the model's options

```sh
curl -sS 'https://api.martllm.com/v1/models/<model id>' | jq '.parameters.properties, .parameters.required, .pricing'
```

`parameters` is a JSON Schema of the request: which input it needs (`prompt`, `image_url`, `images`,
`video_url`, `audio_url`, `model_url` or `training_data`) and the model's own settings (detail level, output format, genre ...) with the
values each takes. Send every field in `required`, and only fields it lists.

Already have code for another media API? Keep its field names: MartLLM reads the usual other names for each
setting (listed per model as `also_accepts` on each property in `GET /v1/models/<id>` `parameters`).

## 3. The input

- **Words:** put them in `prompt`.
- **A picture:** a public `https://` link in `image_url` (`images`, a list, where the schema has it).
- **A video:** a public `https://` link in `video_url` (MP4 or MOV, up to 50 MB).
- **A recording:** a public `https://` link in `audio_url` (MP3, WAV, M4A, AAC or OGG, up to 50 MB;
  some models take fewer formats and say so). For word timestamps, the transcript goes in `prompt`.
- **A 3D model:** a public `https://` link in `model_url` (GLB, GLTF, FBX, OBJ or STL).
- **Training pictures:** a `.zip` (videos for a video trainer), each picture with an optional
  same-name `.txt` caption, in `training_data`.
- **A local file:** upload it once (pictures up to 10 MB; videos, recordings, 3D models and `.zip`
  files up to 50 MB). The upload is free and kept for 24 hours. Put the id it prints
  (`file_…`) where the link would go.

  ```sh
  curl -sS https://api.martllm.com/v1/files \
    -H "Authorization: Bearer $MARTLLM_API_KEY" -F file=@receipt.jpg | jq -r .id
  ```

## 4. Get the price (free)

Before the first real call, send it with `"validate": true` (free): you get the corrected request and the price.

```sh
BODY='{"model": "<model id>", "image_url": "<link or file id>", "prompt": "What is the total?"}'
curl -sS https://api.martllm.com/v1/answers \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d "$(printf '%s' "$BODY" | jq '. + {validate: true}')"
```

The reply is a quote: `model`, `cost_usd` and `max_cost_usd`. Nothing was read or charged. For a
video reader the video is measured, and the price is for its length. Tell the user the model and the
price. If the user has not yet asked you to go ahead at that price, ask.

## 5. Send it

Same body without `validate`, with `max_cost` set to the quote's `max_cost_usd`.

```sh
TMP=$(mktemp -d)
KEY=$(uuidgen)   # keep it: a retry of this same request must send the same value
curl -sS https://api.martllm.com/v1/answers \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -H "Idempotency-Key: $KEY" -o "$TMP/job.json" -w '%{http_code}\n' \
  -d "$(printf '%s' "$BODY" | jq '. + {max_cost: <max_cost_usd from the quote>}')"
jq -r '.status, .answer // empty' "$TMP/job.json"
```

- HTTP 200 with `"status": "succeeded"`: the text is in `answer`. Go to step 7.
- HTTP 202 (`queued` or `running`): it takes longer (a long video). Go to step 6.
- Any other status: print `jq -r .error.message "$TMP/job.json"` and see Errors below.

## 6. Wait for a slow one

```sh
JOB=$(jq -r .id "$TMP/job.json")
END=$(( $(date +%s) + 600 ))
while :; do
  curl -sS -H "Authorization: Bearer $MARTLLM_API_KEY" \
    "https://api.martllm.com/v1/answers/$JOB" -o "$TMP/job.json"
  S=$(jq -r .status "$TMP/job.json")
  case $S in succeeded|failed|canceled|expired) break ;; esac
  [ "$(date +%s)" -ge "$END" ] && break
  sleep 5
done
echo "$S"
```

- `succeeded`: step 7.
- `failed`: show `jq -r .error.message "$TMP/job.json"`. It cost nothing.
- `canceled` or `expired`: it cost nothing. Tell the user.
- still running after 10 minutes: give the user the job id and ask whether to keep waiting or stop
  it: `curl -sS -X DELETE -H "Authorization: Bearer $MARTLLM_API_KEY" "https://api.martllm.com/v1/answers/$JOB"`.

Never send a second request because the first is slow.

## 6b. A LoRA trainer

A trainer always answers 202: training takes minutes. Wait as in step 6, but ask every 30 seconds and
allow up to an hour before you ask the user. `answer` is empty; the LoRA is a `.safetensors` file in
`results[0]`:

```sh
curl -sS -L -H "Authorization: Bearer $MARTLLM_API_KEY" -o lora.safetensors \
  "https://api.martllm.com/v1/media/artifacts/$JOB/0"
```

It is kept 90 days (about 3 hours when the key saves no requests, so download it). To use it, read
the trainer's `media_options.lora_for`, pick one of those models, and send a picture or video request
with the trainer's trigger word in the prompt and the LoRA in `loras` (price it with `validate` first,
as in step 4):

```sh
BODY='{"model": "<a model from lora_for>", "prompt": "a photo of TOK on a beach",
       "loras": [{"path": "https://api.martllm.com/v1/media/artifacts/<job id>/0", "scale": 1}]}'
curl -sS https://api.martllm.com/v1/images/generations \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d "$(printf '%s' "$BODY" | jq '. + {validate: true}')"
```

`loras` takes up to 3 entries (`scale` 0 to 4, default 1): the artifact link of a training job, an
`https://` link to a `.safetensors` file, or a `file_…` id from `/v1/files`. Only models whose schema
lists `loras` take it; others refuse it before any charge. Videos go to `/v1/video/generations`.

## 7. Give the user the answer

`answer` is all the text. `results` lists each part: text with its `text`; a structured answer
(boxes, points, a moderation verdict, OCR as JSON) has `content_type` `application/json`; a file
(SAM 3 with `apply_mask` draws the mask on the picture, the video captioner's captioned video) only
has a `url`, which needs the same key and is kept about 3 hours:

```sh
jq -r '.answer' "$TMP/job.json"
jq -r '.results[] | select(.text == null) | .url' "$TMP/job.json"   # files, if any
```

Save long text (an SRT, OCR markdown) to a file when the user wants it; do not overwrite a file that
already exists. Then tell the user which model answered (`model`), what it cost (`usage.cost_usd`;
if `null` with `"cost_pending": true`, ask the job again after 30 seconds), and delete `$TMP`.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | The key is wrong or revoked. Ask the user for a new one (step 0). |
| 402 | `insufficient_credits` | The balance cannot cover it. The user adds credit at https://martllm.com/dashboard/account#add-credit. |
| 400 | `invalid_request` | The message says what is wrong (no prompt where one is needed, a setting the model does not take, a required setting left out, no recording, 3D model or `.zip` where one is needed, a recording format the model does not take). Fix it from step 2. |
| 400 | `image_required` | The model reads a picture: send one in `image_url`. |
| 400 | `video_required`, `video_too_long`, `invalid_video` | Send a video, a shorter one, or a plain MP4. |
| 400 | `max_cost_too_low` | It can cost more than `max_cost`. Nothing was charged. Quote again and tell the user. |
| 400 | `wrong_endpoint` | That model is not a text tool. The message names the right route. |
| 404 | `model_not_found` | Pick an id from the live list (step 1). |
| 409 | `idempotency_key_reused` | That `Idempotency-Key` was used for a different request. Use a new one for a new request. |
| 429 | `rate_limited` | Wait the seconds in the `Retry-After` header, then send it again. |
| 503 | `no_available_provider` | Nobody can answer right now. Try again in a minute or pick another model. |

Full guide: https://martllm.com/docs/answers
