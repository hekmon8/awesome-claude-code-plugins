---
name: martllm-chat
description: Call any text model (Gemini, DeepSeek, GLM, Qwen, Kimi and others) through MartLLM's OpenAI-compatible API at api.martllm.com. Use when the user wants to send a prompt to a model MartLLM serves, write or fix code that calls a chat model through MartLLM, point the OpenAI or Anthropic SDK at MartLLM, pick a chat model id, or fix a MartLLM chat error.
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

# Call a text model through MartLLM

MartLLM is an open market: one API key for chat models from many makers, each request served by a
third-party seller. It speaks the OpenAI API and the Anthropic API, so existing SDKs work with a new
base URL and key. A request that fails is not billed.

- OpenAI-compatible base URL: `https://api.martllm.com/v1` (`/chat/completions`, `/responses`)
- Anthropic-compatible base URL: `https://api.martllm.com` (`/v1/messages`)
- Key: the environment variable `MARTLLM_API_KEY` (it starts with `ull_`)

## Rules

1. **Never write a model id from memory.** Read the live list (step 1). Ids look like `maker/model`.
2. **A real request costs money (per token).** Send one only when the user asked you to run or test
   something. Writing the code costs nothing.
3. **Never print the key, and never write it into code or a committed file.** Code reads it from
   `MARTLLM_API_KEY`.
4. **When the API refuses, show its own `error.message`.**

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

The chat models that can be served right now, cheapest input first (no key needed):

```sh
curl -sS https://api.martllm.com/v1/models \
  | jq -r '[.data[] | select(.available and (.nsfw | not) and .pricing.input_usd != null)] | sort_by(.pricing.input_usd) | .[] | [.id, .pricing.input_usd, .pricing.output_usd, .context_length, .supports_tools] | @tsv'
```

`pricing.input_usd` and `pricing.output_usd` are in US dollars per 1M tokens (input, output): what
buyers paid on average over the last 7 days when `price_basis` is `paid_7d`, or the cheapest offer on
the market now when it is `offers_now`. Check `context_length`,
`supports_tools` (function calling), `supports_reasoning` and `input_modalities` (`image` = it reads
pictures) against what the task needs. To find one maker's models, filter the ids
(`| grep -i deepseek`).

With no preference, `"model": "best-price:chat"` uses the cheapest chat model available now and
`"fastest:chat"` the quickest; the answer's `model` names the one that answered.

## 2. Send a request

```sh
curl -sS https://api.martllm.com/v1/chat/completions \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "<model id>", "max_tokens": 300,
       "messages": [{"role": "user", "content": "Say hello in five words."}]}'
```

The answer is the OpenAI shape: the text is in `choices[0].message.content`, and `usage.cost_usd` is
what the request cost in US dollars (also the `X-UberLLM-Cost-USD` response header on an answer that
is not streamed). `"stream": true` works; the last usage chunk carries the cost. MartLLM is a
marketplace with no fixed price, so one call is billed the price of the offer that answered:
`usage.cost_note`, only when the call cost more than the cheapest offer at the time, says why and how
to cap it (`provider.max_price`). The 7-day `input_usd`/`output_usd` is an average, not a cap.

Useful options on any request:

- `"validate": true`: a free check. Nothing is sent to a model or charged; the answer is the price
  (`cost_usd`, `max_cost_usd`) and `unknown_fields` (fields that look like typos).
- `"max_tokens"`: caps the answer, and so the cost.
- `"models": ["<id>", "<id>"]`: backup models, tried in order only when the one before cannot be
  served right now. At most 5 across `model` and `models`.
- `"provider": {"max_price": {"prompt": 1, "completion": 3}}`: a hard ceiling in US dollars per
  million tokens. Nothing above it is used (`400 max_price_exceeded`).
- `"metadata": {"project": "x"}`: a tag shown with the request at https://martllm.com/dashboard/logs.
  It is never sent to the model.

## 3. In code

Python, OpenAI SDK:

```python
import os
from openai import OpenAI

client = OpenAI(base_url="https://api.martllm.com/v1", api_key=os.environ["MARTLLM_API_KEY"])
r = client.chat.completions.create(
    model="<model id>",
    messages=[{"role": "user", "content": "Say hello in five words."}],
)
print(r.choices[0].message.content)
```

JavaScript, OpenAI SDK:

```js
import OpenAI from "openai";

const client = new OpenAI({ baseURL: "https://api.martllm.com/v1", apiKey: process.env.MARTLLM_API_KEY });
const r = await client.chat.completions.create({
  model: "<model id>",
  messages: [{ role: "user", content: "Say hello in five words." }],
});
console.log(r.choices[0].message.content);
```

Anthropic SDK: `Anthropic(base_url="https://api.martllm.com", api_key=os.environ["MARTLLM_API_KEY"])`,
then `client.messages.create(...)` with a model id from step 1.

Any other tool that takes an OpenAI-compatible base URL (LangChain, LiteLLM, Vercel AI SDK, Cursor,
Cline, Continue) uses the same three values: base URL `https://api.martllm.com/v1`, the key, a model
id from step 1. Setup guides: https://martllm.com/docs/integrations

Replace `<model id>` with an id you read in step 1. Do not leave a model id you did not read from
the list in code you write.

## 4. Check it works (only when the user asked you to run it)

A one-token request costs a fraction of a cent and proves the key, the URL and the model id:

```sh
curl -sS -o /dev/null -w '%{http_code}\n' https://api.martllm.com/v1/chat/completions \
  -H "Authorization: Bearer $MARTLLM_API_KEY" -H "Content-Type: application/json" \
  -d '{"model": "<model id>", "max_tokens": 1, "messages": [{"role": "user", "content": "."}]}'
```

`200` means all three are right. The balance: `curl -sS -H "Authorization: Bearer $MARTLLM_API_KEY" https://api.martllm.com/v1/balance`
answers `{"balance_usd": …, "held_usd": …, "available_usd": …}`.

## Errors

| HTTP | `error.code` | What to do |
|---|---|---|
| 401 | `invalid_api_key`, `missing_api_key` | The key is wrong, revoked or not sent. Check step 0 and the `Authorization: Bearer` header. |
| 402 | `insufficient_credits` | The balance is lower than the request can cost. The user adds credit at https://martllm.com/dashboard/account#add-credit, or send a smaller `max_tokens`. |
| 402 | `key_spend_cap_exceeded` | This key reached its spending limit. The user raises it at https://martllm.com/dashboard/keys. |
| 400 | `invalid_request` | The message says what is wrong. Fix the request; do not retry it as it is. |
| 400 | `max_price_exceeded` | Nothing sells the model within your `provider.max_price`. Raise it or name other `models`. |
| 400 | `wrong_endpoint` | An image, video, music or speech model was sent to a chat route. The message names the right route. |
| 404 | `model_not_found` | That id is not on the list. Pick one from step 1. |
| 404 | page not found | The base URL is wrong. It must be `https://api.martllm.com/v1` for OpenAI-style clients. |
| 429 | `rate_limited` | Wait the seconds in the `Retry-After` header, then retry. |
| 503 | `no_available_provider` | No seller can serve that model right now. Retry in a minute, or send backup `models`. |

Once a stream has started, a failure is not retried for you: send the request again.

Guides: https://martllm.com/docs/quickstart and https://martllm.com/docs/models-and-routing
