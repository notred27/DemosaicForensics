
import csv
from tqdm import tqdm
import matplotlib.pyplot as plt
from sklearn.metrics import roc_curve, auc



correct = 0
len = 0



labels = []
predictions = []

with open('m_output.csv', 'r', newline='') as csvfile:

    dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

    for idx, row in enumerate(dataset):
        # item = row[0] + "\\" + row[1]
        if idx == 0:
            continue

        len += 1
        labels.append(int(row[1]))
        predictions.append(int(row[2]))


        
        if row[1] == row[2]:
            correct += 1

            


# Next, need to only check for training data
print("Acc:", correct/len)
# print(dict)






# Compute ROC curve and AUC
fpr, tpr, thresholds = roc_curve(labels, predictions,pos_label=1)
print("fpr: ", fpr, "  tpr: ", tpr)

roc_auc = auc(fpr, tpr)
print("roc: ", roc_auc)

from sklearn.metrics import f1_score
f1 = f1_score(labels, predictions)
print("F1:", f1)


# Plotting the ROC curve
plt.figure()
plt.plot(fpr, tpr, color='darkorange', lw=2, label=f'ROC curve (AUC = {roc_auc:.2f})')
plt.plot([0, 1], [0, 1], color='navy', lw=2, linestyle='--')
plt.xlim([0.0, 1.0])
plt.ylim([0.0, 1.05])
plt.xlabel('False Positive Rate')
plt.ylabel('True Positive Rate')
plt.title('Receiver Operating Characteristic (ROC) Curve')
plt.legend(loc='lower right')
plt.show()