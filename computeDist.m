% Compare the distribution of the RGB features from two CSV files

file1 = 'results\fake_all_4f_GRBG.csv';
label1 = "Fake data";




% NAmes of the algorithms used to generate the features
names = ["Bilinear", "Bicubic", "SmoothHue", "Gradient"];

% Retreive the data from the CSV files
M1 = table2cell(readtable(file1));




for j=1:4
    % Transform the table of strings to an array of numbers
    n1 = cell2mat(cellfun(@str2num, M1(:,5 + j), 'UniformOutput', false));
    
    norms = sqrt(sum(n1.^2, 2));  % Compute the L2 norm (Euclidean norm) of each row
    n1 = n1 ./ norms;    % Divide each row by its norm

    for i=1:3
        % Subplot for RGB channel
        subplot(4, 3, i + (j - 1)*3);
        
        h = histogram(n1(:,i),'BinLimits', [0, 1]);
        h.NumBins = 20; % Adjust the number of bins if needed

    
    end
end

% Add row titles
for row = 1:4
    % Use the `text` function to position the title
    subplot(4, 3, (row - 1) * 3 + 1); % Select the first column of each row
    text(0, 1.2, names(row), 'Units', 'normalized', ...
        'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
end