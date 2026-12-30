---
description: Show your MartLLM balance, what is held for running jobs, and what you made this week
allowed-tools: mcp__plugin_martllm_martllm__balance, Bash(curl -sS https://api.martllm.com/v1/balance:*), Bash(sh "${CLAUDE_PLUGIN_ROOT}/scripts/link.sh")
---

Call the `balance` tool of the `martllm` MCP server once. It is free and changes nothing.

Answer in two or three short lines, in plain words:

- What the user can spend now, in US dollars, and what is held for requests and jobs still running.
- When the answer has a `week` part: what they made in the last 7 days by kind (videos, pictures, others), what it
  cost, and what it saved against the official price.
- When what they can spend now is $0: they can add credit aIf the `martllm` tools are not connected, read the same numbers with
`curl -sS https://api.martllm.com/v1/balance -H "Authorization: Bearer $KEY"`, where
`KEY="${MARTLLM_API_KEY:-$(cat ~/.uberllm/key 2>/dev/null)}"`. With no key, or one MartLLM answers 401 to, run `sh "${CLAUDE_PLUGIN_ROOT}/scripts/link.sh"` (it opens
the browser; the user only presses Connect), then answer. In the Claude app or Cowork, ask
the user to connect **martllm** under Connectors on the MartLLM plugin's page instead. Never ask for an API key.
