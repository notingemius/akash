class _VisualNoop:
    @classmethod
    def INPUT_TYPES(cls):
        return {"optional": {"text": ("STRING", {"default": "", "multiline": True})}}

    RETURN_TYPES = ()
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, text=""):
        return ()


class _PrimitiveBoolean:
    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {"value": ("BOOLEAN", {"default": True})}}

    RETURN_TYPES = ("BOOLEAN",)
    RETURN_NAMES = ("BOOLEAN",)
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, value=True):
        return (value,)


class _LiteralFloat:
    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {"Number": ("FLOAT", {"default": 1.0, "step": 0.1})}}

    RETURN_TYPES = ("FLOAT",)
    RETURN_NAMES = ("FLOAT",)
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, Number=1.0):
        return (float(Number),)


class _LiteralInt:
    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {"Number": ("INT", {"default": 1, "step": 1})}}

    RETURN_TYPES = ("INT",)
    RETURN_NAMES = ("INT",)
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, Number=1):
        return (int(Number),)


class _ImagePromptPassthrough:
    @classmethod
    def INPUT_TYPES(cls):
        return {
            "required": {
                "hair_description": ("STRING", {"default": "", "multiline": True}),
                "outfit_description": ("STRING", {"default": "", "multiline": True}),
                "hair_image_ref": ("IMAGE",),
                "outfit_image_ref": ("IMAGE",),
            }
        }

    RETURN_TYPES = ("STRING", "IMAGE", "IMAGE")
    RETURN_NAMES = ("STRING", "IMAGE", "IMAGE_1")
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, hair_description="", outfit_description="", hair_image_ref=None, outfit_image_ref=None):
        text = "\n".join(part for part in [hair_description, outfit_description] if part)
        return (text, hair_image_ref, outfit_image_ref)


class _ImageOnlyPassthrough:
    @classmethod
    def INPUT_TYPES(cls):
        return {
            "required": {
                "image": ("IMAGE",),
                "noise_seed": ("INT", {"default": 0}),
                "text": ("STRING", {"default": "", "multiline": True}),
                "steps": ("INT", {"default": 1}),
                "strength_model": ("FLOAT", {"default": 1.0, "step": 0.01}),
                "guidance": ("FLOAT", {"default": 1.0, "step": 0.01}),
            }
        }

    RETURN_TYPES = ("IMAGE",)
    RETURN_NAMES = ("IMAGE",)
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, image, noise_seed=0, text="", steps=1, strength_model=1.0, guidance=1.0):
        return (image,)


class _ImageMaskImagePassthrough:
    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {"image": ("IMAGE",), "mask": ("MASK",), "image_1": ("IMAGE",)}}

    RETURN_TYPES = ("IMAGE", "MASK", "IMAGE")
    RETURN_NAMES = ("image", "MASK", "image_1")
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, image, mask, image_1):
        return (image, mask, image_1)


class _DarkHubVideoToBase64Compat:
    @classmethod
    def INPUT_TYPES(cls):
        return {
            "required": {
                "images": ("IMAGE",),
                "format": (["auto", "mp4", "webm", "gif", "webp"], {"default": "auto"}),
                "fps": ("FLOAT", {"default": 24, "min": 1, "max": 120, "step": 1}),
                "quality": ("INT", {"default": 85, "min": 1, "max": 100}),
            },
            "optional": {
                "audio": ("AUDIO",),
                "loop": ("BOOLEAN", {"default": True}),
                "add_data_uri": ("BOOLEAN", {"default": False}),
                "auto_download": ("BOOLEAN", {"default": True}),
                "filename_prefix": ("STRING", {"default": "darkhub_media"}),
            },
        }

    RETURN_TYPES = ("STRING", "STRING", "INT")
    RETURN_NAMES = ("base64_string", "mime_type", "frame_count")
    FUNCTION = "run"
    CATEGORY = "compat/legacy-ui"

    def run(self, images, format="auto", fps=24, quality=85, audio=None, loop=True, add_data_uri=False, auto_download=True, filename_prefix="darkhub_media"):
        frame_count = len(images) if hasattr(images, "__len__") else 0
        return ("", "video/mp4", frame_count)


NODE_CLASS_MAPPINGS = {
    "Note": _VisualNoop,
    "MarkdownNote": _VisualNoop,
    "Label (rgthree)": _VisualNoop,
    "Fast Groups Bypasser (rgthree)": _VisualNoop,
    "PrimitiveNode": _PrimitiveBoolean,
    "Float": _LiteralFloat,
    "Int": _LiteralInt,
    "0a688515-af3f-4262-beaa-a6c312019f56": _ImagePromptPassthrough,
    "02c83ba6-a5a6-4933-a4b9-619ef219b85a": _ImageOnlyPassthrough,
    "c354fb01-11c3-4128-8200-520369433c00": _ImageMaskImagePassthrough,
    "DarkHubVideoToBase64": _DarkHubVideoToBase64Compat,
}

NODE_DISPLAY_NAME_MAPPINGS = {
    "Note": "Note (Legacy Compat)",
    "MarkdownNote": "Markdown Note (Legacy Compat)",
    "Label (rgthree)": "Label (rgthree Legacy Compat)",
    "Fast Groups Bypasser (rgthree)": "Fast Groups Bypasser (rgthree Legacy Compat)",
    "PrimitiveNode": "Primitive Boolean (Legacy Compat)",
    "Float": "Float (Legacy Compat)",
    "Int": "Int (Legacy Compat)",
    "0a688515-af3f-4262-beaa-a6c312019f56": "Image Prompt Passthrough (Legacy Compat)",
    "02c83ba6-a5a6-4933-a4b9-619ef219b85a": "Image Passthrough (Legacy Compat)",
    "c354fb01-11c3-4128-8200-520369433c00": "Image Mask Image Passthrough (Legacy Compat)",
    "DarkHubVideoToBase64": "DarkHub Video To Base64 (Legacy Compat)",
}
