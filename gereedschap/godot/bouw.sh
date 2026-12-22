#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bouwt de eigen, kleine Godot voor het web (export templates) uit de bron van Godot. Wat eruit gelaten is staat in LEESMIJ.md en profiel.json.
#   gereedschap/godot/bouw.sh [release|debug|beide]      -> sjabloon/web_nothreads_{release,debug}.zip; export.sh vindt ze daar vanzelf
# WERK=<map>: waar bron, emscripten en tussenbestanden staan (ongeveer 6 GB; standaard tmp/godot). Een tweede keer gaat veel sneller.
# Nodig: git, python3 (met venv), een C-compiler is niet nodig. Op 32 draden een paar minuten per sjabloon.
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WERK="${WERK:-$HIER/../../tmp/godot}"; mkdir -p "$WERK"; WERK="$(cd "$WERK" && pwd)"
GODOT_TAG=4.7.2-stable; GODOT_COMMIT=ed1daf0bf001b61586d9930840f2f1394092c079
EMSCRIPTEN=4.0.20                                              # de versie waarmee Godot zelf 4.7 bouwt (godotengine/build-containers, tak 4.7)
SOORT="${1:-beide}"; [ "$SOORT" = beide ] && SOORT="release debug"

[ -d "$WERK/bron" ] || git clone -q --depth 1 -b "$GODOT_TAG" https://github.com/godotengine/godot.git "$WERK/bron"
[ "$(git -C "$WERK/bron" rev-parse HEAD)" = "$GODOT_COMMIT" ] || { echo "BOUW FOUT: de bron is niet $GODOT_TAG ($GODOT_COMMIT)"; exit 1; }
[ -d "$WERK/emsdk" ] || git clone -q https://github.com/emscripten-core/emsdk.git "$WERK/emsdk"
"$WERK/emsdk/emsdk" install "$EMSCRIPTEN" > "$WERK/emsdk.log" 2>&1 && "$WERK/emsdk/emsdk" activate "$EMSCRIPTEN" >> "$WERK/emsdk.log" 2>&1 || { tail "$WERK/emsdk.log"; exit 1; }
[ -x "$WERK/venv/bin/scons" ] || { python3 -m venv "$WERK/venv"; "$WERK/venv/bin/pip" -q install scons; }
set +eu; . "$WERK/emsdk/emsdk_env.sh" 2> /dev/null; set -eu
case "$(emcc --version)" in *" $EMSCRIPTEN "*) ;; *) echo "BOUW FOUT: emscripten is niet $EMSCRIPTEN"; exit 1;; esac

# Wat het spel niet gebruikt. Losse klassen staan in profiel.json (gemaakt door klassen.py). Van de onderdelen (modules) alleen deze: letters, het spel
# zelf, geluid en platen. De uitgebreide tekstserver blijft: alleen die kent de spatiering van onze letters (GPOS), en zonder zou alles anders lopen.
WEG=(disable_3d=yes disable_physics_2d=yes disable_physics_3d=yes disable_navigation_2d=yes disable_navigation_3d=yes disable_xr=yes
  disable_advanced_gui=yes deprecated=no minizip=no graphite=no modules_enabled_by_default=no)
MODULES=(module_freetype_enabled module_gdscript_enabled module_ogg_enabled module_text_server_adv_enabled module_vorbis_enabled module_webp_enabled)

mkdir -p "$HIER/sjabloon"
cd "$WERK/bron"
git checkout -q -- .; git apply "$HIER"/patches/*.patch
export BUILD_NAME=leesspel                                # zo is in de console te zien welke Godot er draait
for s in $SOORT; do
  "$WERK/venv/bin/scons" platform=web target="template_$s" threads=no production=yes lto=full optimize=size "${WEG[@]}" "${MODULES[@]/%/=yes}" \
    build_profile="$HIER/profiel.json" ${EXTRA:-} -j "${DRADEN:-$(nproc)}" > "$WERK/bouw-$s.log" 2>&1 || { grep -m5 -B2 -A8 'error' "$WERK/bouw-$s.log" || tail -30 "$WERK/bouw-$s.log"; echo "BOUW FOUT ($s): zie $WERK/bouw-$s.log"; exit 1; }
  cp "bin/godot.web.template_$s.wasm32.nothreads.zip" "$HIER/sjabloon/web_nothreads_$s.zip"
  echo 4.7.2.stable > "$HIER/sjabloon/versie.txt"         # export.sh neemt de sjabloon alleen bij dezelfde Godot
  echo "$s: $(stat -c%s "$HIER/sjabloon/web_nothreads_$s.zip") B, wasm $(python3 -c 'import sys, zipfile; print(zipfile.ZipFile(sys.argv[1]).getinfo("godot.wasm").file_size)' "$HIER/sjabloon/web_nothreads_$s.zip") B"
done
echo "BOUW GOED: $GODOT_TAG met emscripten $EMSCRIPTEN, in $HIER/sjabloon"
