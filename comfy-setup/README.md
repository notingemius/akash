# comfy-setup — ComfyUI deployment for INSTARAW/Darkhub/WAN2.2 workflows

This directory contains everything needed to redeploy ComfyUI on Akash with all custom nodes for the
INSTARAW 2.0, WAN2.2, Darkhub, and AI Syndicate workflows.

## What's in here

- `custom_nodes_bundled/` — Custom node packs that are **not on GitHub** (must be shipped with deployment):
  - `ComfyUI_INSTARAW` — INSTARAW 2.0 by Noguti (95 nodes: realistic noise, authenticity, branding, API integrations)
  - `ComfyUI-darkHUB-Seedream4.5` — Freepik Seedream v4.5 generate/edit
  - `ComfyUI_INSTARAW_Compat` — Compat shims for INSTARAW
  - `ComfyUI_Rgthree_Label_Compat` — Compat shims for rgthree labels
  - `ComfyUI_YANC_Compat` — Compat shims for YANC nodes
- `bundle.tgz` — Tarball of the above, hosted at the URL below
- `workflows/` — 17 workflow JSONs (INSTARAW v2.0, darkHUB SID/ZIT, WAN2.2 NSFW, AI Syndicate, Wan Animate God Mode)
- `workflows.tgz` — Tarball of all workflows

## Deployment flow

The SDL at `../instaraw/deploy_h100_full.yaml` fetches these tarballs at container startup:

- `BUNDLE_URL=https://bundle-host-bkjvookr.devinapps.com/bundle.tgz`
- `WORKFLOWS_URL=https://bundle-host-bkjvookr.devinapps.com/workflows.tgz`

To deploy a new H100 instance:

```bash
cd ../instaraw
CONSOLE_API_KEY="$AKASHI" DEPOSIT=10 node deploy_h100_full.js
```

This will:
1. POST the SDL to `console-api.akash.network/v1/deployments`
2. Wait for bids from H100 80Gi providers
3. Accept the cheapest bid from a preferred provider (US Washington H100, EU Amsterdam H100)
4. Create the lease via `/v1/leases`
5. Write `deployment-result-h100-full.json` with the lease id, provider, dseq, etc.

After 5–10 minutes, the container finishes:
- Installing 35+ custom node packs from GitHub
- Fetching INSTARAW + darkHUB Seedream bundle
- Installing all Python dependencies
- Starting ComfyUI on port 8188 (exposed as port 80 globally)

## What's NOT in the deployment (you provide separately)

- **Model checkpoints** (SDXL, WAN2.2, Flux, etc.) — need to be downloaded into `/data/models/` after deployment.
  See `../instaraw/install_godmode_nodes_h100.sh` for the model URL list.
- **API keys** (Grok, Nano Banana, Freepik Seedream, OpenAI) — set via the ComfyUI Manager Settings UI
  or by editing `~/.config/comfyui-instaraw/<key>.txt` once the container is up.

## SeedDream API replacement

The deployment provides **THREE** ways to use ByteDance Seedream / SeedDream:

1. **ComfyUI native ByteDance API nodes** (12 nodes registered):
   - `ByteDanceSeedreamNode` / `ByteDanceSeedreamNodeV2` — text-to-image
   - `ByteDanceImageNode` / `ByteDanceImageReferenceNode` — image-to-image / edit
   - `ByteDanceImageToVideoNode` / `ByteDanceTextToVideoNode` — video
   - `ByteDanceFirstLastFrameNode` / `ByteDance2FirstLastFrameNode` — keyframe interpolation
   - Requires a Comfy API key from the official Comfy Cloud platform.

2. **darkHUB Seedream 4.5** (Freepik-backed):
   - Single `DarkHubFreepikStudio` node with two modes: Generate / Edit
   - Up to 5 reference images for edit mode
   - Requires a Freepik API key.

3. **INSTARAW SeeDream prompt builder**:
   - `INSTARAW_SeeDreamPromptBuilder` — builds prompts in the Seedream prompting style

You can replace Grok/Nano Banana nodes in existing workflows with any of the above.
