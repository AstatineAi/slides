#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Give MkSlides a collection containing only presentations and their media.
sources=$(mktemp -d)
trap 'rm -rf -- "$sources"' EXIT
for markdown in */*.md; do
  deck=${markdown%/*}
  [[ "$markdown" == "$deck/$deck.md" ]] || continue
  mkdir "$sources/$deck"
  cp "$markdown" "$sources/$deck/"
  if [[ -d "$deck/images" ]]; then
    cp -R "$deck/images" "$sources/$deck/"
  fi
done

uv run --locked mkslides build --strict "$sources" -d site

# Both /deck/ and /deck/deck.html are published slide URLs.
for directory in "$sources"/*; do
  deck=${directory##*/}
  cp "site/$deck/$deck.html" "site/$deck/index.html"
  # Keep existing image URLs, including images no longer embedded in a slide.
  if [[ -d "$directory/images" ]]; then
    cp -R "$directory/images" "site/$deck/"
  fi
done

# The wheel also contains the Reveal.js source checkout. Publish its runtime.
find site/assets/reveal-js -mindepth 1 -maxdepth 1 \
  ! -name dist ! -name plugin ! -name LICENSE -exec rm -rf -- {} +
