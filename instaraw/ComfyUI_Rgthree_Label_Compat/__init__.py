class RgthreeLabelCompat:
    """Backend placeholder for rgthree's frontend-only Label node."""

    @classmethod
    def INPUT_TYPES(cls):
        return {"required": {}}

    RETURN_TYPES = ()
    FUNCTION = "noop"
    CATEGORY = "rgthree/compat"

    def noop(self):
        return ()


NODE_CLASS_MAPPINGS = {
    "Label (rgthree)": RgthreeLabelCompat,
}

NODE_DISPLAY_NAME_MAPPINGS = {
    "Label (rgthree)": "Label (rgthree)",
}
