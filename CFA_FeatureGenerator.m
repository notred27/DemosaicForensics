classdef CFA_FeatureGenerator
    %CFA_FeatureGenerator Summary of this class goes here
    %   Detailed explanation goes here
    
    properties(Access=private)
        selectedAlgorithm   % Selected demosaicing algorithm
        bayerArrangement    % Selected Bayer configuration
    end
  
    
    methods
        function obj = CFA_FeatureGenerator(selectedAlgo, selectedBayer)
            %CFA_FeatureGenerator Construct an instance of this class
            %   Parameters:
            %       selectedAlgorithm: Enum from InterpolationAlgorithms.m
            %         that represents what is applied during reinterpolation.
            %       bayerArrangement: Enum from Bayer.m that represents the
            %         target Bayer arrangement for creating a "raw"
            %         approximation of the image.

            obj.selectedAlgorithm = selectedAlgo;
            obj.bayerArrangement = selectedBayer;
        end
        

        function image = imageToRaw(obj, image)
            %imageToRaw Convert a n * m * 3 (RGB) image to am approximate
            %  raw image based on a Bayer array configuration.
            %  Returns a n * m * 3 matrix.

            switch obj.bayerArrangement
                case Bayer.GRBG
                    % Red Filter
                    image(2:2:end, :, 1)=0;
                    image(:, 1:2:end, 1)=0;

                    % Green Filter
                    image(2:2:end, 1:2:end, 2)=0;
                    image(1:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(1:2:end, :, 3)=0;
                    image(:, 2:2:end, 3)=0;


                case Bayer.GBRG
                    % Red Filter
                    image(1:2:end, :, 1)=0;
                    image(:, 2:2:end, 1)=0;

                    % Green Filter
                    image(2:2:end, 1:2:end, 2)=0;
                    image(1:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(2:2:end, :, 3)=0;
                    image(:, 1:2:end, 3)=0;


                case Bayer.BGGR
                    % Red Filter
                    image(1:2:end, :, 1)=0;
                    image(:, 1:2:end, 1)=0;

                    % Green Filter
                    image(1:2:end, 1:2:end, 2)=0;
                    image(2:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(2:2:end, :, 3)=0;
                    image(:, 2:2:end, 3)=0;


                case Bayer.RGGB
                    % Red Filter
                    image(2:2:end, :, 1)=0;
                    image(:, 2:2:end, 1)=0;

                    % Green Filter
                    image(1:2:end, 1:2:end, 2)=0;
                    image(2:2:end, 2:2:end, 2)=0;

                    % Blue Filter
                    image(1:2:end, :, 3)=0;
                    image(:, 1:2:end, 3)=0;

                otherwise
                    error("Invalid Bayer array configuration. Please ensure an arrangement (from Bayer.m) is specified in your CFA_FeatureGenerator.");

            end
        end


        function img = interpolateImage(obj, img)
            %interpolateImage Convert an image to a "raw" image and back
            %  using a standard demosaicing algorithm.

            % Convert a full-color image into an approximate raw image
            % (based on the selected Bayer array configuration).
            img = imageToRaw(obj, img);

            % Re-interpolate the raw image based on a popular demosaicing
            % algorithm.
            switch obj.selectedAlgorithm
                case InterpolationAlgorithms.Bilinear
                    img = InterpolationAlgorithms.bilinearInterpolation(img);

                case InterpolationAlgorithms.Bicubic
                    img = InterpolationAlgorithms.bicubicInterpolation(img);

                case InterpolationAlgorithms.SmoothHue
                    img = InterpolationAlgorithms.smoothHueInterpolation(img, obj.bayerArrangement);

                case InterpolationAlgorithms.Gradient
                    img = InterpolationAlgorithms.gradientInterpolation(img, obj.bayerArrangement);
    
                otherwise
                    error("Invalid algorithm selected. Please ensure an InterpolationAlgorithm is specified in your CFA_FeatureGenerator.");
            end
        end

        
        function pe = percentError(obj, img)
            %percentError calculate the RGB percent difference between the
            %   original image and a reinterpolated image. 

            new = interpolateImage(obj, img);

            % Find the absolute difference between the images.
            diff = abs(img - new);

            [w, h, ~] = size(img);
            pe = [sum(diff(:,:,1), "all") / (w * h)
            sum(diff(:,:,2), "all") / (w * h)
            sum(diff(:,:,3), "all") / (w * h)];
        end

    end
end

