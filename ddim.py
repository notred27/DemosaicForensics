from diffusers import StableDiffusionPipeline, DDIMScheduler

ddim = DDIMScheduler.from_config("runwayml/stable-diffusion-v1-5", subfolder="scheduler")
pipeline = StableDiffusionPipeline.from_pretrained("runwayml/stable-diffusion-v1-5", scheduler=ddim)

image = pipeline("An astronaut riding a horse.").images[0]
image.show()
image.save("astronaut_riding_a_horse.png")
# 6 minutes to generate an image


# from diffusers import StableDiffusionImg2ImgPipeline
# import torch
# from PIL import Image
# import requests
# from io import BytesIO

# # Load the pre-trained Stable Diffusion pipeline with img2img support
# pipe = StableDiffusionImg2ImgPipeline.from_pretrained("stabilityai/stable-diffusion-2-1-img2img", torch_dtype=torch.float16)
# pipe = pipe.to("cuda")  # Move the pipeline to GPU
# generated_image = pipe(prompt=prompt, init_image=base_image, strength=0.75).images[0]

# # Display the generated image
# generated_image.show()