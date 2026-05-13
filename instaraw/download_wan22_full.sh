#!/usr/bin/env bash
set -euo pipefail

mkdir -p /data/models/diffusion_models /data/models/text_encoders /data/models/vae /data/models/loras

download() {
  local url="$1"
  local dir="$2"
  local out="$3"
  if [ -s "$dir/$out" ]; then
    echo "== exists $dir/$out"
    return 0
  fi
  echo "== download $out"
  aria2c -c -x 8 -s 8 -k 1M --summary-interval=30 --console-log-level=notice --allow-overwrite=true -d "$dir" -o "$out" "$url"
}

download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_high_noise_14B_fp8_scaled.safetensors" \
  /data/models/diffusion_models wan2.2_t2v_high_noise_14B_fp8_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_low_noise_14B_fp8_scaled.safetensors" \
  /data/models/diffusion_models wan2.2_t2v_low_noise_14B_fp8_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
  /data/models/text_encoders umt5_xxl_fp8_e4m3fn_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" \
  /data/models/vae wan_2.1_vae.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/LoRAs/Wan22-Lightning/Wan22_A14B_T2V_LOW_Lightning_4steps_lora_250928_rank64_fp16.safetensors" \
  /data/models/loras Wan22_A14B_T2V_LOW_Lightning_4steps_lora_250928_rank64_fp16.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/LoRAs/Wan22-Lightning/Wan22_A14B_T2V_HIGH_Lightning_4steps_lora_250928_rank128_fp16.safetensors" \
  /data/models/loras Wan22_A14B_T2V_HIGH_Lightning_4steps_lora_250928_rank128_fp16.safetensors
download "https://huggingface.co/tianbugao/wan_i2v/resolve/main/loras/wan2.2_t2v_highnoise_sidemissionary_v1.0.safetensors" \
  /data/models/loras wan2.2_t2v_highnoise_sidemissionary_v1.0.safetensors
download "https://huggingface.co/tianbugao/wan_i2v/resolve/main/loras/wan2.2_t2v_lownoise_sidemissionary_v1.0.safetensors" \
  /data/models/loras wan2.2_t2v_lownoise_sidemissionary_v1.0.safetensors

df -h /data
find /data/models -maxdepth 2 -type f -printf "%s %p\n" | sort -nr | head -50
