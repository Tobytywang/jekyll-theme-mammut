#!/usr/bin/env bash
#
# Attach this fork to the upstream Chirpy repository.
#
# Run once on any new machine after cloning, e.g.:
#
#     git clone git@github.com:<you>/jekyll-theme-mammut.git
#     cd jekyll-theme-mammut
#     bash tools/setup-upstream.sh
#
# This adds a read-only `upstream` remote pointing at cotes2020/jekyll-theme-chirpy
# and fetches it. Git remotes are per-clone configuration (stored in .git/config),
# so they are NOT transferred by `git clone` and must be re-added on each machine.

set -eu

UPSTREAM_URL="git@github.com:cotes2020/jekyll-theme-chirpy.git"
REMOTE="upstream"

help() {
  echo "Attach this fork to the upstream Chirpy repository."
  echo
  echo "Usage:"
  echo "   bash $0 [options]"
  echo
  echo "Options:"
  echo "     -h, --help          Print this help message"
  echo
  echo "Run once per machine after cloning. Adds the read-only '$REMOTE' remote and fetches it."
  echo "To pull in upstream changes later, run this on your master branch:"
  echo "   git merge $REMOTE/master"
}

while (($#)); do
  opt="$1"
  case $opt in
  -h | --help)
    help
    exit 0
    ;;
  *)
    echo -e "> Unknown option: '$opt'\n"
    help
    exit 1
    ;;
  esac
done

# Add the remote if missing, otherwise point it at the correct URL (idempotent).
if git remote | grep -qx "$REMOTE"; then
  echo "> Remote '$REMOTE' already exists; updating its URL."
  git remote set-url "$REMOTE" "$UPSTREAM_URL"
else
  echo "> Adding remote '$REMOTE' -> $UPSTREAM_URL"
  git remote add "$REMOTE" "$UPSTREAM_URL"
fi

echo "> Fetching upstream..."
git fetch "$REMOTE"

echo -e "\n> Done. This fork now tracks upstream Chirpy."
echo "  Pull in upstream changes later on your master branch:  git merge $REMOTE/master"
echo
git remote -v
