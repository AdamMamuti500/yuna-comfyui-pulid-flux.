FROM runpod/worker-comfyui:5.8.5-flux1-dev-fp8

WORKDIR /comfyui

# PuLID imports insightface at module load time even when we use the FaceNet
# loader, so keep build tools in the image to make wheel installs reliable.
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    ninja-build \
    python3.12-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/lldacing/ComfyUI_PuLID_Flux_ll.git custom_nodes/ComfyUI_PuLID_Flux_ll \
    && cd custom_nodes/ComfyUI_PuLID_Flux_ll \
    && uv pip install -r requirements.txt \
    && uv pip install facenet-pytorch --no-deps

RUN python3 - <<'PY'
from pathlib import Path
import re

path = Path("/comfyui/custom_nodes/ComfyUI_PuLID_Flux_ll/PulidFluxHook.py")
text = path.read_text()

patched = re.sub(
    r"(attn_mask:\s*Tensor\s*=\s*None,\s*)\)\s*->\s*Tensor:",
    r"\1**kwargs,\n) -> Tensor:",
    text,
    count=1,
)

if patched == text:
    raise SystemExit("Could not patch PulidFluxHook.py for current ComfyUI forward signature")

path.write_text(patched)
PY

RUN mkdir -p \
    /comfyui/models/pulid \
    /comfyui/models/clip \
    /comfyui/models/facexlib \
    /comfyui/models/insightface/models/antelopev2 \
    /root/.cache/torch/checkpoints \
    /comfyui/input

RUN wget -q -O /comfyui/models/pulid/pulid_flux_v0.9.1.safetensors \
    "https://huggingface.co/guozinan/PuLID/resolve/main/pulid_flux_v0.9.1.safetensors?download=true" \
    && wget -q -O /comfyui/models/clip/EVA02_CLIP_L_336_psz14_s6B.pt \
    "https://huggingface.co/QuanSun/EVA-CLIP/resolve/main/EVA02_CLIP_L_336_psz14_s6B.pt?download=true" \
    && wget -q -O /root/.cache/torch/checkpoints/20180402-114759-vggface2.pt \
    "https://github.com/timesler/facenet-pytorch/releases/download/v2.2.9/20180402-114759-vggface2.pt"

