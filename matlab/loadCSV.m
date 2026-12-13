% Load the CSV file
csvData = readtable('ARIA_small_train.csv','Delimiter',',', 'VariableNamingRule', 'preserve'); % Replace with your CSV filename

% Combine 'path' and 'filename' columns to create full file paths
imagePaths = fullfile(csvData.Var1,  csvData.Var2);

% Assign labels (use the 'label' or 'class' column as needed)
labels = categorical(csvData.Var3); % Assuming 'label' is numerical

% Create an ImageDatastore and assign labels
imds = imageDatastore(imagePaths);  % Something is wrong with this, not loading all of the files
imds.Labels = labels;


% % Optional: Split into training and testing sets
[imdsTrain, imdsTest] = splitEachLabel(imds, 0.8, 'randomize'); % 80% training, 20% testing

