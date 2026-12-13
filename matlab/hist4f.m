filename = 'results\DAllE\T2I_all_4f_GRBG.csv';
M = readtable(filename);

bilinear = M(:,6);
% 
% % one = bilinear(1,:)
bilinear = table2cell(bilinear);
% % one = strrep(one, ',', '');
% bilinear = str2num(bilinear{1})


% Apply str2num to each string in a vectorized way
numericArray = cellfun(@str2num, bilinear, 'UniformOutput', false);

% Convert the cell array to a matrix if all elements have the same size
numericMatrix = cell2mat(numericArray);

% Display the result
% disp(numericMatrix);


h = histogram(numericMatrix(:,1),'BinLimits', [0, 10]);
h.NumBins = 20; % Adjust the number of bins if needed
hold on; % Allow multiple plots on the same figure


h = histogram(numericMatrix(:,2),'BinLimits', [0, 10]);
h.NumBins = 20; % Adjust the number of bins if needed

h = histogram(numericMatrix(:,3),'BinLimits', [0, 10]);


h.NumBins = 20; % Adjust the number of bins if needed

hold off;