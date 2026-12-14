#!/usr/bin/env bash
# Sellbird bootstrap for Digitally Connect.
# Run from the root of the sellbird-Digitally-Connect clone:
#     bash digitally-connect/bootstrap.sh
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/.." && pwd)"
cd "$root"

if [ ! -f pyproject.toml ] || [ ! -d sellbird ]; then
  echo "Run this from inside the sellbird clone. Expected $root to hold pyproject.toml and sellbird/." >&2
  exit 1
fi

py=""
for c in python3.13 python3.12 python3.11 python3; do
  if command -v "$c" >/dev/null 2>&1; then
    if "$c" -c 'import sys; sys.exit(0 if sys.version_info[:2] >= (3,11) else 1)' 2>/dev/null; then
      py="$c"; break
    fi
  fi
done
if [ -z "$py" ]; then
  echo "Sellbird needs Python 3.11 or newer. Install it, then run this again." >&2
  exit 1
fi
echo "==> Using $py ($("$py" --version 2>&1))"

echo "==> Creating the virtualenv"
[ -d .venv ] || "$py" -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate

echo "==> Installing Sellbird (a few minutes on a first run)"
pip install -q --upgrade pip
pip install -q -e .

echo "==> Putting the Digitally Connect config in place"
copy_once() {   # src dest
  if [ -e "$2" ]; then
    echo "    kept existing $2 (new version is at $1)"
  else
    cp "$1" "$2"; echo "    wrote $2"
  fi
}
copy_once "$here/sellbird-config.yaml"    sellbird.local.yaml
copy_once "$here/email_rules.md"          skills/email_rules.md
copy_once "$here/product_knowledge.md"    skills/product_knowledge.md
copy_once .env.example                    .env

echo "==> Confirming the config loads"
python - <<'PY'
from sellbird.config import load_config
c = load_config()
print(f"    company   : {c.persona.company}")
print(f"    sending as: {c.persona.email or '(not set)'}")
print(f"    markets   : {', '.join(c.icp.geography)}")
print(f"    cap/day   : {c.channels.email.max_daily_sends}")
print(f"    approval  : {c.channels.email.require_approval}")
PY

echo "==> Confirming the free signals"
sellbird signals --confirm free >/dev/null 2>&1 || true
sellbird signals 2>/dev/null | head -2 || true

missing=()
python - <<'PY' || true
import sys
from sellbird.config import load_config
c = load_config()
gaps = []
if not (c.persona.name or "").strip():
    gaps.append("persona.name           your real first and last name")
if not (c.compliance.postal_address or "").strip():
    gaps.append("compliance.postal_address   a street address, PO box or mailbox")
if gaps:
    print("\n!! Fill these in sellbird.local.yaml before anything sends:")
    for g in gaps:
        print("   -", g)
PY

grep -q '^REOON_API_KEY=.\+' .env 2>/dev/null || cat <<'MSG'

!! No email verifier key in .env yet.
   Without one, every address stays a "guess" and Sellbird refuses to send it.
   Free: 600 checks a month at https://www.reoon.com/email-verifier/
   Put it in .env as REOON_API_KEY=...
MSG

cat <<'MSG'

Done. Next, in this same shell:

    source .venv/bin/activate
    sellbird gmail auth        # opens your browser
    sellbird discover --estimate
    sellbird dashboard         # open the private link it prints

Review the first drafts under Outbound, Waiting for you, and approve them one
at a time. Once the writing looks right:

    sellbird run

Reminder: this sends from your main Gmail, so the daily cap is 8 on purpose.
Don't raise it on that mailbox.
MSG
