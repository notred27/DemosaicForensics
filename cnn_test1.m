%https://pmc.ncbi.nlm.nih.gov/articles/PMC10674908/#sec2-sensors-23-09037



layers = [
    imageInputLayer([512 512 1])

    % Stage 1
    convolution2dLayer(5,4,'Padding','same')
    batchNormalizationLayer
    reluLayer

    % Stage 2
    maxPooling2dLayer(5,'Stride', 4)
    convolution2dLayer(5,8,'Padding','same')
    batchNormalizationLayer
    reluLayer

    % Stage 3
    maxPooling2dLayer(4,'Stride', 4)
    convolution2dLayer(5,16,'Padding','same')
    batchNormalizationLayer
    reluLayer

    % Stage 4
    maxPooling2dLayer(2,'Stride', 4)
    convolution2dLayer(2,32,'Padding','same')
    batchNormalizationLayer
    reluLayer


    % MLP
    fullyConnectedLayer(2)
    softmaxLayer
    classificationLayer
];

% Load real images
class0Folders = {'ARIA_Dataset\REAL'}; % Add all relevant folders
imdsClass0 = imageDatastore(class0Folders, ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'none');
imdsClass0.Labels = categorical(repmat(0, numel(imdsClass0.Files), 1)); % Assign labels


% Load fake images
class1Folders = {'ARIA_Dataset\DreamStudio'}; % Add all relevant folders
imdsClass1 = imageDatastore(class1Folders, ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'none');  % No automatic labels
imdsClass1.Labels = categorical(repmat(1, numel(imdsClass1.Files), 1)); % Assign labels




% Combine file paths
allFiles = [imdsClass0.Files(1:500); imdsClass1.Files(1:500)];

% Combine labels
allLabels = [imdsClass0.Labels(1:500); imdsClass1.Labels(1:500)];

% Create a new ImageDatastore
imdsCombined = imageDatastore(allFiles);
imdsCombined.Labels = allLabels;



% Split the datastore into training and validation sets
[imdsTrain, imdsTest] = splitEachLabel(imdsCombined, 0.8, 'randomized'); % 80% training



% Preprocess the data
% Define preprocessing function

% Create augmented image datastores with preprocessing
augimdsTrain = augmentedImageDatastore([512 512 1], imdsTrain,  'ColorPreprocessing', 'rgb2gray');

augimdsValidation = augmentedImageDatastore([512 512 1], imdsTest,  'ColorPreprocessing', 'rgb2gray');

% Specify training options
options = trainingOptions('adam', ...
    'MaxEpochs', 20, ...
    'MiniBatchSize', 32, ...
    'Shuffle', 'every-epoch', ...
    'ValidationData', augimdsValidation, ...
    'ValidationFrequency', 30, ...
    'Verbose', true, ...
    'Plots', 'training-progress');

% Train the network
net = trainNetwork(augimdsTrain, layers, options);

