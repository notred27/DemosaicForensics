
import csv
from tqdm import tqdm

dict = {}
save = {}
split = "m" # Either s,m, or l

with open('ARIA_splits\\ARIA_med_train.csv', 'r', newline='') as csvfile:

    dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

    for idx, row in enumerate(dataset):
        # print(row[0] + row[1])
        dict[row[0] + "\\" + row[1]] = []
        pass


with open('test_results.csv', 'r', newline='') as csvfile:

    dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

    for idx, row in enumerate(dataset):
        # item = row[0] + "\\" + row[1]
        if idx == 0:
            continue

        if row[0] in dict.keys():
            continue

        if split == "s":
            save[row[0]] = [row[2]]
        elif split == "m":
            save[row[0]] = [row[3]]
            
        elif split == "l":
            save[row[0]] = [row[1]]


        

with open(f'{split}_output.csv', mode='w', newline='') as file:
    writer = csv.writer(file)
    writer.writerow(["filename", "label",f"prediction_{split}"])


    for key in save.keys():
        if "REAL" in key:

            writer.writerow([key, 0, save[key][0]])
        else:
            writer.writerow([key, 1, save[key][0]])


# Next, need to only check for training data
# print(small/len, med/len, large/len)
# print(dict)
