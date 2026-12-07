#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if ! git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  echo "not a git repository: $ROOT" >&2
  exit 1
fi

HOOK="$(git -C "$ROOT" rev-parse --git-path hooks/pre-commit)"
case "$HOOK" in
  /*) ;;
  *) HOOK="$ROOT/$HOOK" ;;
esac

cat > "$HOOK" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(git rev-parse --show-toplevel)"
exec "$ROOT/scripts/check-agents.sh"
EOF
chmod +x "$HOOK"
echo "installed: $HOOK"
