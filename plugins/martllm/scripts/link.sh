#!/bin/sh
# Links a MartLLM key to this computer with one browser approval, the same way https://martllm.com/SKILL.md does
# (section 1): opens the approval page, waits until the user presses Connect, saves the key to ~/.uberllm/key.
# The key is never printed. After this, the martllm tools sign in with it by themselves (scripts/key-header.sh).
# Needs only sh and curl. Exits 0 when a key is saved (or one was already there), 1 otherwise.
api="https://api.martllm.com/api/v1/cli/link"
dir="$HOME/.uberllm"
f="$dir/key"
if [ -s "$f" ] && grep -Eq '^(ull|mart)_' "$f"; then
  # Keep a key MartLLM still takes; replace one it refuses (revoked or expired).
  code=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 10 -H "Authorization: Bearer $(tr -d ' \t\r\n' < "$f")" \
    https://api.martllm.com/v1/balance 2>/dev/null)
  if [ "$code" != "401" ]; then echo "MartLLM is already linked on this computer (~/.uberllm/key)."; exit 0; fi
  echo "The MartLLM key on this computer no longer works; linking a new one."
fi
# A field of a flat JSON answer; JSON escapes the & in links as \u0026.
field() { printf '%s' "$1" | sed -n "s/.*\"$2\":\"\{0,1\}\([^\",}]*\).*/\1/p" | sed 's/\\u0026/\&/g'; }

start=$(curl -sS -X POST "$api/start" -H 'content-type: application/json' \
  -d "{\"client_name\":\"Claude Code\",\"client_platform\":\"$(uname -s 2>/dev/null || echo unknown)\"}") || {
  echo "Could not reach MartLLM. Check the internet connection and try again."; exit 1; }
url=$(field "$start" verification_url); code=$(field "$start" link_code)
device=$(field "$start" device_code); every=$(field "$start" interval); ttl=$(field "$start" expires_in)
if [ -z "$url" ] || [ -z "$device" ]; then echo "MartLLM did not start the sign-in. Try again in a minute."; exit 1; fi
case "$every" in ''|*[!0-9]*) every=3 ;; esac
case "$ttl" in ''|*[!0-9]*) ttl=900 ;; esac

opened=""
if command -v open >/dev/null 2>&1; then open "$url" >/dev/null 2>&1 && opened=1
elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$url" >/dev/null 2>&1 && opened=1
elif command -v cmd.exe >/dev/null 2>&1; then cmd.exe /c start "" "$url" >/dev/null 2>&1 && opened=1
fi
if [ -n "$opened" ]; then
  echo "Opened MartLLM in your browser: sign in if asked, check the code says $code, and press Connect."
else
  echo "Open $url in your browser, sign in if asked, check the code says $code, and press Connect."
fi

waited=0
while [ "$waited" -lt "$ttl" ]; do
  sleep "$every"; waited=$((waited + every))
  r=$(curl -sS -X POST "$api/poll" -H 'content-type: application/json' -d "{\"device_code\":\"$device\"}") || continue
  case "$r" in
    *'"approved"'*)
      key=$(field "$r" api_key)
      case "$key" in ull_*|mart_*) ;; *) echo "MartLLM approved the sign-in but sent no key. Try again."; exit 1 ;; esac
      (umask 077; mkdir -p "$dir" && chmod 700 "$dir" && printf '%s\n' "$key" > "$f" && chmod 600 "$f") || {
        echo "Could not save the key to ~/.uberllm/key."; exit 1; }
      echo "Linked: the key is saved in ~/.uberllm/key (only you can read it)."
      exit 0 ;;
    *slow_down*) every=$((every + 2)) ;;
    *'"denied"'*) echo "The sign-in was turned down in the browser. Nothing was saved."; exit 1 ;;
    *'"expired"'*) echo "The sign-in link expired. Run this again for a new one."; exit 1 ;;
  esac
done
echo "No approval after $((ttl / 60)) minutes. Run this again for a new link."
exit 1
