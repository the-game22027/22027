#!/usr/bin/env bash
# Check which quota-saving OpenCode workers are available on this machine.
#
# Usage:
#   scripts/check-opencode-workers.sh             # fast check (~3s): auth presence + live Colab HTTP probe
#   scripts/check-opencode-workers.sh --live-free # also sends a tiny probe to opencode/deepseek-v4.1-flash-free
#
# Exit codes: 0 if at least one worker is usable, 1 if none are available.

set -euo pipefail

live_free=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    --live-free) live_free=true; shift ;;
    -h|--help)
      sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2 ;;
  esac
done

auth_file="${HOME}/.local/share/opencode/auth.json"
config_file="${HOME}/.config/opencode/opencode.json"

available_count=0

# 1. Primary worker: OpenCode free cloud model (opencode/deepseek-v4.1-flash-free)
if ! command -v opencode >/dev/null 2>&1; then
  echo "primary (opencode-free): UNAVAILABLE (opencode CLI not found in PATH)"
else
  has_opencode_key="$(python3 - "$auth_file" <<'PY'
import json, os, sys
path = sys.argv[1]
if not os.path.isfile(path):
    print("no")
    raise SystemExit(0)
try:
    data = json.load(open(path, "r", encoding="utf-8"))
    entry = data.get("opencode")
    ok = isinstance(entry, dict) and bool(str(entry.get("key", "")).strip())
    print("yes" if ok else "no")
except Exception:
    print("no")
PY
)"
  if [[ "$has_opencode_key" != "yes" ]]; then
    echo "primary (opencode-free): UNCONFIGURED (no OpenCode API key in ~/.local/share/opencode/auth.json)"
  elif $live_free; then
    probe_out="$(timeout 25 opencode run -m opencode/deepseek-v4.1-flash-free "Reply with ONLY: OK" 2>&1 || true)"
    if grep -qiE "Error:|expired|FreeUsageLimitError|Forbidden|429" <<<"$probe_out"; then
      first_err="$(grep -iE "Error:|expired|FreeUsageLimitError|Forbidden|429" <<<"$probe_out" | head -n 1)"
      echo "primary (opencode-free): ERROR ($first_err)"
    else
      echo "primary (opencode-free): ONLINE (opencode/deepseek-v4.1-flash-free)"
      available_count=$((available_count + 1))
    fi
  else
    echo "primary (opencode-free): READY (opencode/deepseek-v4.1-flash-free)"
    available_count=$((available_count + 1))
  fi
fi

# 2. Secondary worker: Colab Ollama GPU endpoint configured in ~/.config/opencode/opencode.json
colab_info="$(python3 - "$config_file" <<'PY'
import json, os, sys
path = sys.argv[1]
if not os.path.isfile(path):
    raise SystemExit(0)
try:
    data = json.load(open(path, "r", encoding="utf-8"))
    colab = (data.get("provider") or {}).get("colab") or {}
    base_url = ((colab.get("options") or {}).get("baseURL") or "").rstrip("/")
    models = ",".join((colab.get("models") or {}).keys())
    if base_url:
        print(f"{base_url}\t{models}")
except Exception:
    pass
PY
)"

if [[ -z "$colab_info" ]]; then
  echo "secondary (colab): UNCONFIGURED (no provider.colab in ~/.config/opencode/opencode.json)"
else
  IFS=$'\t' read -r colab_url colab_models <<<"$colab_info"
  http_code="$(curl -sS --max-time 3 -o /dev/null -w '%{http_code}' -H "Authorization: Bearer ollama" "${colab_url}/models" 2>/dev/null || true)"
  http_code="${http_code:-000}"
  if [[ "$http_code" == "200" ]]; then
    echo "secondary (colab): ONLINE (models=${colab_models:-unknown} url=${colab_url})"
    available_count=$((available_count + 1))
  elif [[ "$http_code" == "403" ]]; then
    echo "secondary (colab): FORBIDDEN_403 (restart cloudflared with --http-host-header=\"localhost:11434\")"
  elif [[ "$http_code" == "000" ]]; then
    echo "secondary (colab): OFFLINE (cannot reach ${colab_url}; tunnel stopped or expired)"
  else
    echo "secondary (colab): OFFLINE (HTTP ${http_code} from ${colab_url}/models)"
  fi
fi

if [[ "$available_count" -gt 0 ]]; then
  exit 0
fi
exit 1
