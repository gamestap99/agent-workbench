#!/usr/bin/env bash
#
# Pull the latest agent-workbench and re-install so new/changed skills are picked up.
#
#   ./update.sh                  # git pull, then re-link skills (also links newly added ones)
#   ./update.sh --copy --force   # for --copy installs: refresh the copied skill dirs
#
# Symlink installs (the default): `git pull` alone already updates skill *content*
# (symlinks are live); update.sh additionally links any skills added since last install.
# --copy installs: run `./update.sh --copy --force` to refresh the copies.
#
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> git -C \"$REPO\" pull --ff-only"
if ! git -C "$REPO" pull --ff-only; then
  echo "update: 'git pull --ff-only' failed — local changes or diverged history." >&2
  echo "        Resolve manually (git -C \"$REPO\" status), then re-run ./update.sh." >&2
  exit 1
fi

echo "==> ./install.sh $*"
exec "$REPO/install.sh" "$@"
