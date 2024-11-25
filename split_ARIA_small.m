    % Get path to the specified file directory

    dataset = "Midjourney\IT2I"


    
    subsets = ["disaster", "ins", "news"]

    pathToImages = fullfile("ARIA_Dataset\", dataset);

    all = []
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