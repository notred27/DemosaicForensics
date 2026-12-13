    % Get path to the specified file directory


num_train_fake = 625;
num_train_real = 5000;

datasets = ["DALLE\T2I", "DALLE\IT2I","StarryAI\T2I","StarryAI\IT2I", "Midjourney\T2I","Midjourney\IT2I", "DreamStudio\T2I","DreamStudio\IT2I"];

subsets = ["disaster", "ins", "news"];

test = [];
train = [];


for d = 1:8
    
    pathToImages = fullfile("ARIA_Dataset\", datasets(d));

    all = [];

    for j=1:3
        pathToSubset = fullfile(pathToImages, subsets(j));
        files = dir(pathToSubset);
    
        % Load the data into a struct
        for i = length(files)-2:-1:1
            [~,~,ext] = fileparts(files(i+2).name);
    
    %         path, filename, label, dataset
            s = [pathToSubset, files(i+2).name, 1, datasets(d)+'\'+subsets(j);];
                all = [all;s;];
        end
    
    end
    
    
    randomIndices = randperm(length(all));
    
    % Select 500 random samples
    selectedSamples = all(randomIndices(1:num_train_fake),:);
    
    % Store the remaining samples
    remainingSamples = all(randomIndices(num_train_fake:end),:);

    train = [train; selectedSamples;];
    test = [test; remainingSamples;];
end



% Split real images
    % Get path to the specified file directory

datasets = ["REAL"]
subsets = ["disaster", "ins", "news"];



    
pathToImages = fullfile("ARIA_Dataset\", datasets(1));

all = [];

for j=1:3
    pathToSubset = fullfile(pathToImages, subsets(j));
    files = dir(pathToSubset);

    % Load the data into a struct
    for i = length(files)-2:-1:1
        [~,~,ext] = fileparts(files(i+2).name);

%         path, filename, label, dataset
        s = [pathToSubset, files(i+2).name, 0, datasets(1)+'\'+subsets(j);];
            all = [all;s;];
    end

end


randomIndices = randperm(length(all));

% Select 500 random samples
selectedSamples = all(randomIndices(1:num_train_real),:);

% Store the remaining samples
remainingSamples = all(randomIndices(664:num_train_real),:);

train = [train; selectedSamples;];
test = [test; remainingSamples;];




writematrix(train, "fake_train.csv")
writematrix(test, "fake_test.csv")

