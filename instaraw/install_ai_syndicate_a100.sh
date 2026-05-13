#!/usr/bin/env bash
set -uo pipefail

export DEBIAN_FRONTEND=noninteractive
LOG=/data/ai_syndicate_setup.log
exec > >(tee -a "$LOG") 2>&1

echo "===== AI Syndicate setup $(date -Is) ====="

apt-get update
apt-get install -y --no-install-recommends git curl ca-certificates aria2 ffmpeg rsync

mkdir -p \
  /data/custom_nodes \
  /data/models/diffusion_models \
  /data/models/text_encoders \
  /data/models/clip \
  /data/models/clip_vision \
  /data/models/vae \
  /data/models/loras \
  /data/models/controlnet \
  /data/models/diffusion_model_patches \
  /data/models/ultralytics/bbox \
  /data/models/sams \
  /data/models/sam2 \
  /data/models/detection \
  /data/workflows/AI_SYNDICATE

clone_or_update() {
  local url="$1"
  local dir="$2"
  local branch="${3:-}"
  cd /data/custom_nodes || exit 1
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
      git clone --depth 1 -b "$branch" "$url" "$dir" || echo "clone failed: $dir"
    else
      git clone --depth 1 "$url" "$dir" || echo "clone failed: $dir"
    fi
  fi
}

download() {
  local url="$1"
  local dir="$2"
  local out="$3"
  mkdir -p "$dir"
  if [ -s "$dir/$out" ]; then
    echo "== exists $dir/$out"
    return 0
  fi
  echo "== download $out"
  aria2c -c -x 8 -s 8 -k 1M --summary-interval=30 --console-log-level=notice --allow-overwrite=true -d "$dir" -o "$out" "$url" || echo "download failed: $out"
}

echo "== custom nodes"
clone_or_update https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite.git ComfyUI-VideoHelperSuite
clone_or_update https://github.com/chrisgoringe/cg-use-everywhere.git cg-use-everywhere
clone_or_update https://github.com/kijai/ComfyUI-WanVideoWrapper.git ComfyUI-WanVideoWrapper
clone_or_update https://github.com/kijai/ComfyUI-WanAnimatePreprocess.git ComfyUI-WanAnimatePreprocess
clone_or_update https://github.com/kijai/ComfyUI-segment-anything-2.git ComfyUI-segment-anything-2
clone_or_update https://github.com/kijai/ComfyUI-KJNodes.git ComfyUI-KJNodes
clone_or_update https://github.com/Fannovel16/ComfyUI-Frame-Interpolation.git ComfyUI-Frame-Interpolation
clone_or_update https://github.com/chflame163/ComfyUI_LayerStyle.git ComfyUI_LayerStyle
clone_or_update https://github.com/ltdrdata/ComfyUI-Impact-Pack.git ComfyUI-Impact-Pack
clone_or_update https://github.com/rgthree/rgthree-comfy.git rgthree-comfy
clone_or_update https://github.com/yolain/ComfyUI-Easy-Use.git ComfyUI-Easy-Use
clone_or_update https://github.com/Fannovel16/comfyui_controlnet_aux.git comfyui_controlnet_aux
clone_or_update https://github.com/city96/ComfyUI-GGUF.git ComfyUI-GGUF
clone_or_update https://github.com/cubiq/ComfyUI_essentials.git ComfyUI_essentials
clone_or_update https://github.com/ClownsharkBatwing/RES4LYF.git RES4LYF
clone_or_update https://github.com/Suzie1/ComfyUI_Comfyroll_CustomNodes.git ComfyUI_Comfyroll_CustomNodes
clone_or_update https://github.com/pythongosssss/ComfyUI-Custom-Scripts.git ComfyUI-Custom-Scripts
clone_or_update https://github.com/1038lab/ComfyUI-QwenVL.git ComfyUI-QwenVL
clone_or_update https://github.com/aining2022/ComfyUI_Swwan.git ComfyUI_Swwan
clone_or_update https://github.com/Pirog17000/Pirogs-Nodes.git Pirogs-Nodes

echo "== pip requirements"
for req in \
  ComfyUI-VideoHelperSuite/requirements.txt \
  ComfyUI-WanVideoWrapper/requirements.txt \
  ComfyUI-WanAnimatePreprocess/requirements.txt \
  ComfyUI-segment-anything-2/requirements.txt \
  ComfyUI-KJNodes/requirements.txt \
  ComfyUI-Frame-Interpolation/requirements.txt \
  ComfyUI_LayerStyle/requirements.txt \
  ComfyUI-Impact-Pack/requirements.txt \
  rgthree-comfy/requirements.txt \
  ComfyUI-Easy-Use/requirements.txt \
  comfyui_controlnet_aux/requirements.txt \
  ComfyUI-GGUF/requirements.txt \
  ComfyUI_essentials/requirements.txt \
  RES4LYF/requirements.txt \
  ComfyUI_Comfyroll_CustomNodes/requirements.txt \
  ComfyUI-Custom-Scripts/requirements.txt \
  ComfyUI-QwenVL/requirements.txt \
  ComfyUI_Swwan/requirements.txt \
  Pirogs-Nodes/requirements.txt; do
  if [ -f "/data/custom_nodes/$req" ]; then
    echo "== pip $req"
    /app/venv/bin/python -m pip install --no-cache-dir -r "/data/custom_nodes/$req" || echo "pip failed: $req"
  fi
done

/app/venv/bin/python -m pip install --no-cache-dir imageio-ffmpeg pyloudnorm onnx onnxruntime-gpu opencv-contrib-python-headless blend_modes mediapipe timm ultralytics huggingface_hub || true
/app/venv/bin/python -m pip install --no-cache-dir sageattention || true

echo "== models: Wan Animate / video"
download "https://huggingface.co/Kijai/WanVideo_comfy_fp8_scaled/resolve/main/Wan22Animate/Wan2_2-Animate-14B_fp8_scaled_e4m3fn_KJ_v2.safetensors" \
  /data/models/diffusion_models Wan2_2-Animate-14B_fp8_scaled_e4m3fn_KJ_v2.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
  /data/models/text_encoders umt5_xxl_fp8_e4m3fn_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" \
  /data/models/vae wan_2.1_vae.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/clip_vision/clip_vision_h.safetensors" \
  /data/models/clip_vision clip_vision_h.safetensors
download "https://huggingface.co/Wan-AI/Wan2.2-Animate-14B/resolve/main/process_checkpoint/det/yolov10m.onnx" \
  /data/models/detection yolov10m.onnx
download "https://huggingface.co/JunkyByte/easy_ViTPose/resolve/main/onnx/wholebody/vitpose-l-wholebody.onnx" \
  /data/models/detection vitpose-l-wholebody.onnx
download "https://huggingface.co/Kijai/sam2-safetensors/resolve/main/sam2.1_hiera_large.safetensors" \
  /data/models/sam2 sam2.1_hiera_large.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/Lightx2v/lightx2v_I2V_14B_480p_cfg_step_distill_rank256_bf16.safetensors" \
  /data/models/loras lightx2v_I2V_14B_480p_cfg_step_distill_rank256_bf16.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/loras/wan2.2_i2v_lightx2v_4steps_lora_v1_high_noise.safetensors" \
  /data/models/loras wan2.2_i2v_lightx2v_4steps_lora_v1_high_noise.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/Pusa/Wan21_PusaV1_LoRA_14B_rank512_bf16.safetensors" \
  /data/models/loras Wan21_PusaV1_LoRA_14B_rank512_bf16.safetensors
download "https://huggingface.co/alibaba-pai/Wan2.2-Fun-Reward-LoRAs/resolve/main/Wan2.2-Fun-A14B-InP-low-noise-HPS2.1.safetensors" \
  /data/models/loras Wan2.2-Fun-A14B-InP-low-noise-HPS2.1.safetensors

echo "== models: Z-Image"
download "https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/diffusion_models/z_image_turbo_bf16.safetensors" \
  /data/models/diffusion_models z_image_turbo_bf16.safetensors
download "https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/text_encoders/qwen_3_4b.safetensors" \
  /data/models/text_encoders qwen_3_4b.safetensors
download "https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors" \
  /data/models/vae ae.safetensors
download "https://huggingface.co/alibaba-pai/Z-Image-Turbo-Fun-Controlnet-Union-2.1/resolve/main/Z-Image-Turbo-Fun-Controlnet-Union-2.1.safetensors" \
  /data/models/diffusion_model_patches Z-Image-Turbo-Fun-Controlnet-Union-2.1.safetensors

echo "== missing custom LoRA marker"
if [ ! -s "/data/models/loras/kariu_000003000(1).safetensors" ]; then
  printf '%s\n' "Missing local/private LoRA: kariu_000003000(1).safetensors" > "/data/models/loras/kariu_000003000(1).MISSING.txt"
fi

echo "== restart ComfyUI"
pkill -f "main.py" || true
sleep 5

echo "== final status"
df -h /data
find /data/models -maxdepth 2 -type f -printf "%s %p\n" | sort -nr | head -120
echo "===== AI Syndicate setup done $(date -Is) ====="
