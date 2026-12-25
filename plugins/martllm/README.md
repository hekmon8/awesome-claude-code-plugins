# MartLLM

MartLLM is one account and one prepaid balance for image, video, music, speech, 3D and chat models. This
plugin connects Claude to MartLLM so you can make pictures, videos, video ads, voice-overs and music from
Claude Code, Cowork or the Claude app, and check what any request costs before you spend.

Install in Claude Code, from a terminal:

```
claude plugin install martllm --marketplace AL-Global-Org/martllm-claude-plugin
```

Then start `claude` and ask for what you want. The first time, press **Connect** in the browser that opens.
In a session the same install is `/plugin install martllm --marketplace AL-Global-Org/martllm-claude-plugin`.
In Cowork or the Claude app: on the plugins page choose **Add > Add marketplace**, enter
`AL-Global-Org/martllm-claude-plugin`, then add **MartLLM**.

## What the plugin runs and sends

The plugin has no hooks. It adds two remote MCP servers, two short shell scripts, eleven skills and one command:

- **`martllm`** at `https://api.martllm.com/mcp/connect`. When this computer already has a MartLLM key in
  `~/.uberllm/key`, `scripts/key-header.sh` sends it to this server (Claude Code runs it each time it
  connects; it checks the key with one free call to `https://api.martllm.com/v1/balance` and skips a key
  MartLLM refuses). With no working key, you sign in in the browser: Claude runs `scripts/link.sh` the first
  time it needs your account, or you run `/mcp` and pick `martllm`; in Cowork and the Claude app you connect
  it under **Connectors** on the plugin's page. Tool calls send the request you asked for (model, prompt,
  settings and any picture or link you pass) to MartLLM over HTTPS.
- **`scripts/link.sh`** asks MartLLM for a sign-in code, opens `https://martllm.com/cli/link` in your browser
  and waits until you press **Connect** there. It saves the key MartLLM then gives it to `~/.uberllm/key`
  (mode 600) and never prints it. The key is named **Claude Code** on https://martllm.com/dashboard/keys,
  where you can delete it any time. Nothing is made or charged by signing in.
- **`martllm-prices`** at `https://api.martllm.com/mcp/public`. No account and no key. It sends only the
  model name and the request settings you want priced. Nothing is made and nothing is charged.
- **Skills** (`skills/*/SKILL.md`), instructions for Claude, the same as MartLLM publishes at
  https://martllm.com/SKILL.md and https://martllm.com/.well-known/agent-skills/ with one added note: use the
  signed-in tools above when they are connected.
  - `martllm`: everything in one guide (pick a model, price it, make it, wait for it, save it; run a tool or
    an app on MartLLM when you ask for that).
  - `martllm-generate-image`, `martllm-edit-image`, `martllm-generate-video`, `martllm-generate-music`,
    `martllm-generate-speech`, `martllm-generate-3d`: one kind of file each.
  - `martllm-ads-studio`: finished video ads for a product.
  - `martllm-chat`: call a chat model through MartLLM from code.
  - `martllm-text-tools`: captions, reading a picture or video, transcripts, moderation, prompts and LoRA training.
  - `martllm-pick-model`: the cheapest or fastest model for a task and its price. Spends nothing.

  For a step no tool covers (chat, speech, 3D, the text tools), a skill has Claude call
  `https://api.martllm.com/v1` with `curl` and the key in the `MARTLLM_API_KEY` environment variable or the
  file `~/.uberllm/key` (linked by `scripts/link.sh` when there is none). The key is sent only to api.martllm.com, never shown in the chat or written
  into your code. Files Claude makes are saved in your folder.
- **`/martllm:balance`**: shows what you can spend, what is held for running jobs and what you made this
  week. It calls only the `balance` tool.

The plugin reaches only `martllm.com` and `api.martllm.com`.

## Tools

| Tool | Server | Spends |
| --- | --- | --- |
| `list_models`, `get_model`, `quote` | both | no |
| `generate_image`, `edit_image` | martllm | yes |
| `start_video`, `start_videos` (up to 20 in one call), `start_music` | martllm | yes, when the job finishes; failed jobs cost nothing |
| `image_to_video` (makes the picture, then the video from it) | martllm | yes: the pictures, then each video when it finishes |
| `get_job`, `wait_job`, `list_library`, `list_kits`, `balance` | martllm | no |
| `meta_ads_connect`, `meta_ads_account`, `meta_ads_upload`, `meta_ads_launch`, `meta_ads_job` (Facebook ads) | martllm | no: campaigns are built paused, going live waits for the store owner's OK |
| `studio_*` tools that list or read Ads Studio (templates, brands, characters, projects, styles, test rules) and `studio_get_ad`, `studio_get_batch` | martllm | no |
| `studio_*` tools that make or change ads: `studio_make_ad`, `studio_make_drama`, `studio_make_singing_ad`, `studio_remake_ad`, `studio_start_batch`, `studio_fix_ad`, `studio_make_avatar`, `studio_write_scripts`, `studio_chat`, `studio_schedule_ads` and others | martllm | yes, the price they show first; `dry_run` only prices |

Each tool says in its own description whether it spends, and tools that spend are marked as not read-only.

## Costs

MartLLM is prepaid. A request costs the price of the offer that served it, and the price is shown before anything
is made; requests that fail are not billed. Adding credit has a payment fee of 5.5% + $0.50, down to 1.9% + $0.50 at higher ranks. Requests sent through
MartLLM are served by third-party providers. Prices: https://martllm.com/pricing.

## Example prompts

1. "Which Kling video models does MartLLM have, and what does each cost per second?"
2. "Price a 1024x1024 Seedream picture, then make it: a red fox reading in a cozy cafe."
3. "Start a 5-second video from ./photo.jpg, wait for it and save it next to the photo."
4. "Make a 15-second video ad for my product (paste its page link). Show me the price first."

## Privacy and support

Privacy policy: https://martllm.com/privacy. Terms: https://martllm.com/terms.
Support: contact@martllm.com or https://martllm.com/contact. Operated by MartLLM, Inc.
