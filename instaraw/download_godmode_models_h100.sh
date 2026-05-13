#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y --no-install-recommends aria2

mkdir -p \
  /data/models/diffusion_models \
  /data/models/text_encoders \
  /data/models/vae \
  /data/models/clip_vision \
  /data/models/loras \
  /data/models/detection \
  /data/models/sam2 \
  /data/models/upscale_models \
  /data/models/frame_interpolation

download() {
  local url="$1"
  local dir="$2"
  local out="$3"
  if [ -s "$dir/$out" ]; then
    echo "== exists $dir/$out"
    return 0
  fi
  echo "== download $out"
  aria2c -c -x 8 -s 8 -k 1M --summary-interval=30 --console-log-level=warn -d "$dir" -o "$out" "$url"
}

download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_animate_14B_bf16.safetensors" \
  /data/models/diffusion_models wan2.2_animate_14B_bf16.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_low_noise_14B_fp16.safetensors" \
  /data/models/diffusion_models wan2.2_t2v_low_noise_14B_fp16.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
  /data/models/text_encoders umt5_xxl_fp8_e4m3fn_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" \
  /data/models/vae wan_2.1_vae.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/clip_vision/clip_vision_h.safetensors" \
  /data/models/clip_vision clip_vision_h.safetensors
download "https://huggingface.co/dci05049/i2v_lightx2v_low_noise_model.safetensors/resolve/main/i2v_lightx2v_low_noise_model.safetensors" \
  /data/models/loras i2v_lightx2v_low_noise_model.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/loras/wan2.2_animate_14B_relight_lora_bf16.safetensors" \
  /data/models/loras wan2.2_animate_14B_relight_lora_bf16.safetensors
download "https://huggingface.co/Wan-AI/Wan2.2-Animate-14B/resolve/main/process_checkpoint/det/yolov10m.onnx" \
  /data/models/detection yolov10m.onnx
download "https://huggingface.co/Kijai/vitpose_comfy/resolve/main/onnx/vitpose_h_wholebody_model.onnx" \
  /data/models/detection vitpose_h_wholebody_model.onnx
download "https://huggingface.co/Kijai/vitpose_comfy/resolve/main/onnx/vitpose_h_wholebody_data.bin" \
  /data/models/detection vitpose_h_wholebody_data.bin
download "https://huggingface.co/Kijai/sam2-safetensors/resolve/main/sam2.1_hiera_base_plus.safetensors" \
  /data/models/sam2 sam2.1_hiera_base_plus.safetensors

# Frame Interpolation node also scans its own ckpts directory.
mkdir -p /data/custom_nodes/ComfyUI-Frame-Interpolation/ckpts/rife
if [ ! -s /data/custom_nodes/ComfyUI-Frame-Interpolation/ckpts/rife/rife49.pth ]; then
  cp /data/custom_nodes/ComfyUI-Frame-Interpolation/ckpts/rife/rife49.pth /data/models/frame_interpolation/rife49.pth 2>/dev/null || true
fi

df -h /data
find /data/models -maxdepth 2 -type f -printf "%s %p\n" | sort -nr | head -30
