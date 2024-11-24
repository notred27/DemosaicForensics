% This file is now outdated, will be removed in a future git push


pathToImages = "ARIA_Dataset\Midjourney\T2I\news";
% TODO: Add that other image difference metric?
dataset_label = "news";
label = "MidjourneyT2I";
output_path = "GRBG";


data = make_dataset(pathToImages, label, dataset_label);


classifier1 = CFA_FeatureGenerator(InterpolationAlgorithms.Bilinear, Bayer.GRBG);
classifier2 = CFA_FeatureGenerator(InterpolationAlgorithms.Bicubic, Bayer.GRBG);
classifier3 = CFA_FeatureGenerator(InterpolationAlgorithms.SmoothHue, Bayer.GRBG);
classifier4 = CFA_FeatureGenerator(InterpolationAlgorithms.Gradient, Bayer.GRBG);



% algos = enumeration('InterpolationAlgorithms')

% for a = 1:numel(algos)

    text = "Processing " + label + "_" + dataset_label;
    progressbar(char(text)) % Init single bar
    
    m = length(data);
    for i = 1:length(data)
        try
            img = imread(data(i).path + '/' + data(i).filename);

            % Generate features
            data(i).Bilinear = percentError(classifier1, img); 
            data(i).Bicubic = percentError(classifier2, img); 
            data(i).SmoothHue = percentError(classifier3, img); 
            data(i).Gradient = percentError(classifier4, img); 
        catch exception
            exception;
            data(i);
        end


        progressbar(i/m)
    end
    
    % Define output path for saving json
    mkdir("results/" + label)
    path = "results/" + label + "/" + dataset_label + "_" + label + "_4f_" + output_path +".json";

    disp('Saving output to \'' + path + '\'')
    writestruct(data, path)


% end



% function algo2str = algo2str(algoEnum)
% 
%     switch algoEnum
%         case InterpolationAlgorithms.Bilinear
%             algo2str = "Bilinear";
% 
%         case InterpolationAlgorithms.Bicubic
%             algo2str = "Bicubic";
% 
%         case InterpolationAlgorithms.SmoothHue
%             algo2str = "SmoothHue";
% 
%         case InterpolationAlgorithms.Gradient
%             algo2str = "Gradient";
% 
%         otherwise
%             error("Invalid algorithm selected.");
%     end
% end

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
            "Bilinear", [], ...
            "Bicubic", [], ...
            "SmoothHue", [], ...
            "Gradient", []);
        dataset(i) = s;
    end

%     dataset_format = [dataset.format]; % Get all the codes
%     g = dataset_format ~= '.txt' % Find the p and H codes
%     dataset = dataset(g); % Select only the p and H codes, delete the rest
    dataset = dataset(~strcmp({dataset.format}, '.txt'));
end