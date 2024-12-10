from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report, roc_auc_score, f1_score
import numpy as np
import pandas as pd

# Load the data using pandas
data = pd.read_csv('full_feature_bilinear.csv', nrows=20000)

# Separate features (X) and labels (y)
X = data[['R_Channel', 'G_Channel', 'B_Channel']].values  # Extract input features
y = data['Target'].values  # Extract labels


# # Convert to PyTorch tensors
# X_tensor = torch.tensor(X, dtype=torch.float32)  # Convert features to float tensor
# y_tensor = torch.tensor(y, dtype=torch.float32).view(-1, 1)  # Convert labels to float tensor and reshape

# indices = torch.randperm(X_tensor.size(0))

# X_tensor = X_tensor[indices]
# y_tensor = y_tensor[indices]

# x_test, x_val, x_train = torch.split(X_tensor, [2000, 2000,16000])  # First tensor will have 3 elements, the second will have 3
# y_test, y_val, y_train = torch.split(y_tensor, [2000, 2000,16000])  # First tensor will have 3 elements, the second will have 3


# # Display the tensors
# print("Input Tensor:", x_test.shape)
# print("Labels Tensor:", len(y_tensor))


# Split data into train and test sets
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, random_state=42)

# Train logistic regression model
model = LogisticRegression()
model.fit(X_train, y_train)

# Get predicted probabilities (for class 1, the positive class)
y_probs = model.predict_proba(X_test)[:, 1]  # Probabilities for class 1

# Default threshold of 0.5
y_pred_default = (y_probs >= 0.5).astype(int)

# Evaluate the model at the default threshold
print("Default Threshold Evaluation:")
print(classification_report(y_test, y_pred_default))

# Calculate AUC score (you can use this to adjust your threshold based on optimal trade-offs)
auc_score = roc_auc_score(y_test, y_probs)
print(f"AUC: {auc_score}")

# Now, you can experiment with different thresholds
thresholds = np.linspace(0, 1, 101)
best_threshold = 0
best_f1 = 0
for threshold in thresholds:
    y_pred = (y_probs >= threshold).astype(int)
    f1 = f1_score(y_test, y_pred)
    if f1 > best_f1:
        best_f1 = f1
        best_threshold = threshold

print(f"Best Threshold: {best_threshold} with F1 Score: {best_f1}")

print("Decision Tree")

from sklearn.tree import DecisionTreeClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report


# Split data into train and test sets
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.3, random_state=42)

# Train decision tree model
model = DecisionTreeClassifier(random_state=42)
model.fit(X_train, y_train)

# Get feature importances (if you're interested in which features matter most)
print("Feature importances:", model.feature_importances_)

# Predict with the model
y_pred = model.predict(X_test)

# Evaluate performance
print("Classification Report:")
print(classification_report(y_test, y_pred))
