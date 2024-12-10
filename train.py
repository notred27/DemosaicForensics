import random
from matplotlib import pyplot as plt
from sklearn.metrics import auc, roc_auc_score, roc_curve
import torch
import torch.nn as nn
import torch.optim as optim

import pandas as pd
import torch
import os

# Load the data using pandas
data = pd.read_csv('results\\all_adaptiveG_cleaned.csv', nrows=20000)


# Separate features (X) and labels (y)
X = data[['R_Channel', 'G_Channel', 'B_Channel']].values  # Extract input features
y = data['Target'].values  # Extract labels

# Convert to PyTorch tensors
X_tensor = torch.tensor(X, dtype=torch.float32)  # Convert features to float tensor
y_tensor = torch.tensor(y, dtype=torch.float32).view(-1, 1)  # Convert labels to float tensor and reshape

indices = torch.randperm(X_tensor.size(0))

X_tensor = X_tensor[indices]
y_tensor = y_tensor[indices]

x_test, x_val, x_train = torch.split(X_tensor, [2000, 2000,16000])  # First tensor will have 3 elements, the second will have 3
y_test, y_val, y_train = torch.split(y_tensor, [2000, 2000,16000])  # First tensor will have 3 elements, the second will have 3


# Display the tensors
print("Input Tensor:", x_test.shape)
print("Labels Tensor:", len(y_tensor))



# Define the MLP class
class MLP(nn.Module):
    def __init__(self, input_dim, hidden_dim, output_dim):
        super(MLP, self).__init__()
        
        # Define layers: Input -> Hidden -> Output
        self.fc1 = nn.Linear(input_dim, hidden_dim)  # Input to Hidden
        self.fc2 = nn.Linear(hidden_dim, 4)  # Hidden to Output
        self.fc3 = nn.Linear(4, 10)  
        self.fc4 = nn.Linear(10, output_dim)  
        self.sigmoid = nn.Sigmoid()  # Sigmoid activation for binary classification

    def forward(self, x):
        x = torch.relu(self.fc1(x))  # ReLU activation after first layer
        x = torch.relu(self.fc2(x))  # ReLU activation after first layer
        x = torch.relu(self.fc3(x))  # ReLU activation after first layer

        x = self.fc4(x)  # Output layer
        x = self.sigmoid(x)  # Sigmoid activation to get values between 0 and 1
        return x

def evaluate(model, x, y):
    model.eval()
    val_acc = 0.0
    val_loss = 0.0
    criterion = nn.BCELoss()
    with torch.no_grad():

        # Get predictions based on
        outputs = model(x)

        # Log loss based on criterion
        val_loss += criterion(outputs, y) 

        # Check against the true label
        val_acc = (outputs.round() == y).sum().item() / len(outputs)
      
    model.train()
    return val_acc, val_loss


def train(model, X, y):
    # Loss function (Binary Cross-Entropy loss)
    criterion = nn.BCELoss()

    # Optimizer (Stochastic Gradient Descent)
    optimizer = optim.SGD(model.parameters(), lr=0.01)

    rid = random.randint(0, 1000000)
    print(f"Starting run:{rid}")

    # Number of epochs
    epochs = 60000

    best_val_loss = float('inf')

    # Training loop
    for epoch in range(epochs):
        # Forward pass
        outputs = model(X)  # Get the model's predictions
        loss = criterion(outputs, y)  # Compute the loss

        # Backward pass and optimization
        optimizer.zero_grad()  # Zero the gradients before backward pass
        loss.backward()  # Compute the gradients
        optimizer.step()  # Update the weights

        # Print loss every 10 epochs
        if (epoch + 1) % 100 == 0:
            print(f'Epoch [{epoch+1}/{epochs}], Loss: {loss.item():.4f}')


        if (epoch + 1) % 1000 == 0:
            val_acc, val_loss = evaluate(model, x_val, y_val)
            print(f'    Val acc: {val_acc}')

            if best_val_loss > val_loss:
                best_val_loss = val_loss
                os.makedirs(os.path.join("models", f'{rid}'), exist_ok=True)
                state_dict = model.state_dict()
                torch.save(state_dict, os.path.join("models", f'{rid}', 'checkpoint.pth'))
                print(f'Checkpoint at saved!')



# Parameters
input_dim = 3    # 3 input features
hidden_dim = 10  # Number of hidden units
output_dim = 1   # Single output for binary classification

# Create the model
model = MLP(input_dim, hidden_dim, output_dim)

train(model, x_train, y_train)

model.eval()
output = model(x_test)
prediction = (output.round() == y_test).sum().item() / len(output) # Round to get binary prediction (0 or 1)

print(f" Test Acc: {prediction}")


# 0 is real (negative), 1 is fake (positive)
print(f" Percent Positive Classification: {(output.round() == 1).sum().item() / len(output)}")

tp = torch.sum((output.round() == 1) & (y_test == 1)).item()
tn = torch.sum((output.round() == 0) & (y_test == 0)).item()

fp = torch.sum((output.round() == 1) & (y_test == 0)).item()
fn = torch.sum((output.round() == 0) & (y_test == 1)).item()

tpr = tp / (tp + fn) if (tp + fn) > 0 else 0.0
fpr = fp / (fp + tn) if (fp + tn) > 0 else 0.0

print(f"FPR: {fpr}, TPR: {tpr}")

y_true_np = y_test.detach().numpy()
y_scores_np = output.detach().numpy()

# Calculate ROC AUC
plt.figure(figsize=(8, 6))


fpr, tpr, thresholds = roc_curve(y_true_np, y_scores_np)
roc_auc = auc(fpr, tpr)  # Compute the Area Under the Curve (AUC)

print("ROC:", roc_auc)

import numpy as np

from sklearn.metrics import f1_score
f1 = f1_score(y_true_np, np.round(y_scores_np))
print("F1:", f1)

plt.plot(fpr, tpr, color='b', lw=2, label=f'MPL Trained on F2 (AUC = {roc_auc:.2f})')
plt.plot([0, 1], [0, 1], color='gray', linestyle='--', lw=1, label='Random Guess')
plt.xlim([0.0, 1.0])
plt.ylim([0.0, 1.05])
plt.xlabel('False Positive Rate')
plt.ylabel('True Positive Rate')
plt.title('ROC Curve of OOD Detection')
plt.legend(loc="lower right")
plt.grid(alpha=0.3)
plt.show()
