#!/usr/bin/env bash
set -euo pipefail

mkdir -p \
  /data/models/checkpoints/SDXL \
  /data/models/diffusion_models \
  /data/models/text_encoders \
  /data/models/vae \
  /data/models/loras/SDXL \
  /data/models/loras/Wan/2.2 \
  /data/models/loras/Wan \
  /data/models/controlnet \
  /data/models/upscale_models \
  /data/models/ultralytics/bbox \
  /data/models/sams \
  /data/models/SEEDVR2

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
  aria2c -c -x 8 -s 8 -k 1M --summary-interval=30 --console-log-level=notice --allow-overwrite=true -d "$dir" -o "$out" "$url" || {
    echo "!! failed $out"
    return 1
  }
}

echo "== core WAN 2.2 / WAN 2.1"
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_high_noise_14B_fp16.safetensors" \
  /data/models/diffusion_models wan2.2_t2v_high_noise_14B_fp16.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_low_noise_14B_fp16.safetensors" \
  /data/models/diffusion_models wan2.2_t2v_low_noise_14B_fp16.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
  /data/models/text_encoders umt5_xxl_fp8_e4m3fn_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" \
  /data/models/vae wan_2.1_vae.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/Wan21_T2V_14B_lightx2v_cfg_step_distill_lora_rank32.safetensors" \
  /data/models/loras/Wan Wan21_T2V_14B_lightx2v_cfg_step_distill_lora_rank32.safetensors

echo "== SDXL base helpers"
download "https://huggingface.co/tianweiy/DMD2/resolve/main/dmd2_sdxl_4step_lora_fp16.safetensors" \
  /data/models/loras/SDXL dmd2_sdxl_4step_lora_fp16.safetensors

echo "== FLUX / Kontext helpers used by some INSTARAW API workflows"
download "https://huggingface.co/Comfy-Org/flux1-kontext-dev_ComfyUI/resolve/main/split_files/diffusion_models/flux1-dev-kontext_fp8_scaled.safetensors" \
  /data/models/diffusion_models flux1-dev-kontext_fp8_scaled.safetensors
download "https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/clip_l.safetensors" \
  /data/models/text_encoders clip_l.safetensors
download "https://huggingface.co/comfyanonymous/flux_text_encoders/resolve/main/t5xxl_fp16.safetensors" \
  /data/models/text_encoders t5xxl_fp16.safetensors
download "https://huggingface.co/Comfy-Org/Lumina_Image_2.0_Repackaged/resolve/main/split_files/vae/ae.safetensors" \
  /data/models/vae flux_ae.safetensors

echo "== INSTARAW LoRAs"
download "https://huggingface.co/wavespeed/Instagirlv2.5/resolve/main/Instagirlv2.5-LOW.safetensors" \
  /data/models/loras Instagirlv2.5-LOW.safetensors
download "https://huggingface.co/Daverrrr75/Instareal/resolve/main/Instareal_high.safetensors" \
  /data/models/loras Instareal_high.safetensors
download "https://huggingface.co/Daverrrr75/Instareal/resolve/main/Instareal_low.safetensors" \
  /data/models/loras Instareal_low.safetensors
download "https://huggingface.co/Instara/kontext_big_breasts_and_butts/resolve/main/kontext_big_breasts_and_butts.safetensors" \
  /data/models/loras kontext_big_breasts_and_butts.safetensors || true

echo "== upscalers / detectors"
download "https://huggingface.co/Kim2091/UltraSharpV2/resolve/main/4x-UltraSharpV2.pth" \
  /data/models/upscale_models 4x-UltraSharpV2.pth
download "https://huggingface.co/uwg/upscaler/resolve/main/ESRGAN/4x_NMKD-Superscale-SP_178000_G.pth" \
  /data/models/upscale_models 4x_NMKD-Superscale-SP_178000_G.pt || true
download "https://huggingface.co/Bingsu/adetailer/resolve/main/face_yolov8m.pt" \
  /data/models/ultralytics/bbox face_yolov8m.pt
download "https://huggingface.co/Bingsu/adetailer/resolve/main/hand_yolov8s.pt" \
  /data/models/ultralytics/bbox hand_yolov8s.pt
download "https://huggingface.co/Bingsu/adetailer/resolve/main/feet_yolov8n.pt" \
  /data/models/ultralytics/bbox feet.pt || true
download "https://huggingface.co/Bingsu/adetailer/resolve/main/lips.pt" \
  /data/models/ultralytics/bbox lips_v1.pt || true
download "https://huggingface.co/ashllay/YOLO_Models/resolve/main/segm/CockAndBallYolo8x.pt" \
  /data/models/ultralytics/bbox CockAndBallYolo8x.pt || true
download "https://dl.fbaipublicfiles.com/segment_anything/sam_vit_b_01ec64.pth" \
  /data/models/sams sam_vit_b_01ec64.pt

echo "== SeedVR2 finalpass models"
download "https://huggingface.co/numz/SeedVR2_comfyUI/resolve/main/seedvr2_ema_7b_fp16.safetensors" \
  /data/models/SEEDVR2 seedvr2_ema_7b_fp16.safetensors
download "https://huggingface.co/camenduru/seedvr2/resolve/main/ema_vae_fp16.safetensors" \
  /data/models/SEEDVR2 ema_vae_fp16.safetensors

echo "== note"
echo "Z-Image bf16 files from Comfy-Org/Z-Image-ComfyUI currently return 401 without HF auth on this host, so zImage workflows may still need a HF token or workflow swap to GGUF."
df -h /data
find /data/models -maxdepth 3 -type f -printf "%s %p\n" | sort -nr | head -80
