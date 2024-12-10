from PIL import Image
import csv
from tqdm import tqdm


folder_path = "ARIA_small_train"

with tqdm(total=len(list(csv.reader(open("ARIA_splits\\ARIA_small_train.csv", 'r')))), desc=f'Generating Descriptions', unit='img') as pbar:

    with open('ARIA_splits\\ARIA_small_train.csv', newline='') as csvfile:

        dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

        for row in dataset:
            item = row[0] + "\\" + row[1]

            image = Image.open(item).convert("RGB")

            image.save(folder_path + "\\" + row[3] + "\\" + row[1])


 
            pbar.update(1)