classdef ImageLoader
    %IMAGELOADER Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        datasetType
        pathToDataset
    end
    
    methods
        function obj = ImageLoader(path, datasetType)
            %IMAGELOADER Construct an instance of this class
            %   Detailed explanation goes here

            obj.pathToDataset = path;
            % Expected directory layout:
            % DATASET
            % | testing
            % |  | real
            % |  | fake
            % |
            % | training
            % |  | real
            % |  | fake

            obj.datasetType = datasetType; % Make sure this is test/train            
        end
        
        function out = getImages(obj, label)
            %METHOD1 Summary of this method goes here
            %   Detailed explanation goes here
            fileData = dir(fullfile(obj.pathToDataset, obj.datasetType, label));


            for i = length(fileData) - 2:-1:1
                s = struct("path", fileData(i + 2).folder + "\" + fileData(i + 2).name, ...
                    "format", [], ...
                    "label", label, ...
                    "dataset", obj.datasetType, ...
                    "predicted", []);
                out(i) = s;
            end
        end
    end
end

