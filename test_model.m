% csvData = readtable('ARIA_splits/all.csv','Delimiter',',', 'VariableNamingRule', 'preserve'); % Replace with your CSV filename
% 
% % Combine 'path' and 'filename' columns to create full file paths
% imagePaths = fullfile(csvData.Var1,  csvData.Var2);
% 
% % Assign labels (use the 'label' or 'class' column as needed)
% labels = categorical(csvData.Var3); % Assuming 'label' is numerical
% 
% % Create an ImageDatastore and assign labels
% imds = imageDatastore(imagePaths);  % Something is wrong with this, not loading all of the files
% imds.Labels = labels;
% 
% % Load pre-trained nets
% snet = load('fully_trained_ARIA_small.mat'); % Replace with your trained model
% snet = snet.net; % Access the network if saved under a specific variable
% 
% mnet = load('ARIA_med_net.mat'); % Replace with your trained model
% mnet = mnet.net; % Access the network if saved under a specific variable
% 
% lnet = load('aria_large_trainedcnn.mat'); % Replace with your trained model
% lnet = lnet.net; % Access the network if saved under a specific variable
% 
% % Initialize results storage
% results = table('Size', [numel(imds.Files) 2], ...
%     'VariableTypes', {'string', 'categorical'}, ...
%     'VariableNames', {'ImagePath', 'SmallNet'}, ...
%     'VariableNames', {'ImagePath', 'MedNet'}, ...
%     'VariableNames', {'ImagePath', 'LargeNet'});

% Loop through each image in the datastore
for i = 1240:numel(imds.Files)
    try
        % Read image
        img = readimage(imds, i);
        
        % Preprocess image (resize if necessary)
        img = rgb2gray(imresize(img, [512 512])); % Adjust to input size of the model
    
        % Predict label and store results
        results.ImagePath(i) = imds.Files(i);
        results.SmallNet(i) = classify(snet, img);
        results.MedNet(i) = classify(mnet, img);
        results.LargeNet(i) = classify(lnet, img);

    catch
        results.ImagePath(i) = imds.Files(i);
    end

    if mod(i, 500) == 0
        writetable(results, 'test_results.csv');
    end
end

% Display results
% disp(results);

% Optionally save results to a CSV file
writetable(results, 'test_results.csv');