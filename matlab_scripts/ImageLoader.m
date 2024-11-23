classdef ImageLoader
    %IMAGELOADER Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        datasetType
        pathToDataset
        data
    end
    
    methods
        function obj = ImageLoader(path, datasetType)
            %IMAGELOADER Construct an instance of this class
            %   Parameters:
            %       path: Path to the folder containing your test and
            %        training datasets
            %       datasetType: the folder name of the subset of data you are loading (e.g., "testing", "training")
            %
            % Expected directory layout:
            % DATASET
            % | testing
            % |  | real
            % |  | fake
            % |
            % | training
            % |  | real
            % |  | fake

            obj.pathToDataset = path;
            obj.datasetType = datasetType; % Make sure this is test/train 

        end
        
        function obj = loadData(obj, positiveLabel, negativeLabel)
            %getImages Retrieve a struct array containing data about the images
            %   Parameters:
            %       obj: ImageLoader you are loading from
            %       positiveLabel: the positive class of data you are loading from this
            %        dataset (e.g., "real")
            %       negativeLabel: the positive class of data you are loading from this
            %        dataset (e.g., "fake")
            
            posFileData = dir(fullfile(obj.pathToDataset, obj.datasetType, positiveLabel));


            for i = length(posFileData) - 2:-1:1
                s = struct("path", posFileData(i + 2).folder + "\" + posFileData(i + 2).name, ...
                    "format", [], ...
                    "label", positiveLabel, ...
                    "dataset", obj.datasetType, ...
                    "predicted", []);
                positiveData(i) = s;
            end

            negFileData = dir(fullfile(obj.pathToDataset, obj.datasetType, negativeLabel));
            for i = length(negFileData) - 2:-1:1
                s = struct("path", negFileData(i + 2).folder + "\" + negFileData(i + 2).name, ...
                    "format", [], ...
                    "label", negativeLabel, ...
                    "dataset", obj.datasetType, ...
                    "predicted", []);
                negativeData(i) = s;
            end

            
            obj.data = [positiveData, negativeData];


        end
    end
end

