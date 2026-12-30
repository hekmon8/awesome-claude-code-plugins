---
name: martllm-ads-studio
description: Make finished video ads (or ad pictures) for a product with MartLLM Ads Studio (api.martllm.com). Use when the user asks for an ad, a video ad, a UGC ad, a micro drama or story ad, a drama ad from their own script, a singing ad, ads in their brand, ad variations, ads on a schedule ("every Monday make 3 new ads"), an AI avatar for ads, to remake an ad that works with their product (from a file or an AdLibrarySpy link, the same script too), to fix a moment of a finished ad by the second, to save an ad as their own style, a batch of up to 20 ads, long educational ad scripts, or test-and-scale rules for ads on Facebook. Sets up the brand from the website, adds the product from its link, shows the price before spending, makes the ads, waits for them and saves the MP4s.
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

# Make ads with MartLLM Ads Studio

Ads Studio turns the user's product into finished ads: story, shots, voices, music, captions
and an end card with the product. It can start from a sentence (the studio agent plans it),
from one of the ad styles, from the user's own script (drama ads) or from a song (singing
ads), in the user's brand. Static styles give a set of ad pictures instead. Every picture,
clip and voice inside an ad is billed like the same API call. An ad that is not made costs
nothing.

- API: `https://api.martllm.com/v1`
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`)
- Dashboard (the same thing, by clicking): https://martllm.com/dashboard/studio
- In a chat app with MCP (Claude, Cursor...): the same things are the `studio_*` tools at
  `https://api.martllm.com/mcp` (with the key) or `https://api.martllm.com/mcp/connect` (sign in):
  `studio_fix_ad`, `studio_add_reference_link` + `studio_remake_ad`, `studio_save_style` /
  `studio_list_styles`, `studio_start_batch` / `studio_get_batch`, `studio_write_scripts`, and
  `studio_get_rules` / `studio_set_rules` / `studio_list_rule_items` / `studio_approve_rule_item` /
  `studio_dismiss_rule_item` for the sections J to M below. Every tool that costs credit takes
  `dry_run`: send it first and tell the user the price.

## What the user can ask for

| The user says | Do |
|---|---|
| "Make 4 ads for my serum in our brand" | Brand (A), product (step 2), then the studio agent (B) or steps 1 to 7 with `variants: 4` and `brand_id` |
| "Make a micro-drama ad for https://shop.com/products/mug" | Steps 0 to 7 |
| "Turn this script into a 60 s drama" | Drama ad (C) |
| "Make a singing ad for my candle" | Singing ad (D) |
| "Every Monday make 3 new ads" | Scheduled ads (E) |
| "Make an avatar: a woman in her 30s with red hair" | AI avatar (F) |
| "Make 3 new versions of this ad" (a video file) | Ad Multiplier (end of this file) |
| "Show me what you made" | `GET /v1/studio/media` or `GET /v1/studio/runs` (G) |
| "Make this ad square too", "Put it in Spanish", "New hooks for it" | Skills (H) |
| "Make 15 ads in these styles", "one ad per script" | Batch (I) |
| "Remake this ad: https://adlibraryspy.com/ad/…", "same script, my product" | Ad Multiplier from a link, with a brief (end of this file) |
| "Second 28, the brand name is off" | Fix a moment (J) |
| "Save this ad as my style", "make more like my winner" | My styles (K) |
| "Write 3 scripts of 90 seconds for my serum" | Script writer (L) |
| "Stop ads under 2x at $150", "20 new hooks on winners" | Test rules (M) |

## Two ways to use this skill

- **Creators:** the user says one sentence, like "make a micro-drama ad for
  https://shop.com/products/mug". Do the steps for them, ask them to OK the price once,
  and hand them the finished videos.
- **Developers:** the user wants code that makes ads. Use the same calls (guide:
  https://martllm.com/docs/ads-studio, with JavaScript and Python) in their language.

## Rules

1. **Spend only when the user asked for an ad.** Listing styles, adding a product and
   pricing are free. Making ads (step 5, C, D), saving a schedule (E), an avatar (F), the
   studio agent's replies (B, a short text call each) and reading a brand from a website (A,
   one short text call) cost money.
2. **Tell the user the price before step 5** (`per_ad_usd` and `max_cost_usd` from step 4)
   and how many ads. If they have not already OK'd that price, ask.
3. **Make it once.** Don't send step 5 again because the ad is slow: a video ad takes about
   5 to 10 minutes (a long drama longer). Follow it with step 6.
4. **Never invent claims, prices, reviews or offers** in `changes`. Use only what the user
   said or what is on their product page.
5. **Never print the key** or write it into a file in the project.
6. **When the API refuses, show its own `error.message`.**

The commands use `curl` and `jq`. On Windows PowerShell, type `curl.exe`.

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

## 1. Pick a template

```sh
curl -sS https://api.martllm.com/v1/studio/templates -H "Authorization: Bearer $MARTLLM_API_KEY" \
  | jq -r '.data[] | "\(.id)\t\(.category)\t\(.title)\t\(.seconds)s \(.aspect)\t~$\(.price_usd)"'
```

Match what the user asked for: `micro_drama`, `cartoon_story`, `cinematic_story`,
`claymation_story`, `doll_story`, `crochet_story`, `talking_object`, `inside_the_body`,
`singing_ads`, `ugc`, `product_motion` or `static`. If they didn't say, show them 3 or 4 that suit the
product, each with its `preview.url` (a real ad made with it), and let them choose.

## 2. Add the product

From its page link (name, price, description and photos are read from the page):

```sh
curl -sS https://api.martllm.com/v1/studio/products/import \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"url": "<product page link>"}' | jq '.data[] | {id, name, price}'
```

If the page can't be read (`import_failed`), add it from photos instead. Pictures can be
`https://` links, or local files sent as `data:` URIs:

```sh
curl -sS https://api.martllm.com/v1/studio/products \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"name": "<name>", "price": "<price>", "description": "<one or two sentences>", "images": ["<link>"]}' | jq '{id, name}'
```

## 3. Characters (optional)

Leave them out and the story casts its own. To use one of the user's own people or a
ready-made AI influencer:

```sh
curl -sS https://api.martllm.com/v1/studio/characters -H "Authorization: Bearer $MARTLLM_API_KEY" \
  | jq -r '.data[] | "\(.id)\t\(.kind)\t\(.name)\t\(.about)"'
```

## 4. Get the price (free)

```sh
BODY='{"mode": "recreate", "input": {"template_id": "<id>", "products": ["<product id>"], "characters": [],
       "changes": "<what the user wants different, or empty>", "aspect": "9:16", "variants": 1,
       "brand_id": "<brand id from A, or leave this line out>"}}'
curl -sS https://api.martllm.com/v1/studio/quote \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" -d "$BODY"
```

It answers `per_ad_usd`, `quote_usd` (all ads together), `max_cost_usd` (the most it can
cost, never billed above) and `minutes`. Nothing was made or charged. Tell the user.

Optional in `input`: `"quality"` `"480p"` (cheaper draft) / `"720p"` (default) / `"1080p"`;
`"finish"` `"tight"` (default) / `"music"` (adds a score) / `"join"`; `"work": "steps"` to stop
for the user's yes after the plan and after the pictures (see step 6). Quote again after a change.

## 5. Make it

```sh
TMP=$(mktemp -d)
curl -sS https://api.martllm.com/v1/studio/runs \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d "$BODY" -o "$TMP/runs.json" -w '%{http_code}\n'
jq -r '.data[].id' "$TMP/runs.json"
```

The answer is one run per ad (`variants`). Tell the user the ids. They can also watch it
at https://martllm.com/dashboard/studio.

## 6. Wait for it

Ask every 15 seconds. `stage` says what it is doing in plain words; `progress` is 0 to 100.

```sh
RUN=<run id>
END=$(( $(date +%s) + 1500 ))
while :; do
  curl -sS -H "Authorization: Bearer $MARTLLM_API_KEY" "https://api.martllm.com/v1/studio/runs/$RUN" -o "$TMP/run.json"
  S=$(jq -r .status "$TMP/run.json"); jq -r '"\(.progress)% \(.stage)"' "$TMP/run.json"
  case $S in done|failed|canceled|waiting) break ;; esac
  [ "$(date +%s)" -ge "$END" ] && break
  sleep 15
done
```

- `done`: go to step 7.
- `waiting` (only with `"work": "steps"`, or `"script"`: once, after the plan; with `keep_script`, `.waiting.lines` has each shot's original words `was` next to `now`): it stopped for a yes. `jq .waiting` gives `for`
  (`plan`, `pictures` or `budget`), `total_usd`, `next_usd` and at `pictures` the `pictures`.
  Show them and the price, ask the user, and on a yes:
  `curl -sS -X POST -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" -d '{"for":"plan"}' https://api.martllm.com/v1/studio/runs/$RUN/continue`
  (MCP: `studio_continue_ad`). Nothing is made or billed while it waits; don't count waiting time against the 25 minutes.
- `failed`: show `jq -r .error "$TMP/run.json"`. The user paid only for the parts that were made (`cost_usd`).
- still running after 25 minutes: give the user the run id and the dashboard link. Don't start another.

## 7. Save it and tell the user

```sh
curl -sS -L -o ad.mp4 "$(jq -r .output.url "$TMP/run.json")"
```

(Static templates: `output.url` is a picture; save it as `.png`/`.jpg` per `output.content_type`.)
Don't overwrite a file that exists: pick a new name. Tell the user where the file is, the
template, what it cost (`cost_usd`) and that the ad is kept at https://martllm.com/dashboard/studio.
To put it into a Facebook ad account, see https://martllm.com/docs/facebook-ads.

Then delete `$TMP`.

## A. Set up the brand from the website

```sh
curl -sS https://api.martllm.com/v1/studio/brands/import \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"url": "<the brand website>"}' | jq '{brand: {id: .brand.id, name: .brand.name, voice: .brand.voice}, products: [.products[] | {id, name, price}]}'
```

It reads the logo, colors, fonts, tone of voice, audience and selling points, and adds the
site's products (up to 12). Already set up? `GET /v1/studio/brands` lists the brands
(`is_default` = the one to use when the user names none). Put the brand's id as `brand_id` in
the run `input`: the words follow its voice and audience.

## B. Let the studio agent plan it (one sentence)

```sh
TMP=${TMP:-$(mktemp -d)}
curl -sS https://api.martllm.com/v1/studio/chats \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"message": "Make 4 ads for my serum in our brand", "product_ids": ["<product id>"], "auto": false}' -o "$TMP/chat.json"
jq -r '.id as $c | .messages[] | select(.role=="assistant") | "\($c)\t\(.id)\t\(.content)\t\(.data.proposal.quote.quote_usd // "")"' "$TMP/chat.json"
```

With `"auto": false` the agent answers with its plan and price (`data.proposal.quote`). Tell
the user. When they say yes, make it:

```sh
curl -sS https://api.martllm.com/v1/studio/chats/<chat id>/confirm \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"message_id": "<the assistant message id>"}' | jq -r '.data[].runs[]?.id'
```

Then follow each ad with step 6. More wishes: `POST /v1/studio/chats/<chat id>/messages`
`{"message": "..."}` (the answer's `data` is the new messages).

## C. Drama ad from the user's script

Use the template id `drama-script`, the script in the user's words, and the length in
`seconds` (10 to 300; 30 if they didn't say):

```sh
BODY=$(jq -n --arg s "<the user's script>" '{mode: "recreate", input: {template_id: "drama-script",
  products: ["<product id>"], characters: [], script: $s, seconds: 60}}')
```

Price it with step 4, make it with step 5, follow it with step 6. A longer drama costs more
and takes longer.

## D. Singing ad

List the singing styles and use one like any template (step 1):

```sh
curl -sS https://api.martllm.com/v1/studio/templates -H "Authorization: Bearer $MARTLLM_API_KEY" \
  | jq -r '.data[] | select(.category=="singing_ads") | "\(.id)\t\(.title)\t~$\(.price_usd)"'
```

Put the user's words in `lyrics` (leave it out to have the song written about the product)
and the length in `seconds` (15 to 60). The user's own song (MP3, WAV or M4A, 5 to 60 seconds,
up to 20 MB): upload it and put the answer as `song`:

```sh
SONG=$(curl -sS https://api.martllm.com/v1/studio/uploads -H "Authorization: Bearer $MARTLLM_API_KEY" -F file=@song.mp3)
BODY=$(jq -n --argjson song "$SONG" '{mode: "recreate", input: {template_id: "<singing style id>", products: ["<product id>"], song: $song}}')
```

Then steps 4 to 7.

## E. Ads on a schedule

"Every Monday make 3 new ads" = `every: "weekly"`, `weekdays: [1]` (0 = Sunday), `variants: 3`:

```sh
SCHED='{"name": "Monday ads", "mode": "recreate",
  "input": {"template_id": "<id>", "products": ["<product id>"], "variants": 3, "changes": "a new hook each week"},
  "every": "weekly", "weekdays": [1], "at_time": "09:00", "timezone": "<the user'"'"'s IANA time zone>"}'
curl -sS https://api.martllm.com/v1/studio/schedules/quote \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" -d "$SCHED" \
  | jq '{per_run_usd, month_usd, next_at}'
```

Tell the user the price per run and per month, then save it with the same body at
`POST /v1/studio/schedules`. `every` can also be `daily`, `monthly` (`month_day`) or `hours`
(`every_hours`, 1 to 72); `max_runs_per_month` caps it. They see, pause and delete it at
https://martllm.com/dashboard/studio/scheduled.

## F. AI avatar

```sh
curl -sS https://api.martllm.com/v1/studio/characters/generate -H "Authorization: Bearer $MARTLLM_API_KEY" | jq .price_usd
curl -sS https://api.martllm.com/v1/studio/characters/generate \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"name": "Mia", "about": "a woman in her 30s with curly red hair and a denim jacket", "style": "photo"}' | jq '{id, name}'
```

`style` is `photo`, `cartoon` or `clay`. Put the id in `characters`. Only upload real people's
photos (`POST /v1/studio/characters`) when they agreed to be in the ads.

## G. Projects and everything made

`POST /v1/studio/projects` `{"name": "Summer launch"}` makes a folder; put its id as
`project_id` in the run input. `GET /v1/studio/runs?project=<id>` lists its ads.
`GET /v1/studio/media?kind=video` lists every finished ad and the pictures, clips, voice and
music inside them, newest first.

## H. Skills on an ad you made

```sh
curl -sS https://api.martllm.com/v1/studio/skills -H "Authorization: Bearer $MARTLLM_API_KEY" \
  | jq -r '.data[] | "\(.id)\t\(.name)\t\(.input)\t~$\(.price_hint) per \(.unit // "run")"'
SK='{"source_run_id": "<a done run id>", "options": {"languages": ["Spanish"]}}'
curl -sS https://api.martllm.com/v1/studio/skills/localize/quote \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" -d "$SK"
```

Tell the user the price, then send the same body to `/v1/studio/skills/localize/run` and follow
each returned run with step 6. Options: `resize` `{sizes: ["4:5","1:1","16:9"]}` (free),
`localize` `{languages}`, `hooks` `{count: 2-20}` (each a different hook idea with its own
ending; ~20 to test a winning ad), `headlines` `{count: 2-5}`, `strategist`
`{product_id, notes}` (answers `angles`, ideas to make with step 5), `customer-voice`
`{product_id, reviews, count}`.

## I. Batches (up to 20 ads at once)

```sh
B='{"template_ids": ["<style id>", "<style id>"], "scripts": ["<script 1>", "<script 2>"], "product_ids": ["<product id>"]}'
curl -sS https://api.martllm.com/v1/studio/batches -H "Authorization: Bearer $MARTLLM_API_KEY" \
  -H "Content-Type: application/json" -d "$(echo "$B" | jq '. + {quote_only: true}')" | jq '{ads, quote_usd, minutes}'
```

Every style is made once with each script (no scripts = one ad per style), or send
`items: [{template_id, script?, changes?}]`. 1 to 20 ads. Tell the user the total and the wait,
then send `$B` without `quote_only`: it answers `group_id` and the runs. Follow the batch with
`GET /v1/studio/batches/<group_id>` (`summary`: done, making, failed, spent_usd), each ad with step 6.

## J. Fix a moment of a finished ad

```sh
FIX='{"notes": [{"at": 28, "note": "the brand name was slightly off"}]}'
curl -sS https://api.martllm.com/v1/studio/runs/<run id>/fix -H "Authorization: Bearer $MARTLLM_API_KEY" \
  -H "Content-Type: application/json" -d "$(echo "$FIX" | jq '. + {quote_only: true}')" | jq '{quote_usd, max_cost_usd, notes}'
```

1 to 5 notes: `at` = the second on a video, or `picture` = the picture's number on a picture set
(1 = the first), with what is wrong in the user's words. The quote says what each note points at
(a shot with its start and end, or the closing card) and the most it can cost; only what really
changes is billed. Tell the user, then send `$FIX` without `quote_only`: it answers `201` with
the fixed version in `data` (a new run; the original stays). Follow it with step 6.
`GET /v1/studio/runs/<run id>/fixes` lists an ad's fixed versions. A run still being made
answers `409 not_done`.

## K. My styles

`POST /v1/studio/runs/<run id>/style` `{"name": "My winner"}` on a finished ad learns its story
beats and why each is there (one short text call; `quote_only: true` for the price). It answers
the style; `template.id` (`style-<uuid>`) works as `template_id` in step 4, step 5, batches (I)
and schedules (E), so the user picks it again without the reference. `GET /v1/studio/styles`
lists them; `PATCH`/`DELETE /v1/studio/styles/<id>` renames or deletes one.

## L. Script writer

```sh
SW='{"product_id": "<product id>", "seconds": 90, "count": 3, "angles": ["<benefit 1>", "<benefit 2>"]}'
curl -sS https://api.martllm.com/v1/studio/scripts/write -H "Authorization: Bearer $MARTLLM_API_KEY" \
  -H "Content-Type: application/json" -d "$(echo "$SW" | jq '. + {quote_only: true}')"
```

`seconds` is 30, 60, 90 or 120; `count` 1 to 10; leave `angles` out to have each script take a
different benefit from what the product is made of. Tell the user the price, then send `$SW`:
it answers `scripts` (each `angle`, `hook`, `body`, `ending`, `text`, `seconds`). It makes no
video: film one with the drama ad (C), `script` = its `text`, `seconds` = its length, or several
in a batch (I).

## M. Test rules for ads on Facebook

`GET /v1/studio/rules` answers the rule (`daily_budget`, `stop_spend`, `min_return`, `hooks`,
`fatigue_days`, `languages`, `winners`, `fatigue`) and `pause` (the user's setting for pausing
losers). `PATCH /v1/studio/rules` with only what the user asked to change, e.g.
`{"stop_spend": 150, "min_return": 2}`; `winners` and `fatigue` are `ask` or `off` (never
automatic: new versions cost credit). Every hour the rules judge each ad launched from Ads Studio
and leave items: `GET /v1/studio/rules/pending` (each with `message` and `price_usd`). Tell the
user what each one does and its price; on their yes,
`POST /v1/studio/rules/pending/<id>/approve` (the ads it started are in `detail.run_ids`), or
`/dismiss` to leave it. `GET /v1/studio/rules/log` is everything the rules did.

## Remake an ad that works (Ad Multiplier)

Upload the ad (MP4, MOV or WebM, 4 to 100 seconds, up to 100 MB), or fetch it from a link
(an AdLibrarySpy ad page `https://adlibraryspy.com/ad/<id>` or a video file link:
`POST /v1/studio/references {"url": "..."}`, same answer as an upload; Facebook Ad Library
and social posts are refused with the reason), then make the runs with `"mode": "multiplier"`:

```sh
REF=$(curl -sS https://api.martllm.com/v1/studio/uploads -H "Authorization: Bearer $MARTLLM_API_KEY" -F file=@ad.mp4)
BODY=$(jq -n --argjson ref "$REF" '{mode: "multiplier", input: {reference: $ref, products: ["<product id>"], changes: "<new hook, place or offer>", variants: 3}}')
```

Price it with step 4 and make it with step 5, using this `BODY`. Brief it with
`input.brief`: `{"character": "...", "hook": "...", "details": "...", "keep_script": true}`
(only what the user said). `keep_script: true` = the same words and beats as the reference, only
the product changes.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | The key is wrong or revoked. Ask the user for a new one (step 0). |
| 402 | `insufficient_balance`, `insufficient_credits` | The balance can't cover `max_cost_usd`. The user adds credit at https://martllm.com/dashboard/account#add-credit. |
| 404 | `template_not_found`, `product_not_found` | Use an id from step 1 or step 2. |
| 409 | `nothing_to_make` | Those ads were already started (B). Look at the chat with `GET /v1/studio/chats/<id>`. |
| 409 | `not_done`, `not_waiting` | The ad isn't finished yet (J, K), or the rule item was already done or left (M). |
| 422 | `import_failed` | No product could be read from the link. Add it from photos (step 2). |
| 429 | `rate_limited` | Wait the seconds in `Retry-After`, then send it again. |

Full guide: https://martllm.com/docs/ads-studio
