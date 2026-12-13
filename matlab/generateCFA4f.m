
function generateCFA4f(dataset, subset)
    % dataset = "Midjourney\IT2I"
    % subset = "disaster"
    
    bayerArrangement = "GRBG";
    
    % Get path to the specified file directory
    pathToImages = fullfile("ARIA_Dataset\", dataset, subset);
    
    % Load the files in this directory
    data = make_dataset(pathToImages, dataset, subset);
    
    % Create a classifier class for each of the 4 algorithms
    classifier1 = CFA_FeatureGenerator(InterpolationAlgorithms.Bilinear, Bayer.GRBG);
    classifier2 = CFA_FeatureGenerator(InterpolationAlgorithms.Bicubic, Bayer.GRBG);
    classifier3 = CFA_FeatureGenerator(InterpolationAlgorithms.SmoothHue, Bayer.GRBG);
    classifier4 = CFA_FeatureGenerator(InterpolationAlgorithms.Gradient, Bayer.GRBG);
    
    
    
    % Create a progress bar 
    text = "Processing " + dataset + " " + subset;
    progressbar(char(text)) % Init single bar
    m = length(data);

    for i = 1:length(data)
        try
            % Try reading the image
            img = imread(data(i).path + '/' + data(i).filename);
    
            % Generate features
            data(i).Bilinear = percentError(classifier1, img); 
            data(i).Bicubic = percentError(classifier2, img); 
            data(i).SmoothHue = percentError(classifier3, img); 
            data(i).Gradient = percentError(classifier4, img); 
        catch exception
            exception
            data(i)
        end
    
        % Update progress bar
        progressbar(i/m)
    end
    
    % Define output path for saving json, and display saving message
    mkdir(fullfile("results", dataset))
    outputPath = fullfile("results", dataset, subset + "_4f_" + bayerArrangement +".json");
    disp('Saving output of ' + dataset + "\" + subset + ' to "' + outputPath + '"');
    writestruct(data, outputPath)

end




function dataset = make_dataset(pathToImages, label, dataset_name)
    files = dir(pathToImages);

    % Load the data into a struct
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

%   Discard any text files that might also be in the directory
    dataset = dataset(~strcmp({dataset.format}, '.txt'));
end