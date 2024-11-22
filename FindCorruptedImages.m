pathToImages = "ARIA_Dataset\Midjourney\T2I\news";
dataset_label = "MidjourneyT2I_news_fixed";


files = dir(pathToImages);

progressbar('Searching for corrupted images...') % Init single bar
m = length(files);

corrupted_files = [];
for i = length(files)-2:-1:1
        [~,~,ext] = fileparts(files(i+2).name);


        try
            img = imread(pathToImages + '\' + files(i+2).name);

        catch exception
            exception;

            corrupted_files = [corrupted_files; pathToImages + '\' + files(i+2).name, ext;];
        end

        progressbar((m-i)/m)
end


% mkdir("results/" + label)
path = "corrupted_" + dataset_label +".csv"
writematrix(corrupted_files, path)