pathToImages = "ARIA_Dataset\StarryAI\StarryAI\T2I\news\news";
% TODO: Add that other image difference metric?
dataset_label = "news";
label = "StarryT2I";
output_path = "Bilinear_GRBG";
algo = InterpolationAlgorithms.Bilinear

data = make_dataset(pathToImages, label, dataset_label);
classifier = CFA_FeatureGenerator(algo, Bayer.GRBG);

progressbar('Generating Image Features...') % Init single bar

m = length(data)
for i = 1:length(data)
    try
        img = imread(data(i).path + '/' + data(i).filename);
        data(i).feature = percentError(classifier, img); 
    catch exception
        exception
        data(i)
    end

    progressbar(i/m)
end



writestruct(data,dataset_label + "_" + label + "_" + output_path +".json")

function dataset = make_dataset(pathToImages, label, dataset_name)
    files = dir(pathToImages);

    % Load the data
    for i = length(files)-2:-1:1
        [~,~,ext] = fileparts(files(i+2).name);
        s = struct("path", pathToImages, ...
            "filename", files(i+2).name, ...
            "format", ext, ...
            "label", label, ...
            "dataset_name", dataset_name, ...
            "feature", []);
        dataset(i) = s;
    end

%     dataset_format = [dataset.format]; % Get all the codes
%     g = dataset_format ~= '.txt' % Find the p and H codes
%     dataset = dataset(g); % Select only the p and H codes, delete the rest
    dataset = dataset(~strcmp({dataset.format}, '.txt'));
end