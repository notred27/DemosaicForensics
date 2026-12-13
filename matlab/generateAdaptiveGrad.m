
dataset_labels = ["news","ins","disaster"];
sublabels = ["IT2I", "T2I"];
labels = ["StarryAI", "DALLE","Midjourney", "DreamStudio"];
sublabel ="IT2I";
output_path = "AdaptiveG";

for dir = 1:4

    label = labels(dir);
    
    for s = 1:2
    sublabel = sublabels(s);
        for subset = 1:3
        dataset_label = dataset_labels(subset);
        
        
        pathToImages = "ARIA_Dataset\" + label + "\" + sublabel + "\" + dataset_label;
        
        
        data = make_dataset(pathToImages, label, dataset_label);
        
        
        text = "Processing " + label + "_" + dataset_label;
        progressbar(char(text)) % Init single bar
        
        m = length(data);
        for i = 1:length(data)
            try
                img = imread(data(i).path + '/' + data(i).filename);
        
                % Generate features
                data(i).AdaptiveGradient = calc_error(img);
            catch exception
                exception;
                data(i);
            end
        
        
            progressbar(i/m)
        end
        
        % Define output path for saving json
        mkdir("results/AdaptiveG/")
        path = "results/AdaptiveG/" + label + sublabel + "_" + dataset_label + "_" + output_path +".json";
        writestruct(data, path)
            
        end
    end
end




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
            "AdaptiveGradient", []);
        dataset(i) = s;
    end

%     dataset_format = [dataset.format]; % Get all the codes
%     g = dataset_format ~= '.txt' % Find the p and H codes
%     dataset = dataset(g); % Select only the p and H codes, delete the rest
    dataset = dataset(~strcmp({dataset.format}, '.txt'));
end



function pe = calc_error(srcimg)


new = AdaptiveGradient(srcimg);
srcimg = im2double(srcimg);


buffer = 2;
% imshow(new)
% Find the absolute difference between the images.
diff = abs(srcimg(buffer:end-buffer +1,buffer:end-buffer+1,:) - new(buffer:end-buffer+1,buffer:end-buffer+1,:));

[w, h, ~] = size(srcimg);
pe = [sum(diff(:,:,1), "all") / (w * h)
sum(diff(:,:,2), "all") / (w * h)
sum(diff(:,:,3), "all") / (w * h)];

end