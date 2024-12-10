

import csv
from tqdm import tqdm
import matplotlib.pyplot as plt
from sklearn.metrics import roc_curve, auc

path = "results\\all_adaptiveG"



with open(f'{path}.csv', 'r', newline='') as csvfile:
    with open(f'{path}_cleaned.csv', mode='w', newline='') as file:
        writer = csv.writer(file)
        writer.writerow(["R_Channel","G_Channel","B_Channel","Target"])
        dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

        for idx, row in enumerate(dataset):
            # item = row[0] + "\\" + row[1]
            if idx == 0 or len(row) == 0:
                continue

            if row[3] == "REAL":
                writer.writerow([row[5].removeprefix("\"["), row[6], row[7].removesuffix("]\""), 0])
            else:
                writer.writerow([row[5].removeprefix("\"["), row[6], row[7].removesuffix("]\""), 1])