    % Get path to the specified file directory

    dataset = "REAL"



    subsets = ["disaster", "ins", "news"];

    pathToImages = fullfile("ARIA_Dataset\", dataset);

    all = [];
for j=1:3
    pathToSubset = fullfile(pathToImages, subsets(j));
    files = dir(pathToSubset);

    % Load the data into a struct
    for i = length(files)-2:-1:1
        [~,~,ext] = fileparts(files(i+2).name);

%         path, filename, label, dataset
        s = [pathToImages, files(i+2).name, 1,dataset+'\'+subsets(j);];
            all = [all;s;];
    end

end


randomIndices = randperm(length(all));

% Select 500 random samples
selectedSamples = all(randomIndices(1:664),:);

% Store the remaining samples
remainingSamples = all(randomIndices(664:end),:);


writematrix(selectedSamples, "fake_train.csv")
writematrix(remainingSamples, "fake_test.csv")

