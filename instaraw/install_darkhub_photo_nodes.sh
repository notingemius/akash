set -euxo pipefail
PY=/app/venv/bin/python
CN=/data/custom_nodes
cd "$CN"
clone_or_update() {
  url="$1"; dir="$2"; branch="${3:-}"
  if [ ! -d "$CN/$dir/.git" ]; then
    rm -rf "$CN/$dir"
    if [ -n "$branch" ]; then git clone --depth 1 -b "$branch" "$url" "$CN/$dir"; else git clone --depth 1 "$url" "$CN/$dir"; fi
  else
    git -C "$CN/$dir" fetch --depth 1 origin || true
    git -C "$CN/$dir" pull --ff-only || true
  fi
}
clone_or_update https://github.com/rgthree/rgthree-comfy.git rgthree-comfy
clone_or_update https://github.com/ltdrdata/ComfyUI-Impact-Pack.git ComfyUI-Impact-Pack
clone_or_update https://github.com/ltdrdata/ComfyUI-Impact-Subpack.git ComfyUI-Impact-Subpack
clone_or_update https://github.com/chflame163/ComfyUI_LayerStyle.git ComfyUI_LayerStyle || true
clone_or_update https://github.com/yolain/ComfyUI-Easy-Use.git ComfyUI-Easy-Use
clone_or_update https://github.com/cubiq/ComfyUI_essentials.git ComfyUI_essentials
clone_or_update https://github.com/lihaoyun6/ComfyUI-SeedVR2_VideoUpscaler.git ComfyUI-SeedVR2_VideoUpscaler
clone_or_update https://github.com/flowtyone/ComfyUI-YANC.git ComfyUI-YANC || true
# fallback likely YANC repo names if above fails are harmless
clone_or_update https://github.com/M1kep/ComfyLiterals.git ComfyLiterals || true
for d in "$CN"/*; do
  if [ -f "$d/requirements.txt" ]; then
    echo "Installing requirements for $(basename "$d")"
    $PY -m pip install --no-cache-dir -r "$d/requirements.txt" || true
  fi
done
$PY -m pip install --no-cache-dir requests ultralytics segment-anything opencv-python-headless insightface onnxruntime-gpu gguf || true
mkdir -p /data/models/diffusion_models /data/models/text_encoders /data/models/vae /data/models/loras /data/models/ultralytics/bbox /data/models/sams /data/models/unet_gguf /data/models/SEEDVR2
