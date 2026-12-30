#!/bin/sh
# Signs the martllm server in with the MartLLM key already on this computer, if there is one: the file
# ~/.uberllm/key that https://martllm.com/SKILL.md, `npx martllm init` and the other MartLLM plugins write.
# Prints {} when there is none, or it does not look like a key, or MartLLM refuses it, so Claude Code falls back to
# the browser sign-in.
# Claude Code runs this as the server's headersHelper; it never passes MARTLLM_API_KEY to a plugin's helper,
# so the file is the one place to read. Docs: https://code.claude.com/docs/en/mcp#use-dynamic-headers-for-custom-authentication
f="$HOME/.uberllm/key"
k=""
[ -r "$f" ] && k=$(tr -d ' \t\r\n' < "$f")
case "$k" in
  *[!A-Za-z0-9_-]*|ull_|mart_|'') echo '{}'; exit 0 ;;
  ull_*|mart_*) ;;
  *) echo '{}'; exit 0 ;;
esac
# A key MartLLM refuses (revoked, expired) would block the browser sign-in too, so check it (free, a few seconds at
# most). Only a clear 401 drops it; when MartLLM can't be reached the key is sent as it is.
code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 4 -H "Authorization: Bearer $k" \
  https://api.martllm.com/v1/balance 2>/dev/null)
if [ "$code" = "401" ]; then echo '{}'; exit 0; fi
printf '{"Authorization":"Bearer %s"}\n' "$k"
