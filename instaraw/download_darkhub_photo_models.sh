set -euxo pipefail
PY=/app/venv/bin/python
$PY -m pip install --no-cache-dir -U "huggingface_hub[cli]"
HF=/app/venv/bin/hf
mkdir -p /data/models/diffusion_models /data/models/text_encoders /data/models/vae /data/models/loras /data/models/ultralytics/bbox /data/models/sams /data/models/SEEDVR2 /data/models/unet_gguf
# Z-Image Turbo public ComfyUI split files
$HF download Comfy-Org/z_image_turbo split_files/diffusion_models/z_image_turbo_bf16.safetensors --local-dir /data/models --local-dir-use-symlinks False || true
$HF download Comfy-Org/z_image_turbo split_files/text_encoders/qwen_3_4b.safetensors --local-dir /data/models --local-dir-use-symlinks False || true
$HF download Comfy-Org/z_image_turbo split_files/vae/ae.safetensors --local-dir /data/models --local-dir-use-symlinks False || true
# Flatten from split_files into ComfyUI model folders if hf kept tree
[ -f /data/models/split_files/diffusion_models/z_image_turbo_bf16.safetensors ] && mv -f /data/models/split_files/diffusion_models/z_image_turbo_bf16.safetensors /data/models/diffusion_models/z_image_turbo_bf16.safetensors
[ -f /data/models/split_files/text_encoders/qwen_3_4b.safetensors ] && mv -f /data/models/split_files/text_encoders/qwen_3_4b.safetensors /data/models/text_encoders/qwen_3_4b.safetensors
[ -f /data/models/split_files/vae/ae.safetensors ] && mv -f /data/models/split_files/vae/ae.safetensors /data/models/vae/ae.safetensors
rm -rf /data/models/split_files
# Face detector, SAM
$HF download Bingsu/adetailer face_yolov9c.pt --local-dir /data/models/ultralytics/bbox --local-dir-use-symlinks False || true
curl -L --retry 3 -o /data/models/sams/sam_vit_b_01ec64.pth https://dl.fbaipublicfiles.com/segment_anything/sam_vit_b_01ec64.pth || true
# SeedVR2 GGUF and VAE
$HF download hk6668/SeedVR2-GGUF seedvr2_ema_7b-Q8_K_M.gguf --local-dir /data/models/SEEDVR2 --local-dir-use-symlinks False || true
$HF download hk6668/SeedVR2-GGUF ema_vae_fp16.safetensors --local-dir /data/models/SEEDVR2 --local-dir-use-symlinks False || true
# Some SeedVR2 nodes scan unet_gguf too
ln -sf /data/models/SEEDVR2/seedvr2_ema_7b-Q8_K_M.gguf /data/models/unet_gguf/seedvr2_ema_7b-Q8_K_M.gguf || true
ln -sf /data/models/SEEDVR2/ema_vae_fp16.safetensors /data/models/vae/ema_vae_fp16.safetensors || true
# Missing private/person LoRA: create marker, do not fake it
if [ ! -f /data/models/loras/KiraeKoZimage.safetensors ]; then
  echo 'KiraeKoZimage.safetensors was referenced by workflow but not found in public sources.' > /data/models/loras/KiraeKoZimage.MISSING.txt
fi
find /data/models -maxdepth 3 -type f \( -name '*.safetensors' -o -name '*.pt' -o -name '*.pth' -o -name '*.gguf' -o -name '*.txt' \) -printf '%p %s\n' | sort
