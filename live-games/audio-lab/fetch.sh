#!/bin/bash
# Scarica i pacchetti CC0 usati da build.py. Uso: bash fetch.sh CARTELLA   (poi: python3 make.py CARTELLA)
set -e
D=${1:?cartella di destinazione}; mkdir -p "$D"; cd "$D"
for p in game-sound-effects com.mavrodiev.asset-library; do
  mkdir -p $p; (cd $p; npm pack $p --silent | xargs -I{} sh -c 'tar xzf {}; rm {}'); done
g(){ r=$1; shift; [ -d $r ] || git clone -q --depth 1 --filter=blob:none --no-checkout https://github.com/zuujis-cc0/$r
  git -C $r config core.sparseCheckout true; mkdir -p $r/.git/info; printf '/README.md\n/LICENSE\n' > $r/.git/info/sparse-checkout
  for d in "$@"; do echo "/$d/" >> $r/.git/info/sparse-checkout; done; git -C $r checkout -q HEAD; }
g opengameart-sound-effect-3 creaky-door-hinge-spooky
g opengameart-sound-effect-8 deep-bone-crackbreak-sfx fleshy-bone-breaksnap-sfx female-scream-1
g opengameart-sound-effect-9 100-cc0-sfx-2 4-door-closes bones-rattle tree-creaking zombie-moans-01-by-emopreben
g opengameart-sound-effect-10 breathing-tired 30-cc0-sfx-loops 80-cc0-creature-sfx 80-cc0-creture-sfx-2 100-cc0-metal-and-wood-sfx 75-cc0-breaking-falling-hit-sfx door-lock-sounds creepy-incoherent-chanting sound-effects-pack scrapes sfx-circuit-breaker
g opengameart-sound-effect-11 68-workshop-sounds fantasy-sound-effects-tinysized-sfx ghost-monster-voice-moaning-growling heartbeat-sounds
g opengameart-sound-effect-12 ghost-breath door-open-door-close 12-wet-towel-hittingfallingpunching-floor-sounds zombies-sound-pack heartbeat-single-sound
