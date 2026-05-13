#!/usr/bin/env bash
set -uo pipefail

cd /data/custom_nodes

clone_or_update() {
  local url="$1"
  local dir="$2"
  local branch="${3:-}"
  if [ -d "$dir/.git" ]; then
    echo "== update $dir"
    git -C "$dir" fetch --depth 1 origin || true
    if [ -n "$branch" ]; then
      git -C "$dir" reset --hard "origin/$branch" || true
    else
      git -C "$dir" pull --ff-only || true
    fi
  else
    echo "== clone $dir"
    if [ -n "$branch" ]; then
      git clone --depth 1 -b "$branch" "$url" "$dir"
    else
      git clone --depth 1 "$url" "$dir"
    fi
  fi
}

clone_or_update https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite.git ComfyUI-VideoHelperSuite
clone_or_update https://github.com/chrisgoringe/cg-use-everywhere.git cg-use-everywhere
clone_or_update https://github.com/kijai/ComfyUI-WanVideoWrapper.git ComfyUI-WanVideoWrapper
clone_or_update https://github.com/kijai/ComfyUI-WanAnimatePreprocess.git ComfyUI-WanAnimatePreprocess
clone_or_update https://github.com/kijai/ComfyUI-segment-anything-2.git ComfyUI-segment-anything-2
clone_or_update https://github.com/Fannovel16/ComfyUI-Frame-Interpolation.git ComfyUI-Frame-Interpolation
clone_or_update https://github.com/chflame163/ComfyUI_LayerStyle.git ComfyUI_LayerStyle
clone_or_update https://github.com/spinagon/ComfyUI_SavingVideoWithAlpha.git SaveVideoRGBA
clone_or_update https://github.com/city96/ComfyUI-GGUF.git ComfyUI-GGUF
clone_or_update https://github.com/kijai/ComfyUI-KJNodes.git ComfyUI-KJNodes
clone_or_update https://github.com/ltdrdata/ComfyUI-Impact-Pack.git ComfyUI-Impact-Pack
clone_or_update https://github.com/rgthree/rgthree-comfy.git rgthree-comfy
clone_or_update https://github.com/yolain/ComfyUI-Easy-Use.git ComfyUI-Easy-Use
clone_or_update https://github.com/WASasquatch/was-node-suite-comfyui.git was-node-suite-comfyui
clone_or_update https://github.com/Fannovel16/comfyui_controlnet_aux.git comfyui_controlnet_aux

for req in \
  ComfyUI-VideoHelperSuite/requirements.txt \
  ComfyUI-WanVideoWrapper/requirements.txt \
  ComfyUI-WanAnimatePreprocess/requirements.txt \
  ComfyUI-segment-anything-2/requirements.txt \
  ComfyUI-Frame-Interpolation/requirements.txt \
  ComfyUI_LayerStyle/requirements.txt \
  ComfyUI-GGUF/requirements.txt \
  ComfyUI-KJNodes/requirements.txt \
  ComfyUI-Impact-Pack/requirements.txt \
  rgthree-comfy/requirements.txt \
  ComfyUI-Easy-Use/requirements.txt \
  was-node-suite-comfyui/requirements.txt \
  comfyui_controlnet_aux/requirements.txt; do
  if [ -f "/data/custom_nodes/$req" ]; then
    echo "== pip $req"
    /app/venv/bin/python -m pip install --no-cache-dir -r "/data/custom_nodes/$req" || echo "pip failed: $req"
  fi
done

/app/venv/bin/python -m pip install --no-cache-dir imageio-ffmpeg pyloudnorm onnx blend_modes opencv-contrib-python-headless || true
