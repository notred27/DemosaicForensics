
% Set the path to the target directory, and the output name for this file
pathToImages = "ARIA_Dataset\DreamStudio\IT2I\news";
dataset_label = "DreamStudio_IT2I_news";

% Get all of the files in the specified directory
files = dir(pathToImages);

progressbar('Searching for corrupted images...') % Init single bar
m = length(files);

corrupted_files = [];
for i = length(files)-2:-1:1
        % Get the extension of this image (as it appears in its filepath)
        [~,~,ext] = fileparts(files(i+2).name);

        try
            % Try reading this image
            if ~strcmp(ext, '.txt')
                img = imread(pathToImages + '\' + files(i+2).name);
            end

        catch exception
            % Add this image to a list of corrupted files that MATLAB is
            % unable to load
            corrupted_files = [corrupted_files; pathToImages + '\' + files(i+2).name, ext;];
        end

        progressbar((m-i + 1)/m)
end

% Output a CSV file containting the corrupted image names and their actual
% extension
mkdir("corrupted/");
path = 'corrupted/corrupted_' + dataset_label +'.csv';
disp('Corrupted files CSV saved as: ' + path)
writematrix(corrupted_files, path);