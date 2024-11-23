import csv
from PIL import Image
path = "C:\\Users\\user\\Documents\\GitHub\\CFAv2\\corrupted\\corrupted_REAL_disaster.csv"

with open(path, 'r') as file:
    csv_reader = csv.reader(file)
    for row in csv_reader:
        print(row)
        if row[1] == '.jpg':
            img = Image.open(row[0])
            img.save(row[0], 'JPEG')

        if row[1] == '.png':
            img = Image.open(row[0])
            img.save(row[0], 'PNG')
