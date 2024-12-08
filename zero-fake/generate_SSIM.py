import torch
import requests
import torch.nn as nn
import torch.nn.functional as F
from PIL import Image
from io import BytesIO
from tqdm.auto import tqdm
from matplotlib import pyplot as plt
from torchvision import transforms as tfms
from diffusers import StableDiffusionPipeline, DDIMScheduler
import numpy as np
from skimage.metrics import structural_similarity as ssim


# Useful function for later
def load_image(path, size=None):
    # response = requests.get(url, timeout=0.2)
    img = Image.open(path).convert("RGB")
    if size is not None:
        img = img.resize(size)
    return img

device = torch.device("cuda" if torch.cuda.is_available() else "cpu")

# Load a pipeline
pipe = StableDiffusionPipeline.from_pretrained("runwayml/stable-diffusion-v1-5").to(device)
# Set up a DDIM scheduler
pipe.scheduler = DDIMScheduler.from_config(pipe.scheduler.config)


## Compute DDIM inversion from starting latents to get z_0
@torch.no_grad()
def invert(
    start_latents,
    text_embeddings,
    guidance_scale=3.5,
    num_inference_steps=20,
    do_classifier_free_guidance=True,
    device=device,
  ):

    # Latents are now the specified start latents
    latents = start_latents.clone()

    # We'll keep a list of the inverted latents as the process goes on
    intermediate_latents = []

    # Set num inference steps
    pipe.scheduler.set_timesteps(num_inference_steps, device=device)

    # Reversed timesteps <<<<<<<<<<<<<<<<<<<<
    timesteps = reversed(pipe.scheduler.timesteps)

    for i in tqdm(range(1, num_inference_steps), total=num_inference_steps - 1):

        # We'll skip the final iteration
        if i >= num_inference_steps - 1:
            continue

        t = timesteps[i]

        # Expand the latents if we are doing classifier free guidance
        latent_model_input = torch.cat([latents] * 2) if do_classifier_free_guidance else latents
        latent_model_input = pipe.scheduler.scale_model_input(latent_model_input, t)

        # Predict the noise residual
        noise_pred = pipe.unet(latent_model_input, t, encoder_hidden_states=text_embeddings).sample

        # Perform guidance
        if do_classifier_free_guidance:
            noise_pred_uncond, noise_pred_text = noise_pred.chunk(2)
            noise_pred = noise_pred_uncond + guidance_scale * (noise_pred_text - noise_pred_uncond)

        current_t = max(0, t.item() - (1000 // num_inference_steps))  # t
        next_t = t  # min(999, t.item() + (1000//num_inference_steps)) # t+1
        alpha_t = pipe.scheduler.alphas_cumprod[current_t]
        alpha_t_next = pipe.scheduler.alphas_cumprod[next_t]

        # Inverted update step (re-arranging the update step to get x(t) (new latents) as a function of x(t-1) (current latents)
        latents = (latents - (1 - alpha_t).sqrt() * noise_pred) * (alpha_t_next.sqrt() / alpha_t.sqrt()) + (
            1 - alpha_t_next
        ).sqrt() * noise_pred

        # Store
        intermediate_latents.append(latents)

    return torch.cat(intermediate_latents)


# Sample function (regular DDIM)
@torch.no_grad()
def sample(
    text_embeddings,
    start_step=0,
    start_latents=None,
    guidance_scale=3.5,
    num_inference_steps=30,
    do_classifier_free_guidance=True,
    device=device,
):

    # Set num inference steps
    pipe.scheduler.set_timesteps(num_inference_steps, device=device)

    # Create a random starting point if we don't have one already
    if start_latents is None:
        start_latents = torch.randn(1, 4, 64, 64, device=device)
        start_latents *= pipe.scheduler.init_noise_sigma

    latents = start_latents.clone()

    for i in tqdm(range(start_step, num_inference_steps)):

        t = pipe.scheduler.timesteps[i]

        # Expand the latents if we are doing classifier free guidance
        latent_model_input = torch.cat([latents] * 2) if do_classifier_free_guidance else latents
        latent_model_input = pipe.scheduler.scale_model_input(latent_model_input, t)

        # Predict the noise residual
        noise_pred = pipe.unet(latent_model_input, t, encoder_hidden_states=text_embeddings).sample

        # Perform guidance
        if do_classifier_free_guidance:
            noise_pred_uncond, noise_pred_text = noise_pred.chunk(2)
            noise_pred = noise_pred_uncond + guidance_scale * (noise_pred_text - noise_pred_uncond)

        # Update step:
        latents = pipe.scheduler.step(noise_pred, t, latents).prev_sample

    # Post-processing
    images = pipe.decode_latents(latents)
    images = pipe.numpy_to_pil(images)

    return images




def compute_zs_ssim(img_pth, adversarial_prompt, inference_steps = 50, start_step = 20):
    '''
    Inference steps: number of steps to encode latents, 
    start step: starting step/time for DDIM reconstruction
    '''
    # Load the image
    input_image = load_image(img_pth, size=(512, 512))

    # Encode prompt
    text_embeddings = pipe._encode_prompt(adversarial_prompt, device, 1, True, "")

    # Encode image with VAE
    with torch.no_grad():
        latent = pipe.vae.encode(tfms.functional.to_tensor(input_image).unsqueeze(0).to(device) * 2 - 1)

    # Apply predefined offset to latent noise
    l = 0.18215 * latent.latent_dist.sample()

    # Compute latents up to a time step
    inverted_latents = invert(l, text_embeddings, num_inference_steps=inference_steps)

    with torch.no_grad():
        im = pipe.decode_latents(inverted_latents[-1].unsqueeze(0))

    # Save Latents:
    # pipe.numpy_to_pil(im)[0].save("latent.jpg")

    # Reconstruct the image from latent noise
    reconstructed = sample(text_embeddings,
        start_latents=inverted_latents[-(start_step + 1)][None],
        start_step=start_step,
        num_inference_steps=inference_steps,
    )[0]

    # Save reconstructed image:
    reconstructed.save("adversarial_reconstruct.jpg")

    # Convert images to grayscale if needed (SSIM is often computed on grayscale images)
    image1_gray = np.dot(np.array(input_image)[...,:3], [0.2989, 0.5870, 0.1140])  # Grayscale conversion formula
    image2_gray = np.dot(np.array(reconstructed)[...,:3], [0.2989, 0.5870, 0.1140])

    # Compute SSIM
    ssim_score, _ = ssim(image1_gray, image2_gray, full=True, data_range=255)

    return ssim_score



ssim = compute_zs_ssim("/content/67ac9f3e-eda5-5b3b-995d-8564a4ba31ec.jpg", "a tree holding a business card with a lot of paint", 40, 20)
print(f"SSIM score: {ssim}")

