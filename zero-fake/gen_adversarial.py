import nltk 

from sklearn.metrics.pairwise import cosine_similarity
from transformers import DistilBertTokenizer, DistilBertModel
import torch
import csv
from tqdm import tqdm


# nltk.download('averaged_perceptron_tagger') 
# nltk.download('punkt')


# Load DistilBERT model and tokenizer
tokenizer = DistilBertTokenizer.from_pretrained('distilbert-base-uncased')
model = DistilBertModel.from_pretrained('distilbert-base-uncased')


def find_noun(sentence):
    text = sentence.split(" ")

    # Check if each word is a noun
    for i, word in enumerate(text):
        # Tokenize the text
        tokens = nltk.word_tokenize(word)
        ans = nltk.pos_tag(tokens) 
        
        # Get the label tag and check if its a noun
        val = ans[0][1] 
        if(val == 'NN' or val == 'NNS' or val == 'NNPS' or val == 'NNP'): 
            # print(word, " is a noun.", i) 
            return word, i

    return "", 0    # Case where there are no nouns (for sanity)



def generate_adversarial_prompt(sentence):
    prompt_word, idx = find_noun(sentence)

    # Encode the starting sentence into a vector
    inputs = tokenizer(sentence, return_tensors="pt")
    outputs = model(**inputs)
    base = outputs.last_hidden_state[0][0].detach().numpy()

    # Keep track of all scores from alternative prompts
    sim_score = []
    for other in adversarial_nouns:
        # replace the noun in the original prompt with an alternative noun
        reversed = sentence.split(" ")
        reversed[idx] = other
        reversed = " ".join(reversed)

        # Encode the alternative sentence into a vector
        inputs = tokenizer(reversed, return_tensors="pt")
        outputs = model(**inputs)
        alt = outputs.last_hidden_state[0][0].detach().numpy()

        # Compute the cosine similarity and save it to a list
        cosine_sim = cosine_similarity([base, alt])
        sim_score.append(cosine_sim[0][1])

        # print(reversed, cosine_sim[0][1])

    # Find the most adversarial prompt and save it
    worst = adversarial_nouns[sim_score.index(min(sim_score))]
    ad_prompt = sentence.split(" ")
    ad_prompt[idx] = worst
    ad_prompt = " ".join(ad_prompt)
    return ad_prompt


adversarial_nouns = ["fox", "school", "plane", "pumpkin", "hydrant", "poster", "lamp", "whale", "tree", "dog", "motorcycle", "ocean", "jar"]



# sentence = "a person holding a business card with a lot of paint"


# alt = generate_adversarial_prompt(sentence)
# print(alt)

data = []
with tqdm(total=len(list(csv.reader(open("blip_desc_ARIA_SMALL.csv", 'r')))), desc=f'Generating Descriptions', unit='img') as pbar:

    with open('blip_desc_ARIA_SMALL.csv', newline='') as csvfile:

        dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

        for row in dataset:
            alt = generate_adversarial_prompt(row[2])
            # print(alt)
            row.append(alt)
            data.append(row)
            pbar.update(1)



with open('zs_altprompts_ARIA_SMALL.csv', 'w', newline='') as csvfile:
    writer = csv.writer(csvfile)
    writer.writerows(data)
