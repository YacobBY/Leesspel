#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Zet alles klaar wat maak.sh nodig heeft: een Python-omgeving, het spraakmodel VoxCPM2, Whisper large-v3 en drie meetmodellen.
# Alles komt in de werkmap (STEMMEN_WERK, gewoonlijk tmp/stemmen/werk), dus buiten git. Ongeveer 18 GB. Mag je opnieuw draaien.
#   nodig: uv (https://docs.astral.sh/uv/), ffmpeg, node, een NVIDIA-kaart met 8 GB vrij
set -euo pipefail
HIER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WERK="${STEMMEN_WERK:-$HIER/../../tmp/stemmen/werk}"; mkdir -p "$WERK"; WERK="$(cd "$WERK" && pwd)"
UV="${UV:-uv}"; export UV_PYTHON_INSTALL_DIR="$WERK/python" UV_CACHE_DIR="$WERK/uvkas"
[ -x "$WERK/venv/bin/python" ] || "$UV" venv --python 3.11 "$WERK/venv"
"$UV" pip install --python "$WERK/venv/bin/python" --index-url https://download.pytorch.org/whl/cu128 torch==2.9.1 torchaudio==2.9.1
"$UV" pip install --python "$WERK/venv/bin/python" voxcpm==2.0.3 faster-whisper==1.2.1 jiwer==4.0.0 librosa==0.11.0 \
  pyloudnorm==0.2.0 soundfile==0.14.0 onnxruntime==1.32.0
"$UV" cache clean >/dev/null 2>&1 || true
export HF_HOME="$WERK/hf" HF_HUB_DISABLE_TELEMETRY=1
"$WERK/venv/bin/python" - "$WERK" <<'PY'
import sys, os, torch, urllib.request
from huggingface_hub import snapshot_download
w = sys.argv[1]
print(snapshot_download("openbmb/VoxCPM2"))
print(snapshot_download("Systran/faster-whisper-large-v3"))
print(snapshot_download("jonatasgrosman/wav2vec2-large-xlsr-53-dutch", allow_patterns=["*.json", "pytorch_model.bin"], ignore_patterns=["language_model/*"]))      # legt de tekst op het geluid (Apache-2.0)
torch.hub.set_dir(w + "/torchhub"); torch.hub.load("tarepan/SpeechMOS:v1.2.0", "utmos22_strong", trust_repo=True)      # natuurlijkheid
from huggingface_hub import hf_hub_download
p = w + "/campplus.onnx"                                     # stemafdruk (CAM++, 3D-Speaker, Apache-2.0)
if not os.path.exists(p): os.symlink(hf_hub_download("FunAudioLLM/CosyVoice2-0.5B", "campplus.onnx"), p)
PY
echo "KLAAR: $WERK"
