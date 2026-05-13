#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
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
  /data/models/frame_interpolation \
  /data/workflows/Animator \
  /data/workflows/Synthid \
  /data/workflows/WAN22

clone_or_update() {
  local url="$1"
  local dir="$2"
  local branch="${3:-}"
  cd /data/custom_nodes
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
  aria2c -c -x 8 -s 8 -k 1M --summary-interval=30 --console-log-level=notice --allow-overwrite=true -d "$dir" -o "$out" "$url"
}

echo "== install custom nodes"
clone_or_update https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite.git ComfyUI-VideoHelperSuite
clone_or_update https://github.com/chrisgoringe/cg-use-everywhere.git cg-use-everywhere
clone_or_update https://github.com/kijai/ComfyUI-WanVideoWrapper.git ComfyUI-WanVideoWrapper
clone_or_update https://github.com/kijai/ComfyUI-WanAnimatePreprocess.git ComfyUI-WanAnimatePreprocess
clone_or_update https://github.com/kijai/ComfyUI-segment-anything-2.git ComfyUI-segment-anything-2
clone_or_update https://github.com/kijai/ComfyUI-KJNodes.git ComfyUI-KJNodes
clone_or_update https://github.com/ltdrdata/ComfyUI-Impact-Pack.git ComfyUI-Impact-Pack
clone_or_update https://github.com/rgthree/rgthree-comfy.git rgthree-comfy
clone_or_update https://github.com/yolain/ComfyUI-Easy-Use.git ComfyUI-Easy-Use
clone_or_update https://github.com/Fannovel16/comfyui_controlnet_aux.git comfyui_controlnet_aux
clone_or_update https://github.com/city96/ComfyUI-GGUF.git ComfyUI-GGUF
clone_or_update https://github.com/lquesada/ComfyUI-Inpaint-CropAndStitch.git ComfyUI-Inpaint-CropAndStitch
clone_or_update https://github.com/BadCafeCode/masquerade-nodes-comfyui.git masquerade-nodes-comfyui
clone_or_update https://github.com/evanspearman/ComfyMath.git ComfyMath
clone_or_update https://github.com/PGCRT/CRT-Nodes.git CRT-Nodes
clone_or_update https://github.com/cubiq/ComfyUI_essentials.git ComfyUI_essentials
clone_or_update https://github.com/ClownsharkBatwing/RES4LYF.git RES4LYF
clone_or_update https://github.com/00quebec/Synthid-Bypass.git Synthid-Bypass || true

echo "== install teskor utility nodes from HF snapshot"
/app/venv/bin/python -m pip install --no-cache-dir huggingface_hub || true
rm -rf /tmp/teskor_nodes
/app/venv/bin/python - <<'PY' || true
from huggingface_hub import snapshot_download
snapshot_download(
    repo_id="azze619/m1laturb0",
    repo_type="model",
    local_dir="/tmp/teskor_nodes",
    allow_patterns=["comfyui-teskors-utils/**", "comfyui-teskors-utils-main/**"],
)
PY
if [ -d /tmp/teskor_nodes/comfyui-teskors-utils ]; then
  rm -rf /data/custom_nodes/comfyui-teskors-utils
  cp -a /tmp/teskor_nodes/comfyui-teskors-utils /data/custom_nodes/comfyui-teskors-utils
elif [ -d /tmp/teskor_nodes/comfyui-teskors-utils-main ]; then
  rm -rf /data/custom_nodes/comfyui-teskors-utils-main
  cp -a /tmp/teskor_nodes/comfyui-teskors-utils-main /data/custom_nodes/comfyui-teskors-utils-main
fi

echo "== pip requirements"
for req in \
  ComfyUI-VideoHelperSuite/requirements.txt \
  ComfyUI-WanVideoWrapper/requirements.txt \
  ComfyUI-WanAnimatePreprocess/requirements.txt \
  ComfyUI-segment-anything-2/requirements.txt \
  ComfyUI-KJNodes/requirements.txt \
  ComfyUI-Impact-Pack/requirements.txt \
  rgthree-comfy/requirements.txt \
  ComfyUI-Easy-Use/requirements.txt \
  comfyui_controlnet_aux/requirements.txt \
  ComfyUI-GGUF/requirements.txt \
  ComfyUI-Inpaint-CropAndStitch/requirements.txt \
  masquerade-nodes-comfyui/requirements.txt \
  ComfyMath/requirements.txt \
  CRT-Nodes/requirements.txt \
  ComfyUI_essentials/requirements.txt \
  RES4LYF/requirements.txt \
  Synthid-Bypass/requirements.txt \
  comfyui-teskors-utils/requirements.txt \
  comfyui-teskors-utils-main/requirements.txt; do
  if [ -f "/data/custom_nodes/$req" ]; then
    echo "== pip $req"
    /app/venv/bin/python -m pip install --no-cache-dir -r "/data/custom_nodes/$req" || echo "pip failed: $req"
  fi
done

/app/venv/bin/python -m pip install --no-cache-dir imageio-ffmpeg pyloudnorm onnx onnxruntime-gpu opencv-contrib-python-headless blend_modes mediapipe || true
/app/venv/bin/python -m pip install --no-cache-dir sageattention || true

echo "== WAN / Animator models"
download "https://huggingface.co/Kijai/WanVideo_comfy_fp8_scaled/resolve/main/Wan22Animate/Wan2_2-Animate-14B_fp8_scaled_e4m3fn_KJ_v2.safetensors" \
  /data/models/diffusion_models Wan2_2-Animate-14B_fp8_scaled_e4m3fn_KJ_v2.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/Wan21_Uni3C_controlnet_fp16.safetensors" \
  /data/models/diffusion_models Wan21_Uni3C_controlnet_fp16.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" \
  /data/models/text_encoders umt5_xxl_fp8_e4m3fn_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" \
  /data/models/vae wan_2.1_vae.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/clip_vision/clip_vision_h.safetensors" \
  /data/models/clip_vision clip_vision_h.safetensors
download "https://huggingface.co/Wan-AI/Wan2.2-Animate-14B/resolve/main/process_checkpoint/det/yolov10m.onnx" \
  /data/models/detection yolov10m.onnx
download "https://huggingface.co/Kijai/vitpose_comfy/resolve/main/onnx/vitpose_h_wholebody_model.onnx" \
  /data/models/detection vitpose_h_wholebody_model.onnx
download "https://huggingface.co/Kijai/vitpose_comfy/resolve/main/onnx/vitpose_h_wholebody_data.bin" \
  /data/models/detection vitpose_h_wholebody_data.bin
download "https://huggingface.co/Kijai/sam2-safetensors/resolve/main/sam2.1_hiera_base_plus.safetensors" \
  /data/models/sam2 sam2.1_hiera_base_plus.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/Lightx2v/lightx2v_I2V_14B_480p_cfg_step_distill_rank256_bf16.safetensors" \
  /data/models/loras lightx2v_I2V_14B_480p_cfg_step_distill_rank256_bf16.safetensors
download "https://huggingface.co/lightx2v/Wan2.2-Lightning/resolve/main/Wan2.2-I2V-A14B-4steps-lora-rank64-Seko-V1/low_noise_model.safetensors" \
  /data/models/loras Wan2.2-I2V-A14B-4steps-lora-rank64-Seko-V1-low_noise_model.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/Pusa/Wan21_PusaV1_LoRA_14B_rank512_bf16.safetensors" \
  /data/models/loras Wan21_PusaV1_LoRA_14B_rank512_bf16.safetensors
download "https://huggingface.co/alibaba-pai/Wan2.2-Fun-Reward-LoRAs/resolve/main/Wan2.2-Fun-A14B-InP-low-noise-HPS2.1.safetensors" \
  /data/models/loras Wan2.2-Fun-A14B-InP-low-noise-HPS2.1.safetensors

echo "== WAN text-to-video models"
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_high_noise_14B_fp8_scaled.safetensors" \
  /data/models/diffusion_models wan2.2_t2v_high_noise_14B_fp8_scaled.safetensors
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/diffusion_models/wan2.2_t2v_low_noise_14B_fp8_scaled.safetensors" \
  /data/models/diffusion_models wan2.2_t2v_low_noise_14B_fp8_scaled.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/LoRAs/Wan22-Lightning/Wan22_A14B_T2V_LOW_Lightning_4steps_lora_250928_rank64_fp16.safetensors" \
  /data/models/loras Wan22_A14B_T2V_LOW_Lightning_4steps_lora_250928_rank64_fp16.safetensors
download "https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/LoRAs/Wan22-Lightning/Wan22_A14B_T2V_HIGH_Lightning_4steps_lora_250928_rank128_fp16.safetensors" \
  /data/models/loras Wan22_A14B_T2V_HIGH_Lightning_4steps_lora_250928_rank128_fp16.safetensors
download "https://huggingface.co/tianbugao/wan_i2v/resolve/main/loras/wan2.2_t2v_highnoise_sidemissionary_v1.0.safetensors" \
  /data/models/loras wan2.2_t2v_highnoise_sidemissionary_v1.0.safetensors
download "https://huggingface.co/tianbugao/wan_i2v/resolve/main/loras/wan2.2_t2v_lownoise_sidemissionary_v1.0.safetensors" \
  /data/models/loras wan2.2_t2v_lownoise_sidemissionary_v1.0.safetensors

echo "== Synthid/Qwen/Z-Image models"
download "https://huggingface.co/unsloth/Qwen-Image-2512-GGUF/resolve/main/qwen-image-2512-Q4_K_M.gguf" \
  /data/models/diffusion_models qwen-image-2512-Q4_K_M.gguf
download "https://huggingface.co/jayn7/Z-Image-Turbo-GGUF/resolve/main/z_image_turbo-Q4_K_M.gguf" \
  /data/models/diffusion_models z_image_turbo-Q4_K_M.gguf
download "https://huggingface.co/unsloth/Qwen2.5-VL-7B-Instruct-GGUF/resolve/main/Qwen2.5-VL-7B-Instruct-Q4_K_M.gguf" \
  /data/models/clip Qwen2.5-VL-7B-Instruct-Q4_K_M.gguf
download "https://huggingface.co/worstplayer/Z-Image_Qwen_3_4b_text_encoder_GGUF/resolve/main/Qwen_3_4b-imatrix-IQ4_XS.gguf" \
  /data/models/clip Qwen_3_4b-imatrix-IQ4_XS.gguf
download "https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/vae/qwen_image_vae.safetensors" \
  /data/models/vae qwen_image_vae.safetensors
download "https://huggingface.co/Comfy-Org/Z-Image-ComfyUI/resolve/main/split_files/vae/ae.safetensors" \
  /data/models/vae ae.safetensors
download "https://huggingface.co/Comfy-Org/Qwen-Image-DiffSynth-ControlNets/resolve/main/split_files/model_patches/qwen_image_canny_diffsynth_controlnet.safetensors" \
  /data/models/diffusion_model_patches qwen_image_canny_diffsynth_controlnet.safetensors
download "https://huggingface.co/lightx2v/Qwen-Image-2512-Lightning/resolve/main/Qwen-Image-2512-Lightning-4steps-V1.0-fp32.safetensors" \
  /data/models/loras Qwen-Image-2512-Lightning-4steps-V1.0-fp32.safetensors
download "https://huggingface.co/Bingsu/adetailer/resolve/main/face_yolov8n.pt" \
  /data/models/ultralytics/bbox yolov8n-face.pt
download "https://dl.fbaipublicfiles.com/segment_anything/sam_vit_b_01ec64.pth" \
  /data/models/sams sam_vit_b_01ec64.pth

echo "== final status"
df -h /data
find /data/models -maxdepth 2 -type f -printf "%s %p\n" | sort -nr | head -80
