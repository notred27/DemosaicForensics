csvData = readtable('ARIA_small_test.csv','Delimiter',',', 'VariableNamingRule', 'preserve'); % Replace with your CSV filename

% Combine 'path' and 'filename' columns to create full file paths
imagePaths = fullfile(csvData.Var1,  csvData.Var2);

% Assign labels (use the 'label' or 'class' column as needed)
labels = categorical(csvData.Var3); % Assuming 'label' is numerical

% Create an ImageDatastore and assign labels
imds = imageDatastore(imagePaths);  % Something is wrong with this, not loading all of the files
imds.Labels = labels;

% Pretrained or your custom model
net = load('fully_trained_ARIA_small.mat'); % Replace with your trained model
net = net.net; % Access the network if saved under a specific variable

% Initialize results storage
results = table('Size', [numel(imds.Files) 2], ...
    'VariableTypes', {'string', 'categorical'}, ...
    'VariableNames', {'ImagePath', 'PredictedLabel'});

% Loop through each image in the datastore
for i = 1:numel(imds.Files)
    % Read image
    img = readimage(imds, i);
    
    % Preprocess image (resize if necessary)
    img = rgb2gray(imresize(img, [512 512])); % Adjust to input size of the model

    % Predict label
    predictedLabel = classify(net, img);

    % Store results
    results.ImagePath(i) = imds.Files(i);
    results.PredictedLabel(i) = predictedLabel;

    if mod(i, 500) == 0
        writetable(results, 'test_results.csv');
    end

    % Optionally display progress
%     fprintf('Processed image %d/%d\n', i, numel(imds.Files));
end

% Display results
disp(results);

% Optionally save results to a CSV file
writetable(results, 'test_results.csv');