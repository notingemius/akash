#!/usr/bin/env bash
set -euo pipefail

urls=(
  https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_high_noise_14B_fp16.safetensors
  https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_low_noise_14B_fp16.safetensors
  https://huggingface.co/Comfy-Org/Z-Image-ComfyUI/resolve/main/split_files/diffusion_models/z_image_turbo_bf16.safetensors
  https://huggingface.co/Comfy-Org/Z-Image-ComfyUI/resolve/main/split_files/text_encoders/qwen_3_4b.safetensors
  https://huggingface.co/Comfy-Org/Z-Image-ComfyUI/resolve/main/split_files/vae/ae.safetensors
  https://huggingface.co/tianweiy/DMD2/resolve/main/dmd2_sdxl_4step_lora_fp16.safetensors
  https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors
  https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors
  https://huggingface.co/Comfy-Org/flux1-kontext-dev_ComfyUI/resolve/main/split_files/diffusion_models/flux1-dev-kontext_fp8_scaled.safetensors
  https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/clip_l.safetensors
  https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/t5xxl_fp16.safetensors
)

for url in "${urls[@]}"; do
  code=$(curl -L -I -s -o /dev/null -w '%{http_code}' "$url" || true)
  echo "$code $url"
done
