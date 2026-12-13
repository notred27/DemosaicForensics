
% Use 0 as real, 1 as fake for labels
algorithm = 6;       % Use 6-9 to select algorithms


% Generate real normalized features
real = 'results\real\real_all_4f_GRBG.csv';
M1 = table2cell(readtable(real));
% Transform the table of strings to an array of numbers
n1 = cell2mat(cellfun(@str2num, M1(:,algorithm), 'UniformOutput', false));

norms = sqrt(sum(n1.^2, 2));  % Compute the L2 norm (Euclidean norm) of each row
real_features = n1 ./ norms;    % Divide each row by its norm

y_real = zeros(size(n1,1),1);

% Generate fake normalized features
fake = 'results\fake_all_4f_GRBG.csv';
M2 = table2cell(readtable(fake));
% Transform the table of strings to an array of numbers
n2 = cell2mat(cellfun(@str2num, M2(:,algorithm), 'UniformOutput', false));

norms = sqrt(sum(n2.^2, 2));  % Compute the L2 norm (Euclidean norm) of each row
fake_features = n2 ./ norms;    % Divide each row by its norm

y_fake = ones(size(n2,1),1);



% Combine into 1 dataset
X = [n1;n2(1:8000,:);];
y = [y_real;y_fake(1:8000,:);];

% 
% tab = table(X(:,1), X(:,2), X(:,3), y);
% tab.Properties.VariableNames = {'R_Channel','G_Channel','B_Channel', 'Target'};
% 
% 
% % Train the Feed-Forward Neural Network
% model = fitcnet(tab, "Target", "LayerSizes",[6,10,1]);
% 
% % Test the model's accuracy on this data
% confusionchart(tab.Target, predict(model, X))
% testAcc = 1-loss(model, tab)



% Create a Feedforward Neural Network
% - 3 input neurons (since input is 1x3 vector)
% - 5 hidden neurons (can adjust based on your dataset and needs)
% - 1 output neuron (binary classification)
hiddenLayerSize = 10;
net = feedforwardnet(hiddenLayerSize);
net.trainParam.lr = 0.0001;  % Example of adjusting the learning rate
net.trainParam.max_fail = 0;  % Prevent early stopping
net.trainParam.min_grad = 0;  % Example: set minimum gradient to 1e-6


% Set the activation function of the output layer to sigmoid for binary classification
net.layers{end}.transferFcn = 'logsig';  % Logistic sigmoid activation

% Set the training function (e.g., Levenberg-Marquardt)
net.trainFcn = 'trainlm';  % Levenberg-Marquardt (fast training)

% Divide the data into training, validation, and test sets
net.divideParam.trainRatio = 70/100;  % 70% training data
net.divideParam.valRatio = 15/100;    % 15% validation data
net.divideParam.testRatio = 15/100;   % 15% test data

% Train the network
[net, tr] = train(net, X', y');

% View the network structure
view(net);

% Evaluate the network performance
y_pred = net(X');
y_pred = round(y_pred);  % Round to get binary output (0 or 1)

% Display the predictions
% disp('Predictions:');
% disp(y_pred);

% Evaluate the accuracy
accuracy = sum(y_pred == y') / length(y);
disp(['Accuracy: ', num2str(accuracy * 100), '%']);
confusionchart(y, y_pred)