import csv
from tqdm import tqdm
import matplotlib.pyplot as plt
from sklearn.metrics import roc_curve, auc



correct = 0
len = 0

data = []

labels = []
predictions = []

# Get scores from the logs
with open('zero-fake/ssim_log_3.txt', 'r', newline='') as csvfile:
    dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

    for idx, row in enumerate(dataset):
        # item = row[0] + "\\" + row[1]

        if "SSIM" in row[0]:
            data.append(row[0][12:])


# Clean the csv files using those scores
with open('zero-fake/zs_results.csv', 'r', newline='') as csvfile:
    with open(f'zero-fake/zf_cleaned_output.csv', mode='w', newline='') as file:
        writer = csv.writer(file)
        dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

        writer.writerow(["file", "label","prediction"])
        for idx, row in enumerate(dataset):
            # item = row[0] + "\\" + row[1]
            writer.writerow([row[0], row[1], data[idx]])

            

# calculate metrics
        
threshold = 0.78

labels = []
predictions = []

with open('zero-fake/zf_cleaned_output.csv', 'r', newline='') as csvfile:

    dataset = csv.reader(csvfile, delimiter=',', quotechar='|')

    for idx, row in enumerate(dataset):
        # item = row[0] + "\\" + row[1]
        if idx == 0:
            continue

        len += 1

        
        labels.append(int(row[1]))
        predictions.append(float(row[2]))


        # if float(row[2]) >= threshold:
        #     predictions.append(1)
        # else:
        #     predictions.append(0)


        
        # if labels[idx-1] == predictions[idx-1]:
        #     correct += 1

           

            
print(predictions)

# Next, need to only check for training data
# print("Acc:", correct/len)
# print(dict)






# Compute ROC curve and AUC
fpr, tpr, thresholds = roc_curve(labels, predictions,pos_label=1)
print("fpr: ", fpr, "  tpr: ", tpr)

roc_auc = auc(fpr, tpr)
print("roc: ", roc_auc)

# from sklearn.metrics import f1_score
# f1 = f1_score(labels, predictions)
# print("F1:", f1)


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