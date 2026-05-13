import os
from pathlib import Path

import folder_paths
import numpy as np
from PIL import Image


class YANCSaveImageWEBP:
    @classmethod
    def INPUT_TYPES(cls):
        return {
            "required": {
                "images": ("IMAGE",),
                "path": ("STRING", {"default": "output"}),
                "filename_prefix": ("STRING", {"default": "ComfyUI"}),
                "overwrite": ("BOOLEAN", {"default": False}),
                "quality": ("INT", {"default": 100, "min": 1, "max": 100}),
            }
        }

    RETURN_TYPES = ()
    FUNCTION = "save_images"
    OUTPUT_NODE = True
    CATEGORY = "YANC/compat"

    def save_images(self, images, path="output", filename_prefix="ComfyUI", overwrite=False, quality=100):
        output_dir = Path(folder_paths.get_output_directory())
        subdir = "" if path in ("", "output", None) else str(path).strip("/\\")
        target_dir = output_dir / subdir
        target_dir.mkdir(parents=True, exist_ok=True)

        results = []
        for index, image in enumerate(images):
            arr = 255.0 * image.cpu().numpy()
            img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))
            stem = filename_prefix or "ComfyUI"
            name = f"{stem}.webp" if overwrite and len(images) == 1 else f"{stem}_{index:05}.webp"
            out = target_dir / name
            if out.exists() and not overwrite:
                counter = 1
                while True:
                    candidate = target_dir / f"{stem}_{index:05}_{counter:03}.webp"
                    if not candidate.exists():
                        out = candidate
                        break
                    counter += 1
            img.save(out, "WEBP", quality=int(quality), lossless=quality >= 100)
            results.append({"filename": out.name, "subfolder": subdir, "type": "output"})
        return {"ui": {"images": results}}


NODE_CLASS_MAPPINGS = {
    "YANC.SaveImageWEBP": YANCSaveImageWEBP,
}

NODE_DISPLAY_NAME_MAPPINGS = {
    "YANC.SaveImageWEBP": "YANC Save Image WEBP",
}
