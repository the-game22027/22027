#!/usr/bin/env bash
# Update the Colab tunnel baseURL in ~/.config/opencode/opencode.json and verify connectivity.
#
# Usage:
#   scripts/set-colab-url.sh https://<id>.trycloudflare.com
#   scripts/set-colab-url.sh https://<id>.trycloudflare.com/v1 --model qwen3-coder:30b

set -euo pipefail

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'
  exit 0
fi

raw_url="$1"
shift
model_override=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --model)
      [[ $# -ge 2 ]] || { echo "--model requires a value" >&2; exit 2; }
      model_override="$2"; shift 2 ;;
    *)
      echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

normalized_url="${raw_url%/}"
if [[ "$normalized_url" != */v1 ]]; then
  normalized_url="${normalized_url}/v1"
fi

config_file="${HOME}/.config/opencode/opencode.json"

python3 - "$config_file" "$normalized_url" "$model_override" <<'PY'
import json, os, sys

config_path, base_url, model_override = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(os.path.dirname(config_path), exist_ok=True)

if os.path.isfile(config_path):
    with open(config_path, "r", encoding="utf-8") as f:
        data = json.load(f)
else:
    data = {"$schema": "https://opencode.ai/config.json"}

providers = data.setdefault("provider", {})
colab = providers.setdefault("colab", {
    "npm": "@ai-sdk/openai-compatible",
    "name": "Colab GPU",
    "options": {"apiKey": "ollama"},
    "models": {},
})
colab.setdefault("npm", "@ai-sdk/openai-compatible")
options = colab.setdefault("options", {})
options["baseURL"] = base_url
options.setdefault("apiKey", "ollama")

models = colab.setdefault("models", {})
if model_override:
    existing = models.get(model_override, {})
    models.clear()
    models[model_override] = {
        "name": existing.get("name", model_override),
        "limit": existing.get("limit", {"context": 32768, "output": 8192}),
    }
else:
    for mid, cfg in models.items():
        if isinstance(cfg, dict) and "limit" not in cfg:
            cfg["limit"] = {"context": 32768, "output": 8192}

tmp_path = config_path + ".tmp"
with open(tmp_path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
os.replace(tmp_path, config_path)
print(f"Updated {config_path} -> baseURL={base_url}")
PY

http_code="$(curl -sS --max-time 5 -o /dev/null -w '%{http_code}' -H "Authorization: Bearer ollama" "${normalized_url}/models" 2>/dev/null || true)"
http_code="${http_code:-000}"
if [[ "$http_code" == "200" ]]; then
  echo "Verified: ${normalized_url}/models returned HTTP 200 OK"
elif [[ "$http_code" == "403" ]]; then
  echo "Warning: HTTP 403 Forbidden. Restart cloudflared on Colab with: --http-host-header=\"localhost:11434\"" >&2
  exit 1
else
  echo "Warning: ${normalized_url}/models returned HTTP ${http_code} (check Colab Ollama + tunnel)." >&2
  exit 1
fi
