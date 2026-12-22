#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bouwt oor/lib/*.wasm opnieuw: tinyasr op de vaste versie, met verwacht.patch erop. Alleen nodig als de patch verandert.
#   oor/tinyasr/bouw.sh            bouwt en vervangt oor/lib/ en oor/bestanden.js
#   oor/tinyasr/bouw.sh --toets    bouwt en vergelijkt alleen: komt er hetzelfde uit als wat er in oor/lib/ staat?
#   oor/tinyasr/bouw.sh --proef    draait ook de eigen eenheidstoetsen van tinyasr
# Rust komt in tmp/rust (niet in git, ~1 GB); staat het daar al, dan wordt het gebruikt.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; OOR="$(dirname "$HIER")"; TMP="$(dirname "$OOR")/tmp"
VERSIE=27a9038d667b49350b529dfcadb45c210f98be75
BRON=https://github.com/dkaraush/tinyasr
NIGHTLY=nightly-2026-12-21; NIGHTLY_COMMIT=47a8f579a          # build.sh gebruikt -Z build-std en trim-paths: dat kan alleen nightly
export RUSTUP_HOME="$TMP/rust/rustup" CARGO_HOME="$TMP/rust/cargo"; export PATH="$CARGO_HOME/bin:$PATH"

if [ ! -x "$CARGO_HOME/bin/rustup" ]; then
  mkdir -p "$TMP/rust"
  curl -sSfL "https://static.rust-lang.org/rustup/dist/$(uname -m)-unknown-linux-gnu/rustup-init" -o "$TMP/rust/rustup-init"
  chmod +x "$TMP/rust/rustup-init"
  "$TMP/rust/rustup-init" -y --no-modify-path --profile minimal --default-toolchain none
fi
KETTING=nightly
rustc +nightly --version 2>/dev/null | grep -q "$NIGHTLY_COMMIT" || KETTING=$NIGHTLY
if [ "$KETTING" = "$NIGHTLY" ]; then rustup toolchain install "$NIGHTLY" --profile minimal -c rust-src -t wasm32-unknown-unknown; fi
# build.sh roept zelf `cargo +nightly` aan; dat moet dan wel de vaste versie zijn
if [ "$KETTING" != nightly ]; then
  mkdir -p "$TMP/rust/schil"
  printf '#!/bin/sh\n[ "$1" = +nightly ] && shift\nexec "%s/bin/cargo" +%s "$@"\n' "$CARGO_HOME" "$NIGHTLY" > "$TMP/rust/schil/cargo"
  chmod +x "$TMP/rust/schil/cargo"; export PATH="$TMP/rust/schil:$PATH"
fi

W="$TMP/oor/tinyasr-bouw"; rm -rf "$W"; mkdir -p "$W"
git -C "$W" init -q
git -C "$W" remote add origin "$BRON"
git -C "$W" sparse-checkout set --no-cone '/*' '!/models/' '!/web/*.wasm'          # de modellen zijn groot en hier niet nodig
git -C "$W" fetch -q --depth 1 --filter=blob:none origin "$VERSIE"
git -C "$W" checkout -q FETCH_HEAD
git -C "$W" apply "$HIER/verwacht.patch"
if [ "${1:-}" = --proef ]; then (cd "$W" && cargo +"$KETTING" test --release); fi
RUSTUP_TOOLCHAIN=$KETTING bash "$W/web/build.sh"

goed=1
for n in tinyasr tinyasr-relaxed tinyasr-mt tinyasr-mt-relaxed; do
  if cmp -s "$W/web/$n.wasm" "$OOR/lib/$n.wasm"; then echo "$n.wasm: gelijk aan oor/lib"; else echo "$n.wasm: ANDERS dan oor/lib"; goed=0; fi
  [ "${1:-}" = --toets ] || install -m 644 "$W/web/$n.wasm" "$OOR/lib/$n.wasm"
done
[ "${1:-}" = --toets ] || node "$OOR/tinyasr/lijst.mjs"
rm -rf "$W"
[ "${1:-}" != --toets ] || [ $goed = 1 ]
