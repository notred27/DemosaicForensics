from transformers import BlipProcessor, BlipForConditionalGeneration
from PIL import Image
import csv
from tqdm import tqdm


# import spacy



data = []


# Load pre-trained BLIP model and processor
processor = BlipProcessor.from_pretrained("Salesforce/blip-image-captioning-base")
model = BlipForConditionalGeneration.from_pretrained("Salesforce/blip-image-captioning-base")

with tqdm(total=len(list(csv.reader(open("ARIA_splits\\ARIA_small_train.csv", 'r')))), desc=f'Generating Descriptions', unit='img') as pbar:

    with open('ARIA_splits\\ARIA_small_train.csv', newline='') as csvfile:

        dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

        for row in dataset:
            item = [row[0] + "\\" + row[1]]
            item.append(row[2])

            # Load image from this row  
            image = Image.open(item[0]).convert("RGB")

            # Prepare inputs for the BLIP model
            inputs = processor(image, return_tensors="pt")

            # Generate image caption
            outputs = model.generate(**inputs)
            caption = processor.decode(outputs[0], skip_special_tokens=True)
            item.append(caption)


            data.append(item)
            pbar.update(1)



with open('blip_desc_ARIA_SMALL.csv', 'w', newline='') as csvfile:
    writer = csv.writer(csvfile)
    writer.writerows(data)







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