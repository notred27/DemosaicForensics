    % Get path to the specified file directory

    datasets = ["REAL"]

%     datasets = ["DALLE\T2I", "DALLE\IT2I","StarryAI\T2I","StarryAI\IT2I", "Midjourney\T2I","Midjourney\IT2I", "DreamStudio\T2I","DreamStudio\IT2I"];

    subsets = ["disaster", "ins", "news"];

test = [];
train = [];


for d = 1:1
    
    pathToImages = fullfile("ARIA_Dataset\", datasets(d));

    all = [];

    for j=1:3
        pathToSubset = fullfile(pathToImages, subsets(j));
        files = dir(pathToSubset);
    
        % Load the data into a struct
        for i = length(files)-2:-1:1
            [~,~,ext] = fileparts(files(i+2).name);
    
    %         path, filename, label, dataset
            s = [pathToSubset, files(i+2).name, 0, datasets(d)+'\'+subsets(j);];
                all = [all;s;];
        end
    
    end
    
    
    randomIndices = randperm(length(all));
    
    % Select 500 random samples
    selectedSamples = all(randomIndices(1:664),:);
    
    % Store the remaining samples
    remainingSamples = all(randomIndices(664:end),:);

    train = [train; selectedSamples;];
    test = [test; remainingSamples;];
end

writematrix(train, "fake_train.csv")
writematrix(test, "fake_test.csv")

