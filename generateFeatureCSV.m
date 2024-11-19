pathToImages = "ARIA_Dataset\REAL\REAL\disaster\disaster_3k\disaster_3k";






data = make_dataset(pathToImages, "real", "disaster");

classifier = CFA_FeatureGenerator(InterpolationAlgorithms.Bilinear, Bayer.GRBG);

%    % Single bar
%     m = 500;
%     progressbar % Init single bar
%     for i = 1:m
%       pause(0.01) % Do something important
%       progressbar(i/m) % Update progress bar
%     end
m = length(data);
progressbar % Init single bar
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



writestruct(data,"Bilinear_GRBG")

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