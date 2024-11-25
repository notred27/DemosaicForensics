from transformers import CLIPTokenizer, CLIPTextModel
from diffusers import AutoencoderKL, DDIMScheduler, StableDiffusionPipeline
import torch
import numpy as np


# Load the VAE
vae = AutoencoderKL.from_pretrained("CompVis/stable-diffusion-v1-4", subfolder="vae").cuda()

# Load the text encoder and tokenizer
tokenizer = CLIPTokenizer.from_pretrained("openai/clip-vit-large-patch14")
text_encoder = CLIPTextModel.from_pretrained("openai/clip-vit-large-patch14").cuda()

# Load the DDIM scheduler
scheduler = DDIMScheduler.from_pretrained("CompVis/stable-diffusion-v1-4", subfolder="scheduler")

from PIL import Image
from torchvision import transforms

# Preprocess the image
image = Image.open("example.jpg").convert("RGB")
preprocess = transforms.Compose([
    transforms.Resize((512, 512)),
    transforms.ToTensor(),
    transforms.Normalize([0.5], [0.5])  # Normalize to [-1, 1]
])
image_tensor = preprocess(image).unsqueeze(0).cuda()


# Encode the image to latent representation
with torch.no_grad():
    latent_z0 = vae.encode(image_tensor).latent_dist.sample() * 0.18215  # Scaling factor


# Tokenize reversed text embedding
adversarial_prompt = "A detailed description of the image with adversarial guidance"
text_input = tokenizer(adversarial_prompt, return_tensors="pt", padding=True, truncation=True).to("cuda")

with torch.no_grad():
    prompt_embedding = text_encoder(**text_input).last_hidden_state


timesteps = torch.tensor([5]).cuda()  # Example timestep; adjust based on the schedule

# Add noise to the latent representation
with torch.no_grad():
    noise = torch.randn_like(latent_z0)
    noisy_latent = scheduler.add_noise(latent_z0, noise, timesteps)



# Define a denoising function
def ddim_denoising(latent, timesteps, scheduler, embedding):
    for t in timesteps.flip(0):  # Reverse through timesteps
        latent = scheduler.step(
            model_output=latent,  # Use your UNet model's output here
            timestep=t,
            sample=latent,
            guidance_scale=7.5,  # Adjust guidance strength
            prompt_embedding=embedding  # Pass prompt embedding
        )["prev_sample"]
    return latent

# Example usage
denoised_latent = ddim_denoising(noisy_latent, timesteps, scheduler, prompt_embedding)


with torch.no_grad():
    reconstructed_image = vae.decode(denoised_latent / 0.18215).sample()


# Convert tensor to image
reconstructed_image = (reconstructed_image.clamp(-1, 1) + 1) / 2  # Scale to [0, 1]
reconstructed_image = reconstructed_image.cpu().permute(0, 2, 3, 1).numpy()



# Compare this image to the original
# Convert to a PIL image
reconstructed_pil = Image.fromarray((reconstructed_image[0] * 255).astype(np.uint8))


reconstructed_pil.save("reconstructed_image.jpg")
reconstructed_pil.show()



