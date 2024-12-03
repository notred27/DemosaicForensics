from diffusers import UNet2DConditionModel, DDIMScheduler
from diffusers import StableDiffusionPipeline
import torch
import numpy as np
from PIL import Image

# Load a pre-trained UNet model
unet = UNet2DConditionModel.from_pretrained("CompVis/stable-diffusion-v1-4", subfolder="unet")

# Load a DDIM scheduler
scheduler = DDIMScheduler.from_pretrained("CompVis/stable-diffusion-v1-4", subfolder="scheduler")

# Set the device (use GPU if available)
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
unet.to(device)

# Define image parameters
image_shape = (1, 3, 64, 64)  # Batch size 1, RGB images of size 64x64
timesteps = scheduler.num_train_timesteps
latents = torch.randn(image_shape).to(device)  # Random noise initialization

# Set up the DDIM scheduler
scheduler.set_timesteps(50)  # Use 50 timesteps for faster generation

# Reverse diffusion loop
for t in scheduler.timesteps:
    with torch.no_grad():
        # Predict noise residuals with UNet
        noise_pred = unet(latents, t).sample  # UNet predicts noise for timestep t
        
        # Perform DDIM update step
        latents = scheduler.step(noise_pred, t, latents).prev_sample

# Post-process and save the output image
latents = (latents.clamp(-1, 1) + 1) / 2  # Normalize to [0, 1]
latents = latents.permute(0, 2, 3, 1).cpu().numpy()[0]
output_image = Image.fromarray((latents * 255).astype(np.uint8))
output_image.save("generated_image.png")
