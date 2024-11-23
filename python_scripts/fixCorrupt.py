import csv
from PIL import Image
from tqdm import tqdm


path = "corrupted\\corrupted_DALLE_T2I_ins.csv"
with tqdm(total=len(list(csv.reader(open(path, 'r')))), desc=f'Fixing Corrupted Files', unit='img') as pbar:

    with open(path, 'r') as file:
        csv_reader = csv.reader(file)
        for row in csv_reader:
            # print(row)
            if row[1] == '.jpg':
                img = Image.open(row[0])
                img.save(row[0], 'JPEG')

            if row[1] == '.png':
                img = Image.open(row[0])
                img.save(row[0], 'PNG')
            pbar.update(1)
