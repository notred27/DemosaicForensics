% Compare the distribution of the RGB features from two CSV files

file1 = 'results\StarryAI\IT2I_all_4f_GRBG.csv';
label1 = "StarryAI IT2I";


file2 = 'results\StarryAI\T2I_all_4f_GRBG.csv';
label2 = "StarryAI T2I";

% NAmes of the algorithms used to generate the features
names = ["Bilinear", "Bicubic", "SmoothHue", "Gradient"];

% Retreive the data from the CSV files
M1 = table2cell(readtable(file1));
M2 = table2cell(readtable(file2));



for j=1:4
    % Transform the table of strings to an array of numbers
    n1 = cell2mat(cellfun(@str2num, M1(:,5 + j), 'UniformOutput', false));
    n2 = cell2mat(cellfun(@str2num, M2(:,5 + j), 'UniformOutput', false));

    for i=1:3
        % Subplot for RGB channel
        subplot(4, 3, i + (j - 1)*3);
        
        h = histogram(n1(:,i),'BinLimits', [0, 10]);
        h.NumBins = 20; % Adjust the number of bins if needed
        hold on; % Allow multiple plots on the same figure
        
        
        h = histogram(n2(:,i),'BinLimits', [0, 10]);
        h.NumBins = 20; % Adjust the number of bins if needed
        
        legend({label1, label2});
        hold off;
    
    end
end

% Add row titles
for row = 1:4
    % Use the `text` function to position the title
    subplot(4, 3, (row - 1) * 3 + 1); % Select the first column of each row
    text(0, 1.2, names(row), 'Units', 'normalized', ...
        'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
end