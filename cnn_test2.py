import torch
import torch.nn as nn
import torch.nn.functional as F

class SimpleCNN(nn.Module):
    def __init__(self):
        super(SimpleCNN, self).__init__()
        self.stage1 = nn.Sequential(
            nn.Conv2d(1, 4, kernel_size=5, padding=2),
            nn.BatchNorm2d(4),
            nn.ReLU()
        )
        self.stage2 = nn.Sequential(
            nn.MaxPool2d(kernel_size=5, stride=4),
            nn.Conv2d(4, 8, kernel_size=5, padding=2),
            nn.BatchNorm2d(8),
            nn.ReLU()
        )
        self.stage3 = nn.Sequential(
            nn.MaxPool2d(kernel_size=4, stride=4),
            nn.Conv2d(8, 16, kernel_size=5, padding=2),
            nn.BatchNorm2d(16),
            nn.ReLU()
        )
        self.stage4 = nn.Sequential(
            nn.MaxPool2d(kernel_size=2, stride=4),
            nn.Conv2d(16, 32, kernel_size=2, padding=1),
            nn.BatchNorm2d(32),
            nn.ReLU()
        )
        self.mlp = nn.Sequential(
            nn.Flatten(),
            nn.Linear(32 * 32 * 32, 2),  # Adjust based on feature map size
            nn.Softmax(dim=1)
        )

    def forward(self, x):
        x = self.stage1(x)
        x = self.stage2(x)
        x = self.stage3(x)
        x = self.stage4(x)
        x = self.mlp(x)
        return x


from torchvision import datasets, transforms
from torch.utils.data import DataLoader, random_split, Dataset
from PIL import Image
import os

# Custom dataset for combining folders
class CustomDataset(Dataset):
    def __init__(self, image_paths, labels, transform=None):
        self.image_paths = image_paths
        self.labels = labels
        self.transform = transform

    def __len__(self):
        return len(self.image_paths)

    def __getitem__(self, idx):
        img_path = self.image_paths[idx]
        label = self.labels[idx]
        image = Image.open(img_path).convert('L')  # Convert to grayscale
        if self.transform:
            image = self.transform(image)
        return image, label

# Define folders
real_folder = 'ARIA_Dataset/REAL'
fake_folder = 'ARIA_Dataset/DreamStudio'

# Collect file paths and labels
real_images = [os.path.join(real_folder, f) for f in os.listdir(real_folder) if f.endswith(('.png', '.jpg'))]
fake_images = [os.path.join(fake_folder, f) for f in os.listdir(fake_folder) if f.endswith(('.png', '.jpg'))]

real_labels = [0] * len(real_images)
fake_labels = [1] * len(fake_images)

# Combine images and labels
all_images = real_images + fake_images
all_labels = real_labels + fake_labels

# Preprocessing pipeline
transform = transforms.Compose([
    transforms.Resize((512, 512)),
    transforms.ToTensor()
])

# Create dataset
dataset = CustomDataset(all_images, all_labels, transform=transform)

# Split into training and validation sets
train_size = int(0.8 * len(dataset))
test_size = len(dataset) - train_size
train_dataset, test_dataset = random_split(dataset, [train_size, test_size])

# Data loaders
train_loader = DataLoader(train_dataset, batch_size=32, shuffle=True)
test_loader = DataLoader(test_dataset, batch_size=32, shuffle=False)



import torch.optim as optim

# Instantiate the model, loss function, and optimizer
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')
model = SimpleCNN().to(device)
criterion = nn.CrossEntropyLoss()
optimizer = optim.Adam(model.parameters(), lr=0.001)

# Training loop
num_epochs = 20
for epoch in range(num_epochs):
    model.train()
    train_loss = 0.0
    for images, labels in train_loader:
        images, labels = images.to(device), labels.to(device)

        # Forward pass
        outputs = model(images)
        loss = criterion(outputs, labels)

        # Backward pass and optimization
        optimizer.zero_grad()
        loss.backward()
        optimizer.step()

        train_loss += loss.item()

    print(f"Epoch [{epoch + 1}/{num_epochs}], Loss: {train_loss / len(train_loader):.4f}")

    # Validation
    model.eval()
    correct = 0
    total = 0
    with torch.no_grad():
        for images, labels in test_loader:
            images, labels = images.to(device), labels.to(device)
            outputs = model(images)
            _, predicted = torch.max(outputs, 1)
            total += labels.size(0)
            correct += (predicted == labels).sum().item()
    
    print(f"Validation Accuracy: {100 * correct / total:.2f}%")
