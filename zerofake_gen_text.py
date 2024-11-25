from transformers import BlipProcessor, BlipForConditionalGeneration
from PIL import Image
# import spacy

# Load pre-trained BLIP model and processor
processor = BlipProcessor.from_pretrained("Salesforce/blip-image-captioning-base")
model = BlipForConditionalGeneration.from_pretrained("Salesforce/blip-image-captioning-base")

# Load an example image  
image_path = "example.jpg"  
image = Image.open(image_path).convert("RGB")

# Prepare inputs for the BLIP model
inputs = processor(image, return_tensors="pt")

# Generate image caption
outputs = model.generate(**inputs)
caption = processor.decode(outputs[0], skip_special_tokens=True)

print(f"Generated Caption: {caption}")



# # Load the English language model
# nlp = spacy.load("en_core_web_sm")


# # Process the sentence with spaCy
# doc = nlp(caption)

# # Find the first noun
# first_noun = None
# for token in doc:
#     if token.pos_ == "NOUN":
#         first_noun = token.text
#         break

# if first_noun:
#     print(f"The first noun is: {first_noun}")
# else:
#     print("No noun found in the sentence.")